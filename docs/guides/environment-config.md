# Environment Configuration Guide

This guide explains all environment variables used in the AI Automation platform.

## Core n8n Configuration

### Authentication

```env
# Enable basic authentication
N8N_BASIC_AUTH_ACTIVE=true

# Admin credentials for n8n UI
N8N_BASIC_AUTH_USER=admin
N8N_BASIC_AUTH_PASSWORD=your_secure_password
```

**Security Best Practices:**
- Use a strong password (minimum 12 characters)
- Include uppercase, lowercase, numbers, and special characters
- Change the default password immediately after setup
- Never commit `.env` file to version control

### Host Configuration

```env
# Host and port configuration
N8N_HOST=localhost
N8N_PORT=5678
N8N_PROTOCOL=http
```

For production with SSL:
```env
N8N_HOST=your-domain.com
N8N_PORT=443
N8N_PROTOCOL=https
```

### Webhook Configuration

```env
# Base URL for webhooks
WEBHOOK_URL=http://localhost:5678/
```

For production:
```env
WEBHOOK_URL=https://your-domain.com/
```

## Database Configuration

### PostgreSQL (Recommended for Production)

```env
DB_TYPE=postgresdb
DB_POSTGRESDB_HOST=postgres
DB_POSTGRESDB_PORT=5432
DB_POSTGRESDB_DATABASE=n8n
DB_POSTGRESDB_USER=n8n
DB_POSTGRESDB_PASSWORD=secure_db_password
```

### SQLite (Development Only)

```env
DB_TYPE=sqlite
DB_SQLITE_DATABASE=/home/node/.n8n/database.sqlite
```

**Note:** SQLite is not recommended for production use.

## OpenAI Configuration

### API Key

```env
OPENAI_API_KEY=sk-your-api-key-here
```

