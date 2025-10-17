# API Integration Guide

This guide covers how to integrate external APIs with your n8n workflows.

## Table of Contents

- [OpenAI Integration](#openai-integration)
- [Webhook Integration](#webhook-integration)
- [Database Connectors](#database-connectors)
- [Third-Party APIs](#third-party-apis)
- [Custom API Integration](#custom-api-integration)
- [Authentication Methods](#authentication-methods)
- [Error Handling](#error-handling)
- [Rate Limiting](#rate-limiting)

---

## OpenAI Integration

### Setup

1. **Get API Key**
   - Sign up at [OpenAI Platform](https://platform.openai.com/)
   - Navigate to API Keys section
   - Create new key and add to `.env`

2. **Configure in n8n**
   ```env
   OPENAI_API_KEY=sk-your-api-key-here
   ```

### Available Models

```javascript
// GPT-3.5 Turbo (Fast, cost-effective)
{
  model: "gpt-3.5-turbo",
  temperature: 0.7,
  max_tokens: 500
}

// GPT-4 (High quality, more expensive)
{
  model: "gpt-4",
  temperature: 0.7,
  max_tokens: 1000
}

// GPT-4 Turbo (Balanced)
{
  model: "gpt-4-turbo-preview",
  temperature: 0.7,
  max_tokens: 4096
}
```

### Usage Examples

#### Text Generation

```javascript
// In OpenAI node
{
  "model": "gpt-3.5-turbo",
  "messages": [
    {
      "role": "system",
      "content": "You are a helpful assistant."
    },
    {
      "role": "user",
      "content": "{{$json['user_input']}}"
    }
  ],
  "temperature": 0.7
}
```

#### Data Analysis

```javascript
{
  "model": "gpt-4",
  "messages": [
    {
      "role": "user",
      "content": "Analyze this data and provide insights:\n{{JSON.stringify($json)}}"
    }
  ]
}
```

#### Content Summarization

```javascript
{
  "model": "gpt-3.5-turbo",
  "messages": [
    {
      "role": "user",
      "content": "Summarize the following in 3 bullet points:\n{{$json['content']}}"
    }
  ],
  "max_tokens": 200
}
```

### Cost Management

```javascript
// Monitor token usage
const estimatedTokens = Math.ceil(text.length / 4);
const costPerToken = 0.000002; // GPT-3.5-turbo
const estimatedCost = estimatedTokens * costPerToken;

if (estimatedCost > threshold) {
  console.log('High cost operation, consider alternatives');
}
```

---

## Webhook Integration

### Incoming Webhooks

#### Create Webhook Node

```javascript
// Webhook node configuration
{
  "httpMethod": "POST",
  "path": "your-webhook-path",
  "responseMode": "responseNode",
  "authentication": "headerAuth"
}
```

#### Webhook URL Format

```
http://your-domain.com:5678/webhook/your-webhook-path
```

#### Test Webhook

```bash
curl -X POST http://localhost:5678/webhook/test \
  -H "Content-Type: application/json" \
  -d '{"test": "data"}'
```

### Outgoing Webhooks

```javascript
// HTTP Request node
{
  "method": "POST",
  "url": "https://api.external-service.com/webhook",
  "sendBody": true,
  "bodyParameters": {
    "data": "={{$json}}",
    "event": "workflow_completed"
  },
  "headers": {
    "Authorization": "Bearer {{$env.API_KEY}}"
  }
}
```

### Webhook Security

#### API Key Authentication

```javascript
// Verify API key in webhook
const providedKey = $json.headers['x-api-key'];
const validKey = process.env.WEBHOOK_API_KEY;

if (providedKey !== validKey) {
  return [{
    json: {
      error: 'Invalid API key',
      status: 401
    }
  }];
}
```

#### Signature Verification

```javascript
const crypto = require('crypto');

function verifySignature(payload, signature, secret) {
  const hmac = crypto.createHmac('sha256', secret);
  const calculated = hmac.update(JSON.stringify(payload)).digest('hex');
  return calculated === signature;
}

const isValid = verifySignature(
  $json.body,
  $json.headers['x-signature'],
  process.env.WEBHOOK_SECRET
);
```

---

## Database Connectors

### PostgreSQL

#### Connection Setup

```env
DB_POSTGRESDB_HOST=localhost
DB_POSTGRESDB_PORT=5432
DB_POSTGRESDB_DATABASE=mydb
DB_POSTGRESDB_USER=dbuser
DB_POSTGRESDB_PASSWORD=dbpass
```

#### Common Operations

```javascript
// SELECT
{
  "operation": "executeQuery",
  "query": "SELECT * FROM users WHERE status = $1",
  "parameters": ["active"]
}

// INSERT
{
  "operation": "insert",
  "table": "users",
  "columns": "name, email, created_at",
  "values": "={{$json['name']}}, ={{$json['email']}}, NOW()"
}

// UPDATE
{
  "operation": "executeQuery",
  "query": "UPDATE users SET status = $1 WHERE id = $2",
  "parameters": ["inactive", "{{$json['user_id']}}"]
}

// UPSERT
{
  "operation": "executeQuery",
  "query": "INSERT INTO users (email, name) VALUES ($1, $2) ON CONFLICT (email) DO UPDATE SET name = $2",
  "parameters": ["{{$json['email']}}", "{{$json['name']}}"]
}
```

### MySQL

```javascript
// Connection
{
  "host": "{{$env.MYSQL_HOST}}",
  "port": 3306,
  "database": "{{$env.MYSQL_DATABASE}}",
  "user": "{{$env.MYSQL_USER}}",
  "password": "{{$env.MYSQL_PASSWORD}}"
}

// Query with parameters
{
  "operation": "executeQuery",
  "query": "SELECT * FROM orders WHERE user_id = ? AND status = ?",
  "parameters": ["{{$json['user_id']}}", "pending"]
}
```

### MongoDB

```javascript
// Connection
{
  "connectionString": "{{$env.MONGODB_URI}}"
}

// Find documents
{
  "operation": "find",
  "collection": "users",
  "query": {
    "status": "active",
    "created_at": {
      "$gte": "{{$json['start_date']}}"
    }
  }
}

// Insert document
{
  "operation": "insert",
  "collection": "logs",
  "fields": {
    "event": "{{$json['event']}}",
    "timestamp": "{{new Date().toISOString()}}",
    "data": "={{$json}}"
  }
}

// Aggregate
{
  "operation": "aggregate",
  "collection": "orders",
  "query": [
    {
      "$match": {
        "status": "completed"
      }
    },
    {
      "$group": {
        "_id": "$user_id",
        "total": { "$sum": "$amount" }
      }
    }
  ]
}
```

### Redis

```javascript
// Set value
{
  "operation": "set",
  "key": "session_{{$json['user_id']}}",
  "value": "={{JSON.stringify($json)}}",
  "ttl": 3600  // 1 hour
}

// Get value
{
  "operation": "get",
  "key": "session_{{$json['user_id']}}"
}

// Increment counter
{
  "operation": "incr",
  "key": "api_calls_{{$json['endpoint']}}"
}

// List operations
{
  "operation": "lpush",
  "key": "queue_tasks",
  "value": "={{JSON.stringify($json)}}"
}
```

---

## Third-Party APIs

### Slack

#### Setup

```env
SLACK_API_TOKEN=xoxb-your-bot-token
SLACK_WEBHOOK_URL=https://hooks.slack.com/services/YOUR/WEBHOOK/URL
```

#### Send Message

```javascript
// Using webhook
{
  "method": "POST",
  "url": "{{$env.SLACK_WEBHOOK_URL}}",
  "body": {
    "text": "New lead captured!",
    "blocks": [
      {
        "type": "section",
        "text": {
          "type": "mrkdwn",
          "text": "*Name:* {{$json['name']}}\n*Email:* {{$json['email']}}"
        }
      }
    ]
  }
}
```

### SendGrid (Email)

```javascript
{
  "method": "POST",
  "url": "https://api.sendgrid.com/v3/mail/send",
  "headers": {
    "Authorization": "Bearer {{$env.SENDGRID_API_KEY}}",
    "Content-Type": "application/json"
  },
  "body": {
    "personalizations": [
      {
        "to": [{"email": "{{$json['recipient']}}"}],
        "subject": "{{$json['subject']}}"
      }
    ],
    "from": {"email": "noreply@yourdomain.com"},
    "content": [
      {
        "type": "text/html",
        "value": "{{$json['html_content']}}"
      }
    ]
  }
}
```

### Stripe

```javascript
// Create customer
{
  "method": "POST",
  "url": "https://api.stripe.com/v1/customers",
  "headers": {
    "Authorization": "Bearer {{$env.STRIPE_SECRET_KEY}}"
  },
  "body": {
    "email": "{{$json['email']}}",
    "name": "{{$json['name']}}",
    "metadata": {
      "source": "n8n_automation"
    }
  }
}

// Create payment intent
{
  "method": "POST",
  "url": "https://api.stripe.com/v1/payment_intents",
  "headers": {
    "Authorization": "Bearer {{$env.STRIPE_SECRET_KEY}}"
  },
  "body": {
    "amount": "{{$json['amount'] * 100}}",
    "currency": "usd",
    "customer": "{{$json['customer_id']}}"
  }
}
```

### Twilio (SMS)

```javascript
{
  "method": "POST",
  "url": "https://api.twilio.com/2010-04-01/Accounts/{{$env.TWILIO_ACCOUNT_SID}}/Messages.json",
  "headers": {
    "Authorization": "Basic {{Buffer.from($env.TWILIO_ACCOUNT_SID + ':' + $env.TWILIO_AUTH_TOKEN).toString('base64')}}"
  },
  "body": {
    "From": "{{$env.TWILIO_PHONE_NUMBER}}",
    "To": "{{$json['phone_number']}}",
    "Body": "{{$json['message']}}"
  }
}
```

---

## Custom API Integration

### REST API

```javascript
// GET request
{
  "method": "GET",
  "url": "https://api.example.com/users/{{$json['user_id']}}",
  "headers": {
    "Authorization": "Bearer {{$env.API_TOKEN}}",
    "Accept": "application/json"
  }
}

// POST with JSON body
{
  "method": "POST",
  "url": "https://api.example.com/resources",
  "headers": {
    "Authorization": "Bearer {{$env.API_TOKEN}}",
    "Content-Type": "application/json"
  },
  "body": {
    "data": "={{$json}}"
  }
}

// PUT request
{
  "method": "PUT",
  "url": "https://api.example.com/resources/{{$json['id']}}",
  "body": "={{$json}}"
}

// DELETE request
{
  "method": "DELETE",
  "url": "https://api.example.com/resources/{{$json['id']}}",
  "headers": {
    "Authorization": "Bearer {{$env.API_TOKEN}}"
  }
}
```

### GraphQL

```javascript
{
  "method": "POST",
  "url": "https://api.example.com/graphql",
  "headers": {
    "Authorization": "Bearer {{$env.API_TOKEN}}",
    "Content-Type": "application/json"
  },
  "body": {
    "query": `
      query GetUser($id: ID!) {
        user(id: $id) {
          id
          name
          email
        }
      }
    `,
    "variables": {
      "id": "{{$json['user_id']}}"
    }
  }
}
```

---

## Authentication Methods

### Bearer Token

```javascript
{
  "headers": {
    "Authorization": "Bearer {{$env.API_TOKEN}}"
  }
}
```

### API Key in Header

```javascript
{
  "headers": {
    "X-API-Key": "{{$env.API_KEY}}"
  }
}
```

### Basic Auth

```javascript
{
  "headers": {
    "Authorization": "Basic {{Buffer.from($env.USERNAME + ':' + $env.PASSWORD).toString('base64')}}"
  }
}
```

### OAuth 2.0

```javascript
// Step 1: Get access token
const tokenResponse = await fetch('https://oauth.example.com/token', {
  method: 'POST',
  headers: { 'Content-Type': 'application/x-www-form-urlencoded' },
  body: new URLSearchParams({
    grant_type: 'client_credentials',
    client_id: process.env.CLIENT_ID,
    client_secret: process.env.CLIENT_SECRET
  })
});

const { access_token } = await tokenResponse.json();

// Step 2: Use access token
{
  "headers": {
    "Authorization": `Bearer ${access_token}`
  }
}
```

---

## Error Handling

### Retry Logic

```javascript
const maxRetries = 3;
let attempt = 0;
let success = false;

while (!success && attempt < maxRetries) {
  try {
    const response = await makeApiCall();
    success = true;
    return response;
  } catch (error) {
    attempt++;
    if (attempt >= maxRetries) {
      throw error;
    }
    // Exponential backoff
    await new Promise(resolve => setTimeout(resolve, 1000 * Math.pow(2, attempt)));
  }
}
```

### Error Response Handling

```javascript
const response = await fetch(url, options);

if (!response.ok) {
  const error = {
    status: response.status,
    statusText: response.statusText,
    body: await response.text()
  };
  
  switch (response.status) {
    case 400:
      throw new Error(`Bad Request: ${error.body}`);
    case 401:
      throw new Error('Authentication failed');
    case 403:
      throw new Error('Access forbidden');
    case 404:
      throw new Error('Resource not found');
    case 429:
      throw new Error('Rate limit exceeded');
    case 500:
      throw new Error('Server error');
    default:
      throw new Error(`API error: ${error.statusText}`);
  }
}

return await response.json();
```

---

## Rate Limiting

### Implement Rate Limiter

```javascript
// Using Redis
const rateLimitKey = `ratelimit:${apiName}:${Date.now()}`;
const callCount = await redis.incr(rateLimitKey);
await redis.expire(rateLimitKey, 60); // Per minute

const maxCallsPerMinute = 60;

if (callCount > maxCallsPerMinute) {
  const waitTime = 60 - (Date.now() % 60000) / 1000;
  console.log(`Rate limit reached. Waiting ${waitTime}s`);
  await new Promise(resolve => setTimeout(resolve, waitTime * 1000));
}
```

### Respect API Rate Limits

```javascript
// Check rate limit headers
const remaining = parseInt(response.headers.get('X-RateLimit-Remaining'));
const resetTime = parseInt(response.headers.get('X-RateLimit-Reset'));

if (remaining < 10) {
  const waitUntil = new Date(resetTime * 1000);
  const waitMs = waitUntil - Date.now();
  console.log(`Approaching rate limit. Waiting ${waitMs}ms`);
  await new Promise(resolve => setTimeout(resolve, waitMs));
}
```

---

## Best Practices

1. **Use Environment Variables**: Never hardcode API keys
2. **Handle Errors Gracefully**: Implement proper error handling
3. **Implement Retries**: Use exponential backoff
4. **Monitor API Usage**: Track costs and quotas
5. **Cache When Possible**: Reduce API calls
6. **Validate Input**: Check data before API calls
7. **Log Requests**: Keep audit trail
8. **Use Webhooks**: Prefer webhooks over polling
9. **Secure Credentials**: Use n8n credential system
10. **Test Thoroughly**: Test error scenarios

---

## Troubleshooting

### Debug API Calls

```javascript
// Log request details
console.log('Request:', {
  url: url,
  method: method,
  headers: headers,
  body: body
});

// Log response
console.log('Response:', {
  status: response.status,
  headers: response.headers,
  body: await response.text()
});
```

### Common Issues

**Authentication Errors:**
- Verify API key is correct
- Check token hasn't expired
- Ensure proper header format

**Timeout Issues:**
- Increase timeout setting
- Check API endpoint status
- Verify network connectivity

**Rate Limiting:**
- Implement retry with backoff
- Reduce request frequency
- Use caching

---

For more details, see the [n8n documentation](https://docs.n8n.io/).
