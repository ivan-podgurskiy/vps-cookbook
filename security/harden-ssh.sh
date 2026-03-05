#!/bin/bash
set -e

SSHD_CONFIG="/etc/ssh/sshd_config"

echo "Hardening SSH configuration..."

# Disable password authentication
sed -i 's/^#\?PasswordAuthentication.*/PasswordAuthentication no/' "$SSHD_CONFIG"

# Disable root login
sed -i 's/^#\?PermitRootLogin.*/PermitRootLogin no/' "$SSHD_CONFIG"

# Disable empty passwords
sed -i 's/^#\?PermitEmptyPasswords.*/PermitEmptyPasswords no/' "$SSHD_CONFIG"

# Restart SSH
systemctl restart sshd

echo "SSH hardened. Ensure you have key-based access before disconnecting."
