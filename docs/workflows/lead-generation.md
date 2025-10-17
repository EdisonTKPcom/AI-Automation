# Lead Generation Automation Workflow

## Overview

The Lead Generation Automation workflow captures incoming leads via webhook, scores them using AI, stores them in a database, and notifies your team about high-quality prospects.

## Workflow Diagram

```
Webhook → Validate → AI Scoring → Database → Quality Check → Notifications → Response
```

## Features

- **Webhook Lead Capture**: Accepts POST requests with lead data
- **Data Validation**: Ensures required fields are present
- **AI-Powered Scoring**: Uses OpenAI to analyze and score leads (1-10)
- **Database Storage**: Saves all leads to PostgreSQL
- **Smart Notifications**: Alerts team only for high-quality leads (score ≥ 7)
- **Multi-Channel Alerts**: Email and Slack notifications
- **Instant Response**: Returns success/error to webhook caller

## Setup Instructions

### 1. Prerequisites

- OpenAI API key configured in `.env`
- PostgreSQL database running
- Email SMTP configured (for notifications)
- Slack webhook URL (optional)

### 2. Database Schema

Create the leads table in your PostgreSQL database:

```sql
CREATE TABLE leads (
    id SERIAL PRIMARY KEY,
    name VARCHAR(255) NOT NULL,
    email VARCHAR(255) NOT NULL UNIQUE,
    company VARCHAR(255),
    interest TEXT,
    quality_score INTEGER,
    ai_recommendation TEXT,
    created_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    updated_at TIMESTAMP DEFAULT CURRENT_TIMESTAMP
);

CREATE INDEX idx_leads_email ON leads(email);
CREATE INDEX idx_leads_created_at ON leads(created_at);
CREATE INDEX idx_leads_quality_score ON leads(quality_score);
```

### 3. Import Workflow

```bash
./scripts/import-workflows.sh flows/examples/
```

Or manually import via n8n UI:
1. Go to Workflows → Import from File
2. Select `flows/examples/lead-generation.json`
3. Click Import

### 4. Configure Nodes

#### OpenAI Node
- Ensure API key is set in environment variables
- Model: `gpt-3.5-turbo` (cost-effective) or `gpt-4` (higher accuracy)
- Temperature: `0.7` (balanced creativity/consistency)

#### Database Node
- Type: PostgreSQL
- Connection: Use environment variables
- Table: `leads`

#### Email Node
- SMTP Host: From environment variables
- From: Your business email
- To: Sales team email

#### Slack Node (Optional)
- Method: HTTP Request
- URL: Slack webhook URL from environment

### 5. Activate Workflow

1. Open the workflow in n8n
2. Click the "Activate" toggle in the top right
3. Note the webhook URL displayed

## Usage

### Webhook Endpoint

```
POST http://your-n8n-instance:5678/webhook/lead-capture
```

### Request Format

```json
{
  "name": "John Doe",
  "email": "john.doe@example.com",
  "company": "Acme Corp",
  "interest": "Enterprise plan for 100+ users"
}
```

### Response Format

#### Success (200)
```json
{
  "success": true,
  "message": "Lead captured successfully",
  "quality_score": 8
}
```

#### Error (400)
```json
{
  "success": false,
  "message": "Invalid lead data. Name and email are required."
}
```

## Integration Examples

### HTML Form

```html
<form id="leadForm">
  <input type="text" name="name" placeholder="Full Name" required>
  <input type="email" name="email" placeholder="Email" required>
  <input type="text" name="company" placeholder="Company">
  <textarea name="interest" placeholder="What are you interested in?"></textarea>
  <button type="submit">Submit</button>
</form>

<script>
document.getElementById('leadForm').addEventListener('submit', async (e) => {
  e.preventDefault();
  const formData = new FormData(e.target);
  const data = Object.fromEntries(formData);
  
  try {
    const response = await fetch('http://your-n8n-instance:5678/webhook/lead-capture', {
      method: 'POST',
      headers: { 'Content-Type': 'application/json' },
      body: JSON.stringify(data)
    });
    
    const result = await response.json();
    if (result.success) {
      alert('Thank you! We will contact you soon.');
    }
  } catch (error) {
    alert('Something went wrong. Please try again.');
  }
});
</script>
```

### JavaScript/Node.js