**How to get your API key:**
1. Sign up at [OpenAI Platform](https://platform.openai.com/)
2. Navigate to API Keys section
3. Create a new secret key
4. Add credits to your account

**Cost Management:**
- Set usage limits in OpenAI dashboard
- Use GPT-3.5-turbo for cost-effective operations
- Reserve GPT-4 for complex tasks requiring higher accuracy
- Monitor usage in OpenAI dashboard

### Model Selection

Different workflows use different models:
- **GPT-3.5-turbo**: Fast, cost-effective for most tasks
- **GPT-4**: Higher quality, better reasoning, more expensive
- **GPT-4-turbo**: Balanced performance and cost

## Email Configuration

### SMTP Settings

```env
EMAIL_SMTP_HOST=smtp.gmail.com
EMAIL_SMTP_PORT=587
EMAIL_SMTP_USER=your_email@gmail.com
EMAIL_SMTP_PASSWORD=your_app_password
```

### Provider-Specific Settings

#### Gmail
```env
EMAIL_SMTP_HOST=smtp.gmail.com
EMAIL_SMTP_PORT=587
EMAIL_SMTP_SECURE=false
EMAIL_SMTP_AUTH_METHOD=login
```

Requirements:
- Enable 2-factor authentication
- Generate App Password
- Use App Password instead of account password

#### Outlook/Office 365
```env
EMAIL_SMTP_HOST=smtp.office365.com
EMAIL_SMTP_PORT=587
EMAIL_SMTP_SECURE=false
```

#### SendGrid
```env
EMAIL_SMTP_HOST=smtp.sendgrid.net
EMAIL_SMTP_PORT=587
EMAIL_SMTP_USER=apikey
EMAIL_SMTP_PASSWORD=your_sendgrid_api_key
```

## Database Connectors

### MySQL

```env
MYSQL_HOST=localhost
MYSQL_PORT=3306
MYSQL_DATABASE=your_database
MYSQL_USER=your_user
MYSQL_PASSWORD=your_password
```

### MongoDB

```env
MONGODB_URI=mongodb://localhost:27017/your_database
```

For MongoDB Atlas:
```env
MONGODB_URI=mongodb+srv://username:password@cluster.mongodb.net/database
```

### Redis

```env
REDIS_HOST=localhost
REDIS_PORT=6379
REDIS_PASSWORD=
REDIS_DB=0
```

For Redis with authentication:
```env
REDIS_HOST=your-redis-host
REDIS_PORT=6379
REDIS_PASSWORD=your_redis_password
REDIS_TLS=true
```

## Integration API Keys

### Slack

```env
SLACK_API_TOKEN=xoxb-your-bot-token
SLACK_WEBHOOK_URL=https://hooks.slack.com/services/YOUR/WEBHOOK/URL
```

**Setup:**
1. Create a Slack App at [api.slack.com](https://api.slack.com/apps)
2. Add Bot Token Scopes
3. Install app to workspace
4. Copy Bot User OAuth Token

### Discord

```env
DISCORD_WEBHOOK_URL=https://discord.com/api/webhooks/YOUR/WEBHOOK/URL
DISCORD_BOT_TOKEN=your_bot_token
```

### Telegram

```env
TELEGRAM_BOT_TOKEN=your_bot_token
TELEGRAM_CHAT_ID=your_chat_id
```

**Get Token:**
1. Message [@BotFather](https://t.me/botfather) on Telegram
2. Create new bot with `/newbot`
3. Copy the token provided

## Execution Settings

```env
# Process mode (main or own)
EXECUTIONS_PROCESS=main

# Execution timeout in seconds (default: 300 = 5 minutes)
EXECUTIONS_TIMEOUT=300

# Maximum execution timeout (default: 3600 = 1 hour)
EXECUTIONS_TIMEOUT_MAX=3600

# Number of executions to keep in database
EXECUTIONS_DATA_SAVE_ON_ERROR=all
EXECUTIONS_DATA_SAVE_ON_SUCCESS=all
EXECUTIONS_DATA_PRUNE=true
EXECUTIONS_DATA_MAX_AGE=336  # Hours (336 = 2 weeks)
```

## Security Settings

```env
# Enable JWT authentication
N8N_JWT_AUTH_ACTIVE=true

# Encryption key for credentials (generate a secure random key)
N8N_ENCRYPTION_KEY=your_encryption_key_here

# Security headers
N8N_SECURE_COOKIE=true
```

**Generate Encryption Key:**
```bash
openssl rand -base64 32
```

## Timezone Configuration

```env
GENERIC_TIMEZONE=America/New_York
```

Common timezones:
- `America/New_York` - Eastern Time
- `America/Chicago` - Central Time
- `America/Los_Angeles` - Pacific Time
- `Europe/London` - GMT/BST
- `Europe/Paris` - CET/CEST
- `Asia/Tokyo` - JST
- `UTC` - Coordinated Universal Time

## Node Environment

```env
NODE_ENV=production
```

Options:
- `development` - More verbose logging, debug features enabled
- `production` - Optimized performance, minimal logging

## Advanced Configuration

### Custom Nodes

```env
# Path to custom nodes directory
N8N_CUSTOM_EXTENSIONS=/home/node/.n8n/custom-extensions
```

### Log Level

```env
N8N_LOG_LEVEL=info
```

Options: `error`, `warn`, `info`, `verbose`, `debug`

### Workflow Settings

```env
# Default workflow execution mode
WORKFLOWS_DEFAULT_NAME=My Workflow
```

## Environment File Security

### Best Practices

1. **Never commit `.env` to version control**
   - Already included in `.gitignore`
   - Double-check before pushing

2. **Use strong passwords**
   - Minimum 12 characters
   - Mix of uppercase, lowercase, numbers, symbols

3. **Rotate credentials regularly**
   - Change passwords every 90 days
   - Update API keys if compromised

4. **Limit access**
   - Only share with authorized team members
   - Use separate credentials per environment

5. **Backup securely**
   - Encrypt backups containing credentials
   - Store in secure location

### Validation

After configuration, validate your setup:

```bash
# Check if all required variables are set
docker-compose config

# Test database connection
docker-compose exec postgres pg_isready -U n8n

# Test n8n startup
docker-compose logs n8n | grep -i "ready"
```

## Troubleshooting

### Common Issues

**OpenAI API Errors:**
- Verify API key is valid
- Check account has credits
- Ensure model names are correct

**Email Not Sending:**
- Verify SMTP credentials
- Check firewall allows outbound connections on SMTP port
- For Gmail, ensure App Password is used

**Database Connection Failed:**
- Verify database container is running
- Check credentials match
- Ensure network connectivity between containers

### Getting Help

For configuration issues:
1. Check n8n logs: `docker-compose logs n8n`
2. Verify environment variables: `docker-compose config`
3. Review [n8n documentation](https://docs.n8n.io/hosting/configuration/)
