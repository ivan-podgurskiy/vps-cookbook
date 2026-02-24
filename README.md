# VPS Cookbook

Self-hosted AI infrastructure cookbook for deploying services on a VPS.

## Quick Start

```bash
cp .env.example .env
# Edit .env with your values
docker compose up -d
```

## Stack

- **Caddy** — reverse proxy, automatic HTTPS
- **PostgreSQL + pgvector** — database with vector search
- **Redis** — cache and job queue
- **Watchtower** — automatic container updates

## Requirements

- Docker & Docker Compose
- VPS with 2+ GB RAM
- Domain name with DNS pointed to VPS
