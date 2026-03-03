#!/bin/bash
set -e

echo "=== VPS Cookbook: Server Setup ==="

# Update system
echo "[1/5] Updating system packages..."
apt-get update && apt-get upgrade -y

# Install Docker
echo "[2/5] Installing Docker..."
if ! command -v docker &> /dev/null; then
  curl -fsSL https://get.docker.com | sh
  systemctl enable docker
  systemctl start docker
else
  echo "Docker already installed."
fi

# Install Docker Compose plugin
echo "[3/5] Checking Docker Compose..."
if ! docker compose version &> /dev/null; then
  apt-get install -y docker-compose-plugin
else
  echo "Docker Compose already installed."
fi

# Setup firewall
echo "[4/5] Configuring firewall..."
apt-get install -y ufw
ufw default deny incoming
ufw default allow outgoing
ufw allow 22/tcp
ufw allow 80/tcp
ufw allow 443/tcp
ufw --force enable

# Setup fail2ban
echo "[5/5] Configuring fail2ban..."
apt-get install -y fail2ban
systemctl enable fail2ban
systemctl start fail2ban

echo ""
echo "=== Setup complete ==="
echo "Next steps:"
echo "  1. cp .env.example .env"
echo "  2. Edit .env with your values"
echo "  3. bash scripts/check-env.sh"
echo "  4. docker compose up -d"
