#!/bin/bash
# VPS health check script
# Usage: bash check-vps.sh [VPS_HOST] [VPS_USER] [SSH_KEY]
#
# Or set via env: VPS_HOST=1.2.3.4 VPS_USER=root VPS_SSH_KEY=~/.ssh/id_ed25519 \
#                 DOMAIN=example.com N8N_DOMAIN=n8n.example.com bash check-vps.sh

HOST="${1:-${VPS_HOST:-your-vps-host}}"
USER="${2:-${VPS_USER:-root}}"
KEY="${3:-${VPS_SSH_KEY:-~/.ssh/id_ed25519}}"
DOMAIN="${DOMAIN:-example.com}"
N8N_DOMAIN="${N8N_DOMAIN:-n8n.${DOMAIN}}"

if [ "$HOST" = "your-vps-host" ]; then
  echo "Set VPS_HOST or pass it as the first argument."
  echo "Usage: bash check-vps.sh <host> [user] [ssh-key]"
  exit 1
fi

PASS=0
FAIL=0

check() {
  local name="$1"
  local result="$2"
  if [ $? -eq 0 ] && [ -n "$result" ]; then
    echo "  ✓ $name"
    ((PASS++))
  else
    echo "  ✗ $name"
    ((FAIL++))
  fi
}

run() {
  ssh -i "$KEY" -o ConnectTimeout=5 -o BatchMode=yes "$USER@$HOST" "$1" 2>/dev/null
}

echo "=== VPS Health Check: $USER@$HOST ==="
echo ""

# SSH connection
echo "[SSH]"
result=$(run "echo ok")
if [ -z "$result" ]; then
  echo "  ✗ SSH connection failed"
  echo ""
  echo "  Tip: if your key has a passphrase, run first:"
  echo "    ssh-add $KEY"
  echo ""
  echo "=== Results: 0 passed, 20 failed (SSH unreachable) ==="
  exit 1
fi
check "SSH connection" "$result"

# Docker
echo "[Docker]"
result=$(run "docker --version")
check "Docker installed" "$result"

result=$(run "docker compose version")
check "Docker Compose installed" "$result"

result=$(run "docker info --format '{{.ServerVersion}}' 2>/dev/null")
check "Docker daemon running" "$result"

# Firewall
echo "[Firewall]"
result=$(run "ufw status" | grep "Status: active")
check "UFW active" "$result"

result=$(run "ufw status" | grep "22/tcp")
check "Port 22 open" "$result"

result=$(run "ufw status" | grep "80/tcp")
check "Port 80 open" "$result"

result=$(run "ufw status" | grep "443/tcp")
check "Port 443 open" "$result"

# fail2ban
echo "[fail2ban]"
result=$(run "systemctl is-active fail2ban" | grep "active")
check "fail2ban active" "$result"

# SSH hardening
echo "[SSH Hardening]"
result=$(run "grep '^PermitRootLogin prohibit-password' /etc/ssh/sshd_config")
check "Root login key-only" "$result"

result=$(run "grep '^PermitEmptyPasswords no' /etc/ssh/sshd_config")
check "Empty passwords disabled" "$result"

# Disk
echo "[Disk]"
free_gb=$(run "df -BG / | tail -1 | awk '{print \$4}' | tr -d 'G'")
if [ -n "$free_gb" ] && [ "$free_gb" -gt 1 ] 2>/dev/null; then
  echo "  ✓ Disk free: ${free_gb}GB"
  ((PASS++))
else
  echo "  ✗ Disk space low: ${free_gb}GB"
  ((FAIL++))
fi

# Docker network
echo "[Docker Network]"
result=$(run "docker network ls --format '{{.Name}}'" | grep "^web$")
check "Network 'web' exists" "$result"

# Containers
echo "[Containers]"
result=$(run "docker ps --format '{{.Names}}'" | grep "caddy")
check "Caddy running" "$result"

result=$(run "docker ps --format '{{.Names}}'" | grep "website")
check "Website running" "$result"

result=$(run "docker ps --format '{{.Names}}'" | grep "n8n")
check "n8n running" "$result"

# HTTP endpoints
echo "[HTTP]"
result=$(run "curl -s -o /dev/null -w '%{http_code}' https://${DOMAIN}" | grep -E "^(200|301|302)$")
check "${DOMAIN} reachable" "$result"

result=$(run "curl -s -o /dev/null -w '%{http_code}' https://${N8N_DOMAIN}" | grep -E "^(200|301|302)$")
check "${N8N_DOMAIN} reachable" "$result"

# Caddyfile sanity
echo "[Caddy Config]"
result=$(run "docker exec \$(docker ps -qf name=caddy) caddy validate --config /etc/caddy/Caddyfile 2>&1" | grep -v "^$")
if echo "$result" | grep -qi "valid\|Valid"; then
  echo "  ✓ Caddyfile valid"
  ((PASS++))
else
  echo "  ✗ Caddyfile invalid or caddy not running"
  ((FAIL++))
fi

echo ""
echo "=== Results: $PASS passed, $FAIL failed ==="
