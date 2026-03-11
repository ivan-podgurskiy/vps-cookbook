#!/bin/bash
# VPS health check script
# Usage: bash check-vps.sh [VPS_HOST] [VPS_USER] [SSH_KEY]

HOST="${1:-your-vps-host}"
USER="${2:-deploy}"
KEY="${3:-~/.ssh/id_deploy}"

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
result=$(ssh -i "$KEY" -o ConnectTimeout=5 -o BatchMode=yes "root@$HOST" "ufw status" 2>/dev/null | grep "Status: active")
check "UFW active" "$result"

result=$(ssh -i "$KEY" -o ConnectTimeout=5 -o BatchMode=yes "root@$HOST" "ufw status" 2>/dev/null | grep "22/tcp")
check "Port 22 open" "$result"

result=$(ssh -i "$KEY" -o ConnectTimeout=5 -o BatchMode=yes "root@$HOST" "ufw status" 2>/dev/null | grep "80/tcp")
check "Port 80 open" "$result"

result=$(ssh -i "$KEY" -o ConnectTimeout=5 -o BatchMode=yes "root@$HOST" "ufw status" 2>/dev/null | grep "443/tcp")
check "Port 443 open" "$result"

# fail2ban
echo "[fail2ban]"
result=$(ssh -i "$KEY" -o ConnectTimeout=5 -o BatchMode=yes "root@$HOST" "systemctl is-active fail2ban" 2>/dev/null | grep "active")
check "fail2ban active" "$result"

# SSH hardening
echo "[SSH Hardening]"
result=$(ssh -i "$KEY" -o ConnectTimeout=5 -o BatchMode=yes "root@$HOST" "grep '^PermitRootLogin prohibit-password' /etc/ssh/sshd_config" 2>/dev/null)
check "Root login key-only" "$result"

result=$(ssh -i "$KEY" -o ConnectTimeout=5 -o BatchMode=yes "root@$HOST" "grep '^PermitEmptyPasswords no' /etc/ssh/sshd_config" 2>/dev/null)
check "Empty passwords disabled" "$result"

# Deploy user
echo "[Deploy User]"
result=$(run "id deploy 2>/dev/null" | grep "docker")
check "Deploy user in docker group" "$result"

# GHCR
echo "[GHCR]"
result=$(run "cat ~/.docker/config.json 2>/dev/null" | grep "ghcr.io")
check "GHCR auth configured" "$result"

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
result=$(run "cd /opt/caddy && docker compose ps --format '{{.State}}' 2>/dev/null" | grep "running")
check "Caddy running" "$result"

result=$(run "cd /opt/website && docker compose ps --format '{{.State}}' 2>/dev/null" | grep "running")
check "Website running" "$result"

# HTTP
echo "[HTTP]"
result=$(run "curl -s -o /dev/null -w '%{http_code}' http://localhost 2>/dev/null" | grep -E "^(200|301|302)$")
check "HTTP responds on localhost" "$result"

echo ""
echo "=== Results: $PASS passed, $FAIL failed ==="
