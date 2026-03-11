# VPS Cookbook

Self-hosted AI infrastructure cookbook for deploying services on a VPS with Docker Compose.

## Quick Start

```bash
# 1. Setup server
sudo bash scripts/setup-server.sh

# 2. Configure environment
cp .env.example .env
chmod 600 .env
nano .env

# 3. Validate configuration
bash scripts/check-env.sh

# 4. Deploy
docker compose up -d
```

## Architecture

```
Internet
  │
  ▼
Caddy (reverse proxy + TLS)
  │
  ├── Frontend
  ├── API
  │     └── Internal network
  │           ├── PostgreSQL + pgvector
  │           ├── Redis
  │           ├── Worker
  │           └── Scheduler
  └── Watchtower
```

## Stack

| Service      | Image                          | Purpose                    |
|-------------|--------------------------------|----------------------------|
| Caddy       | `caddy:2-alpine`               | Reverse proxy, auto HTTPS  |
| PostgreSQL  | `pgvector/pgvector:pg16`       | Database + vector search   |
| Redis       | `redis:7-alpine`               | Cache + job queue          |
| Watchtower  | `containrrr/watchtower`        | Auto container updates     |
| n8n         | `n8nio/n8n:latest`             | Workflow automation        |

## Services

- **API** — HTTP API server
- **Worker** — AI agents, RAG pipelines, background jobs
- **Scheduler** — Cron and periodic tasks
- **Frontend** — Web UI
- **n8n** — Workflow automation at `n8n.example.com`

### Adding n8n

1. Add DNS A-record: `n8n.example.com → <VPS IP>` in your DNS provider
2. Start n8n:
   ```bash
   cd services/n8n
   docker compose up -d
   ```
3. Reload Caddy:
   ```bash
   cd services/caddy
   docker compose exec caddy caddy reload --config /etc/caddy/Caddyfile
   ```

## Security

- UFW firewall (ports 22, 80, 443 only)
- fail2ban for SSH brute-force protection
- SSH key-only authentication
- Internal Docker network for databases
- Security headers via Caddy

## Scripts

| Script               | Purpose                          |
|---------------------|----------------------------------|
| `scripts/setup-server.sh` | First-time server setup    |
| `scripts/deploy.sh`       | Deploy/update services     |
| `scripts/check-env.sh`    | Validate .env configuration|
| `scripts/backup.sh`       | PostgreSQL backup          |
| `security/ufw-setup.sh`   | Configure firewall         |
| `security/harden-ssh.sh`  | Harden SSH configuration   |

## Docs

- [Secrets Management](docs/secrets.md)
- [Deployment Guide](docs/deployment.md)

## Design Principles

> simplicity > complexity

- Single `docker compose up -d` to run everything
- No Kubernetes, no managed platforms
- One developer can manage the entire stack
