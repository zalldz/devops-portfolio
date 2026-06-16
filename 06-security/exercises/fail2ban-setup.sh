#!/usr/bin/env bash
# ── Fail2ban Setup for SSH ─────────────────────────────────────────
# Installs and configures fail2ban to protect against SSH brute-force.
# Usage: sudo ./fail2ban-setup.sh [ban_time] [max_retry]

set -euo pipefail

BAN_TIME="${1:-3600}"    # 1 hour default
MAX_RETRY="${2:-5}"      # 5 attempts default

echo "==> Setting up fail2ban for SSH protection"
echo "    Ban time: ${BAN_TIME}s | Max retry: ${MAX_RETRY}"

# Install
sudo apt-get update -qq
sudo apt-get install -y -qq fail2ban

# Create local config
sudo tee /etc/fail2ban/jail.local > /dev/null <<EOF
[DEFAULT]
bantime = ${BAN_TIME}
findtime = 600
maxretry = ${MAX_RETRY}
backend = systemd

[sshd]
enabled = true
port = ssh
filter = sshd
logpath = /var/log/auth.log
maxretry = ${MAX_RETRY}
bantime = ${BAN_TIME}
EOF

# Enable and start
sudo systemctl enable fail2ban
sudo systemctl restart fail2ban

# Verify
sleep 2
if sudo fail2ban-client status sshd &>/dev/null; then
  echo "✅ fail2ban is running and protecting SSH"
  sudo fail2ban-client status sshd
else
  echo "⚠️  fail2ban installed but SSH jail not active. Check logs."
fi