```javascript
const axios = require('axios');

async function submitLead(leadData) {
  try {
    const response = await axios.post(
      'http://your-n8n-instance:5678/webhook/lead-capture',
      leadData
    );
    console.log('Lead submitted:', response.data);
    return response.data;
  } catch (error) {
    console.error('Error submitting lead:', error.response?.data || error.message);
    throw error;
  }
}

// Usage
submitLead({
  name: 'Jane Smith',
  email: 'jane@example.com',
  company: 'Tech Startup Inc',
  interest: 'API integration services'
});
```

### Python

```python
import requests

def submit_lead(lead_data):
    url = 'http://your-n8n-instance:5678/webhook/lead-capture'
    try:
        response = requests.post(url, json=lead_data)
        response.raise_for_status()
        return response.json()
    except requests.exceptions.RequestException as e:
        print(f"Error: {e}")
        return None

# Usage
lead = {
    'name': 'Bob Johnson',
    'email': 'bob@example.com',
    'company': 'Consulting Firm',
    'interest': 'Custom automation solutions'
}

result = submit_lead(lead)
print(result)
```

### cURL

```bash
curl -X POST http://your-n8n-instance:5678/webhook/lead-capture \
  -H "Content-Type: application/json" \
  -d '{
    "name": "Alice Williams",
    "email": "alice@example.com",
    "company": "Marketing Agency",
    "interest": "Lead generation automation"
  }'
```

## Customization

### Adjust Quality Threshold

To change what's considered a "high-quality" lead:

1. Open the workflow in n8n
2. Find the "High Quality Lead?" node
3. Modify the condition value (default is 7)

### Modify AI Prompt

To customize how leads are scored:

1. Find the "OpenAI - Lead Scoring" node
2. Edit the prompt message
3. Add specific criteria relevant to your business

Example enhanced prompt:
```
Analyze this lead and provide detailed scoring:

Name: {{$json["name"]}}
Email: {{$json["email"]}}
Company: {{$json["company"]}}
Interest: {{$json["interest"]}}

Score the lead from 1-10 based on:
- Company size indicators
- Level of interest shown
- Email domain quality
- Specificity of request

Provide:
1. Overall Quality Score (1-10)
2. Recommended follow-up timeline
3. Suggested approach for engagement
4. Key talking points
```

### Add Additional Fields

To capture more lead data:

1. Modify the webhook to accept new fields
2. Update database schema to include new columns
3. Adjust AI prompt to analyze additional data
4. Update database insert statement

## Monitoring

### View Executions

1. Go to Executions in n8n
2. Filter by workflow name
3. Review successful and failed executions

### Check Lead Quality Distribution

```sql
SELECT 
  quality_score,
  COUNT(*) as count
FROM leads
GROUP BY quality_score
ORDER BY quality_score DESC;
```

### Recent High-Quality Leads

```sql
SELECT 
  name,
  email,
  company,
  quality_score,
  created_at
FROM leads
WHERE quality_score >= 7
ORDER BY created_at DESC
LIMIT 10;
```

## Troubleshooting

### Webhook Not Responding

1. Check workflow is activated
2. Verify n8n is running: `docker-compose ps`
3. Check firewall allows incoming connections
4. Review execution logs for errors

### AI Scoring Fails

1. Verify OpenAI API key is valid
2. Check OpenAI account has credits
3. Review API usage in OpenAI dashboard
4. Check execution logs for specific error

### Database Errors

1. Verify database connection settings
2. Check table exists and schema matches
3. Ensure database user has INSERT permissions
4. Review PostgreSQL logs

### Notifications Not Sent

1. Verify SMTP settings in `.env`
2. Check email credentials are correct
3. For Gmail, ensure App Password is used
4. Test Slack webhook URL separately

## Best Practices

1. **Security**
   - Use HTTPS for webhook endpoint in production
   - Implement rate limiting to prevent abuse
   - Validate and sanitize all input data

2. **Performance**
   - Monitor OpenAI API costs
   - Cache common AI responses if possible
   - Index database columns used in queries

3. **Data Quality**
   - Regularly review and update AI scoring criteria
   - Clean up duplicate leads
   - Archive old leads

4. **Team Workflow**
   - Train team on how to handle high-quality leads
   - Set up escalation paths for critical leads
   - Review lead scoring accuracy monthly

## Metrics to Track

- Total leads captured
- Average quality score
- High-quality lead percentage
- Response time to high-quality leads
- Conversion rate by quality score
- Cost per lead (OpenAI API usage)

## Next Steps

After setting up lead generation:

1. Configure CRM integration to sync leads
2. Set up automated follow-up email sequences
3. Create dashboard for lead analytics
4. A/B test different scoring criteria
5. Implement lead enrichment from external APIs
