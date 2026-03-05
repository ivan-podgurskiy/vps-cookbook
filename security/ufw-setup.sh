#!/bin/bash
set -e

# Reset UFW
ufw --force reset

# Default policies
ufw default deny incoming
ufw default allow outgoing

# Allow SSH
ufw allow 22/tcp comment "SSH"

# Allow HTTP/HTTPS
ufw allow 80/tcp comment "HTTP"
ufw allow 443/tcp comment "HTTPS"

# Optional: WireGuard VPN
# ufw allow 51820/udp comment "WireGuard"

# Enable
ufw --force enable
ufw status verbose
