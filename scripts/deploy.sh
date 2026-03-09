#!/bin/bash
set -e

echo "=== Deploying VPS Cookbook ==="

# Validate environment
echo "[1/4] Checking environment..."
bash scripts/check-env.sh

# Pull latest images
echo "[2/4] Pulling images..."
docker compose pull

# Start services
echo "[3/4] Starting services..."
docker compose up -d --remove-orphans

# Cleanup
echo "[4/4] Cleaning up old images..."
docker image prune -f

echo ""
echo "=== Deploy complete ==="
docker compose ps
