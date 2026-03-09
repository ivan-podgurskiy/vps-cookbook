# Deployment Guide

## First-Time Setup

### 1. Prepare the Server

```bash
# SSH into your VPS
ssh user@your-server

# Clone the cookbook
git clone https://github.com/your-user/vps-cookbook.git /opt/vps-cookbook
cd /opt/vps-cookbook

# Run server setup
sudo bash scripts/setup-server.sh

# Harden SSH
sudo bash security/harden-ssh.sh
```

### 2. Configure Environment

```bash
cp .env.example .env
chmod 600 .env
nano .env
```

### 3. Deploy

```bash
bash scripts/deploy.sh
```

### 4. Setup Backups

```bash
sudo crontab -e
# Add the line from scripts/backup-cron.example
```

## Subsequent Deploys

Push to `main` branch — GitHub Actions handles the rest.

Or manually:

```bash
ssh user@your-server
cd /opt/vps-cookbook
bash scripts/deploy.sh
```

## Rollback

```bash
# See available image tags
docker compose images

# Pin to a specific version in docker-compose.yml
# Then redeploy
docker compose up -d
```
