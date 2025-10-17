# Quick Start Guide

Get up and running with the AI Automation Platform in under 10 minutes.

## Prerequisites Check

Before you begin, ensure you have:
- [ ] Docker installed (`docker --version`)
- [ ] Docker Compose installed (`docker-compose --version`)
- [ ] Git installed (`git --version`)
- [ ] OpenAI API key ([Get one here](https://platform.openai.com/api-keys))
- [ ] 4GB+ RAM available
- [ ] 10GB+ disk space

## Step-by-Step Setup

### 1. Clone Repository (1 minute)

```bash
git clone https://github.com/EdisonTKPcom/AI-Automation.git
cd AI-Automation
```

### 2. Configure Environment (2 minutes)

```bash
# Copy environment template
cp .env.example .env

# Open in your editor
nano .env  # or use vim, code, etc.
```

**Minimum required changes:**

```env
# Set your admin credentials
N8N_BASIC_AUTH_USER=your_username
N8N_BASIC_AUTH_PASSWORD=your_secure_password

# Add your OpenAI API key
OPENAI_API_KEY=sk-your-openai-api-key-here

# Set database password
DB_POSTGRESDB_PASSWORD=choose_a_secure_password
```

Save and close the file.

### 3. Start Services (2 minutes)

```bash
# Start all services in background
docker-compose up -d

# Wait for services to be ready (usually 30-60 seconds)
# Check status
docker-compose ps
```

You should see three containers running:
- `n8n` - Workflow automation
- `n8n-postgres` - Database
- `n8n-redis` - Cache

### 4. Access n8n (30 seconds)

Open your browser and go to:
```
http://localhost:5678
```

Log in with the credentials you set in step 2.

### 5. Import Workflows (1 minute)

```bash
# Import all example workflows
./scripts/import-workflows.sh
```

You'll see:
```
✓ Successfully imported lead-generation.json
✓ Successfully imported email-reply-automation.json
✓ Successfully imported data-sync-automation.json
```

### 6. Verify Setup (30 seconds)

In the n8n UI:
1. Click on "Workflows" in the sidebar
2. You should see 3 workflows:
   - Lead Generation Automation
   - Email Reply Automation
   - Data Sync Automation

## First Workflow Test

Let's test the Lead Generation workflow:

### 1. Open the Workflow

1. Click on "Lead Generation Automation"
2. Review the workflow nodes

### 2. Get the Webhook URL

1. Click on the "Webhook - Lead Capture" node
2. Copy the webhook URL (looks like `http://localhost:5678/webhook/lead-capture`)

### 3. Test with cURL

```bash
curl -X POST http://localhost:5678/webhook/lead-capture \
  -H "Content-Type: application/json" \
  -d '{
    "name": "John Doe",
    "email": "john.doe@example.com",
    "company": "Test Corp",
    "interest": "AI automation for business"
  }'
```

### 4. Check Results

1. Go to "Executions" in n8n
2. Click on the latest execution
3. Review the workflow steps and AI scoring

## Next Steps

Now that you're set up, explore:

### 1. Customize Workflows

- Open any workflow in n8n
- Modify prompts, add nodes, adjust logic
- Save and test changes

### 2. Set Up Integrations

Configure additional services:
- Email (for email automation)
- Slack (for notifications)
- Your database (for data sync)

[📖 Environment Configuration Guide](docs/guides/environment-config.md)

### 3. Deploy to Production

When ready, deploy to a server:
- [Docker deployment guide](docs/guides/deployment.md#docker-deployment)
- [DigitalOcean guide](docs/guides/deployment.md#digitalocean-deployment)

## Common Issues & Solutions

### "Cannot connect to Docker daemon"
```bash
# Start Docker
sudo systemctl start docker

# Add user to docker group
sudo usermod -aG docker $USER
# Log out and back in
```

### "Port 5678 already in use"
```bash
# Change port in .env
N8N_PORT=5679

# Restart services
docker-compose down
docker-compose up -d
```

### "OpenAI API error"
- Verify your API key is correct
- Check you have credits in your OpenAI account
- Ensure no extra spaces in `.env` file

### "Workflows not importing"
```bash
# Check n8n is running
docker-compose ps

# Wait a bit longer (30 seconds)
sleep 30

# Try again
./scripts/import-workflows.sh
```

## Getting Help

- **Documentation**: Check `/docs` directory
- **Workflow guides**: See `/docs/workflows/`
- **Issues**: Open a GitHub issue
- **n8n Docs**: https://docs.n8n.io/

## What's Next?

Explore the example workflows:

1. **Lead Generation** ([docs](docs/workflows/lead-generation.md))
   - Capture leads from forms
   - AI-powered scoring
   - Automatic notifications

2. **Email Automation** ([docs](docs/workflows/email-reply-automation.md))
   - Auto-respond to emails
   - AI categorization
   - Priority alerting

3. **Data Sync** ([docs](docs/workflows/data-sync-automation.md))
   - Sync between systems
   - Data transformation
   - AI enrichment

## Stopping the Services

When done:
```bash
# Stop services
docker-compose down

# Stop and remove data (careful!)
docker-compose down -v
```

---

**Time to First Workflow: ~5 minutes** ⚡

Need more detailed setup? See the [full installation guide](docs/guides/setup-installation.md).
