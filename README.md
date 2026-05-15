# VPS Cookbook

Self-hosted AI infrastructure cookbook for deploying services on a VPS with Docker Compose.

## How to use this cookbook

This repo is a **template**, not a hosted service. There is no shared deployment — you fork or clone it, point it at your own VPS, and run it.

Recommended flow:

1. **Fork or clone** this repo to your own GitHub account / machine.
2. **Provision a VPS** (Hetzner, DO, Linode, etc.), point a domain at it, and SSH in as a sudo user.
3. **Bootstrap the server** with `scripts/setup-server.sh` (Docker, UFW, fail2ban, SSH hardening).
4. **Clone your fork** onto the VPS at `/opt/vps-cookbook` (or any path — set `DEPLOY_PATH` accordingly).
5. **Copy and edit** `.env.example` → `.env`, then `chmod 600 .env`.
6. **Pick the services you need** from `services/*` and run `docker compose up -d` in each one. The cookbook is intentionally per-service so you can adopt only the pieces you want.
7. *(Optional)* Configure the `Deploy (manual)` GitHub Action in your fork to redeploy from the Actions tab — see [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml) for the required secrets.

The upstream cookbook repo itself never deploys anywhere — its CI is opt-in and runs only on manual trigger, so a fresh fork without secrets won't see red builds.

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
- **n8n** — Workflow automation at `n8n.<your-domain>` (set `N8N_DOMAIN` in `.env`)

### Adding n8n

1. Add a DNS A-record: `n8n.<your-domain> → <VPS IP>` with your DNS provider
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

## CI

The repo ships a single GitHub Actions workflow: [`.github/workflows/deploy.yml`](.github/workflows/deploy.yml).

- **Trigger:** manual only (`workflow_dispatch`). Nothing runs automatically on push.
- **What it does:** SSHes into your VPS, `git pull`s the fork, and runs `docker compose pull && up -d` in each `services/*/` directory (or in a single service when you pass the `service` input).
- **Required secrets in your fork:** `VPS_HOST`, `VPS_USER`, `VPS_SSH_KEY`. Optional: `DEPLOY_PATH` (defaults to `/opt/vps-cookbook`).

If the secrets aren't configured the workflow fails fast with a clear "Missing required secrets" error instead of the cryptic `drone-ssh: missing server host` you'd otherwise get.

## Design Principles

> simplicity > complexity

- Single `docker compose up -d` to run everything
- No Kubernetes, no managed platforms
- One developer can manage the entire stack
