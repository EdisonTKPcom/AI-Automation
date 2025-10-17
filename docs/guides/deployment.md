# Deployment Guide

This guide covers deploying the AI Automation platform to production environments.

## Deployment Options

1. **Docker Deployment** (Self-hosted)
2. **DigitalOcean Deployment** (Cloud)
3. **AWS/GCP/Azure** (Enterprise)

---

## Option 1: Docker Deployment (Self-Hosted)

### Prerequisites

- Linux server (Ubuntu 20.04+ recommended)
- Docker and Docker Compose installed
- Domain name (optional but recommended)
- SSL certificate (Let's Encrypt recommended)
- Minimum 2GB RAM, 2 CPU cores, 20GB storage

### Step 1: Server Setup

```bash
# Update system
sudo apt update && sudo apt upgrade -y

# Install Docker
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh

# Install Docker Compose
sudo curl -L "https://github.com/docker/compose/releases/latest/download/docker-compose-$(uname -s)-$(uname -m)" -o /usr/local/bin/docker-compose
sudo chmod +x /usr/local/bin/docker-compose

# Add current user to docker group
sudo usermod -aG docker $USER
```

Log out and back in for group changes to take effect.

### Step 2: Clone and Configure

```bash
# Clone repository
git clone https://github.com/EdisonTKPcom/AI-Automation.git
cd AI-Automation

# Configure environment
cp .env.example .env
nano .env  # Edit with your production values
```

### Step 3: SSL Setup with Let's Encrypt

Create `docker-compose.prod.yml`:

```yaml
version: '3.8'

services:
  nginx:
    image: nginx:alpine
    container_name: n8n-nginx
    ports:
      - "80:80"
      - "443:443"
    volumes:
      - ./nginx.conf:/etc/nginx/nginx.conf
      - ./certbot/conf:/etc/letsencrypt
      - ./certbot/www:/var/www/certbot
    depends_on:
      - n8n

  certbot:
    image: certbot/certbot
    container_name: n8n-certbot
    volumes:
      - ./certbot/conf:/etc/letsencrypt
      - ./certbot/www:/var/www/certbot
    entrypoint: "/bin/sh -c 'trap exit TERM; while :; do certbot renew; sleep 12h & wait $${!}; done;'"
```

Create `nginx.conf`:

```nginx
events {
    worker_connections 1024;
}

http {
    server {
        listen 80;
        server_name your-domain.com;
        
        location /.well-known/acme-challenge/ {
            root /var/www/certbot;
        }
        
        location / {
            return 301 https://$host$request_uri;
        }
    }

    server {
        listen 443 ssl;
        server_name your-domain.com;
        
        ssl_certificate /etc/letsencrypt/live/your-domain.com/fullchain.pem;
        ssl_certificate_key /etc/letsencrypt/live/your-domain.com/privkey.pem;
        
        location / {
            proxy_pass http://n8n:5678;
            proxy_set_header Host $host;
            proxy_set_header X-Real-IP $remote_addr;
            proxy_set_header X-Forwarded-For $proxy_add_x_forwarded_for;
            proxy_set_header X-Forwarded-Proto $scheme;
            
            # WebSocket support
            proxy_http_version 1.1;
            proxy_set_header Upgrade $http_upgrade;
            proxy_set_header Connection "upgrade";
        }
    }
}
```

### Step 4: Deploy

```bash
# Get SSL certificate (first time only)
docker-compose -f docker-compose.prod.yml run --rm certbot certonly --webroot --webroot-path /var/www/certbot -d your-domain.com

# Start services
docker-compose -f docker-compose.yml -f docker-compose.prod.yml up -d

# Check status
docker-compose ps
```

### Step 5: Configure Firewall

```bash
# Allow SSH, HTTP, HTTPS
sudo ufw allow ssh
sudo ufw allow 80/tcp
sudo ufw allow 443/tcp
sudo ufw enable
```

---

## Option 2: DigitalOcean Deployment

### Method A: DigitalOcean Droplet

#### Step 1: Create Droplet

1. Log into [DigitalOcean](https://www.digitalocean.com/)
2. Create a new Droplet:
   - Image: Ubuntu 22.04 LTS
   - Plan: Basic ($12/month - 2GB RAM, 1 vCPU)
   - Datacenter: Choose closest to your users
   - Add SSH key or use password

#### Step 2: Initial Setup

```bash
# SSH into your droplet
ssh root@your_droplet_ip

# Create non-root user
adduser n8n
usermod -aG sudo n8n
su - n8n

# Follow Docker Deployment steps above
```

#### Step 3: Point Domain to Droplet

1. Add an A record in your DNS settings:
   - Type: A
   - Name: @ (or subdomain)
   - Value: Your droplet's IP address
   - TTL: 300

2. Wait for DNS propagation (5-30 minutes)

### Method B: DigitalOcean App Platform

Create `app.yaml`:

```yaml
name: n8n-automation
services:
  - name: n8n
    github:
      repo: EdisonTKPcom/AI-Automation
      branch: main
      deploy_on_push: true
    dockerfile_path: Dockerfile
    http_port: 5678
    instance_count: 1
    instance_size_slug: basic-xs
    envs:
      - key: N8N_BASIC_AUTH_ACTIVE
        value: "true"
      - key: N8N_BASIC_AUTH_USER
        value: ${N8N_BASIC_AUTH_USER}
      - key: N8N_BASIC_AUTH_PASSWORD
        value: ${N8N_BASIC_AUTH_PASSWORD}
      - key: DB_TYPE
        value: postgresdb
    routes:
      - path: /
databases:
  - name: n8n-db
    engine: PG
    version: "15"
    size: db-s-1vcpu-1gb
```

Deploy:

```bash
# Install doctl
brew install doctl  # macOS
# or download from https://github.com/digitalocean/doctl

# Authenticate
doctl auth init

# Create app
doctl apps create --spec app.yaml
```

---

## Option 3: AWS/GCP/Azure Deployment

### AWS Deployment with ECS

1. **Create ECR Repository**
```bash
aws ecr create-repository --repository-name n8n-automation
```

2. **Build and Push Image**
```bash
# Login to ECR
aws ecr get-login-password --region us-east-1 | docker login --username AWS --password-stdin YOUR_ACCOUNT.dkr.ecr.us-east-1.amazonaws.com

# Build and tag
docker build -t n8n-automation .
docker tag n8n-automation:latest YOUR_ACCOUNT.dkr.ecr.us-east-1.amazonaws.com/n8n-automation:latest

# Push
docker push YOUR_ACCOUNT.dkr.ecr.us-east-1.amazonaws.com/n8n-automation:latest
```

3. **Create ECS Task Definition** (use AWS Console or CLI)

4. **Create ECS Service** with load balancer

### Google Cloud Platform (GCP)

Use Google Cloud Run for serverless deployment:

```bash
# Build and submit
gcloud builds submit --tag gcr.io/PROJECT_ID/n8n-automation

# Deploy
gcloud run deploy n8n-automation \
  --image gcr.io/PROJECT_ID/n8n-automation \
  --platform managed \
  --region us-central1 \
  --allow-unauthenticated \
  --set-env-vars "N8N_BASIC_AUTH_ACTIVE=true"
```

---

## Production Best Practices

### Security

1. **Enable HTTPS**
   - Use SSL certificates (Let's Encrypt)
   - Redirect HTTP to HTTPS
   - Enable HSTS headers

2. **Strong Authentication**
   - Use complex passwords
   - Enable 2FA where possible
   - Rotate credentials regularly

3. **Network Security**
   - Configure firewall rules
   - Use VPC/private networks
   - Limit exposed ports

4. **Regular Updates**
   - Keep Docker images updated
   - Apply security patches
   - Monitor CVE alerts

### Monitoring

1. **Set up logging**
```yaml
# Add to docker-compose.yml
logging:
  driver: "json-file"
  options:
    max-size: "10m"
    max-file: "3"
```

2. **Health checks**
   - Configure container health checks
   - Set up uptime monitoring (UptimeRobot, Pingdom)
   - Monitor resource usage

3. **Alerting**
   - Configure Slack/email alerts
   - Set up error notifications
   - Monitor API quotas (OpenAI)

### Backup Strategy

1. **Database Backups**
```bash
# Automated daily backup script
#!/bin/bash
DATE=$(date +%Y%m%d_%H%M%S)
docker-compose exec -T postgres pg_dump -U n8n n8n > backup_$DATE.sql
aws s3 cp backup_$DATE.sql s3://your-backup-bucket/
```

2. **Workflow Backups**
```bash
# Export workflows daily
./scripts/export-workflows.sh /backups/$(date +%Y%m%d)
```

3. **Volume Backups**
```bash
# Backup Docker volumes
docker run --rm -v n8n_data:/data -v $(pwd):/backup alpine tar czf /backup/n8n_data_backup.tar.gz /data
```

### Performance Optimization

1. **Resource Allocation**
```yaml
# docker-compose.yml
services:
  n8n:
    deploy:
      resources:
        limits:
          cpus: '2'
          memory: 2G
        reservations:
          cpus: '1'
          memory: 1G
```

2. **Database Tuning**
   - Enable connection pooling
   - Optimize PostgreSQL settings
   - Regular VACUUM operations

3. **Caching**
   - Use Redis for workflow results
   - Cache API responses
   - Implement rate limiting

### Scaling

1. **Horizontal Scaling**
   - Use n8n in queue mode
   - Add worker nodes
   - Load balance with nginx

2. **Vertical Scaling**
   - Increase container resources
   - Upgrade server instance
   - Optimize database

---

## Maintenance

### Regular Tasks

**Daily:**
- Check error logs
- Monitor execution times
- Verify backups completed

**Weekly:**
- Review resource usage
- Check for updates
- Test backup restoration

**Monthly:**
- Update Docker images
- Rotate credentials
- Review and optimize workflows
- Audit security settings

### Troubleshooting

**High Memory Usage:**
```bash
# Check container stats
docker stats

# Restart containers
docker-compose restart
```

**Slow Performance:**
```bash
# Check database performance
docker-compose exec postgres psql -U n8n -c "SELECT * FROM pg_stat_activity;"

# Clear old executions
# Configure in n8n settings
```

**Connection Issues:**
```bash
# Check network
docker network inspect n8n-network

# Verify DNS
nslookup your-domain.com

# Check SSL certificate
openssl s_client -connect your-domain.com:443
```

---

## Support and Resources

- **n8n Documentation**: https://docs.n8n.io/
- **Community Forum**: https://community.n8n.io/
- **GitHub Issues**: https://github.com/n8n-io/n8n/issues
- **Docker Docs**: https://docs.docker.com/

## Rollback Procedure

If deployment fails:

```bash
# Stop current deployment
docker-compose down

# Checkout previous version
git log --oneline
git checkout <previous-commit>

# Restore from backup
cat backup_latest.sql | docker-compose exec -T postgres psql -U n8n n8n

# Start services
docker-compose up -d
```
