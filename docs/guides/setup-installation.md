# Setup and Installation Guide

## Prerequisites

Before setting up the AI Automation platform, ensure you have the following installed:

- **Docker** (version 20.10 or higher)
- **Docker Compose** (version 2.0 or higher)
- **Git** (for cloning the repository)
- Minimum 4GB RAM available for containers
- At least 10GB free disk space

## Quick Start

### 1. Clone the Repository

```bash
git clone https://github.com/EdisonTKPcom/AI-Automation.git
cd AI-Automation
```

### 2. Configure Environment Variables

Copy the example environment file and update it with your credentials:

```bash
cp .env.example .env
```

Edit the `.env` file and configure the following essential variables:

```env
# n8n Authentication
N8N_BASIC_AUTH_USER=your_admin_username
N8N_BASIC_AUTH_PASSWORD=your_secure_password

# OpenAI Configuration
OPENAI_API_KEY=sk-your-openai-api-key

# Email Configuration (if using email automation)
EMAIL_SMTP_HOST=smtp.gmail.com
EMAIL_SMTP_PORT=587
EMAIL_SMTP_USER=your_email@gmail.com
EMAIL_SMTP_PASSWORD=your_app_password

# Database Configuration
DB_POSTGRESDB_PASSWORD=strong_database_password
```

### 3. Start the Services

Launch all services using Docker Compose:

```bash
docker-compose up -d
```

This will start:
- n8n workflow automation platform
- PostgreSQL database
- Redis cache

### 4. Verify Installation

Check that all services are running:

```bash
docker-compose ps
```

You should see three containers running:
- `n8n`
- `n8n-postgres`
- `n8n-redis`

### 5. Access n8n

Open your browser and navigate to:

```
http://localhost:5678
```

Log in using the credentials you set in the `.env` file:
- Username: `N8N_BASIC_AUTH_USER`
- Password: `N8N_BASIC_AUTH_PASSWORD`

## Import Example Workflows

Once n8n is running, import the example workflows:

```bash
./scripts/import-workflows.sh
```

This will import the following workflows:
1. **Lead Generation Automation** - Capture and score leads automatically
2. **Email Reply Automation** - AI-powered email response system
3. **Data Sync Automation** - Synchronize data between systems

## Verify Workflow Import

1. Log into n8n at `http://localhost:5678`
2. Navigate to the "Workflows" section
3. You should see the imported workflows listed
4. Click on each workflow to review and configure

## Configuration Tips

### OpenAI Integration

1. Get your API key from [OpenAI Platform](https://platform.openai.com/api-keys)
2. Add it to your `.env` file
3. The workflows use both GPT-3.5-turbo and GPT-4 models
4. Monitor your usage to avoid unexpected costs

### Email Configuration

For Gmail:
1. Enable 2-factor authentication
2. Generate an [App Password](https://support.google.com/accounts/answer/185833)
3. Use the app password in the `EMAIL_SMTP_PASSWORD` field

### Database Setup

The PostgreSQL database is automatically initialized. To connect:
- Host: `postgres` (within Docker network) or `localhost` (from host)
- Port: `5432`
- Database: `n8n`
- User: Set in `.env` as `DB_POSTGRESDB_USER`
- Password: Set in `.env` as `DB_POSTGRESDB_PASSWORD`

## Troubleshooting

### Container Won't Start

```bash
# Check logs
docker-compose logs n8n

# Restart services
docker-compose restart
```

### Cannot Access n8n UI

1. Verify the container is running: `docker-compose ps`
2. Check if port 5678 is available: `netstat -an | grep 5678`
3. Try accessing via IP: `http://127.0.0.1:5678`

### Database Connection Issues

```bash
# Check PostgreSQL logs
docker-compose logs postgres

# Restart PostgreSQL
docker-compose restart postgres
```

### Workflow Import Fails

1. Ensure n8n is fully started (wait 30 seconds after `docker-compose up`)
2. Check credentials in `.env` match what you use to log in
3. Run import script with verbose output:
   ```bash
   bash -x ./scripts/import-workflows.sh
   ```

## Next Steps

After successful installation:

1. Review the [Environment Configuration Guide](environment-config.md)
2. Explore the [Workflow Documentation](../workflows/)
3. Set up [Deployment on Production](deployment.md)
4. Configure [API Integrations](api-integrations.md)

## Updating the Platform

To update to the latest version:

```bash
# Pull latest changes
git pull origin main

# Rebuild containers
docker-compose down
docker-compose build --no-cache
docker-compose up -d
```

## Backup and Restore

### Backup

```bash
# Export workflows
./scripts/export-workflows.sh ./backups

# Backup database
docker-compose exec postgres pg_dump -U n8n n8n > backup_$(date +%Y%m%d).sql
```

### Restore

```bash
# Import workflows
./scripts/import-workflows.sh ./backups

# Restore database
cat backup_20240101.sql | docker-compose exec -T postgres psql -U n8n n8n
```

## Support

For issues or questions:
- Check the [n8n documentation](https://docs.n8n.io/)
- Review workflow-specific documentation in `/docs/workflows/`
- Open an issue on the repository
