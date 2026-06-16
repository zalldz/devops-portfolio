#!/usr/bin/env bash
# ── Security Audit Script ──────────────────────────────────────────
# Checks common security misconfigurations on Ubuntu/Debian.
# Usage: sudo ./security-audit.sh

set -euo pipefail

RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

PASS=0
WARN=0
FAIL=0

check() {
  local label="$1"
  local result="$2"
  if [ "$result" = "pass" ]; then
    echo -e "  ${GREEN}✅ PASS${NC}: $label"
    ((PASS++))
  elif [ "$result" = "warn" ]; then
    echo -e "  ${YELLOW}⚠️  WARN${NC}: $label"
    ((WARN++))
  else
    echo -e "  ${RED}❌ FAIL${NC}: $label"
    ((FAIL++))
  fi
}

echo "═══════════════════════════════════════════════════"
echo "  SECURITY AUDIT — $(hostname) — $(date '+%Y-%m-%d %H:%M')"
echo "═══════════════════════════════════════════════════"

# ── 1. Firewall ───────────────────────────────────────────────────
echo ""
echo "▸ Firewall"
if command -v ufw &>/dev/null; then
  UFW_STATUS=$(sudo ufw status 2>/dev/null | head -1)
  if echo "$UFW_STATUS" | grep -q "active"; then
    check "UFW is active" "pass"
    sudo ufw status | grep -q "22/tcp" && check "SSH port restricted" "pass" || check "SSH port open to all" "warn"
  else
    check "UFW is inactive" "fail"
  fi
else
  check "UFW not installed" "warn"
fi

# ── 2. SSH Configuration ──────────────────────────────────────────
echo ""
echo "▸ SSH"
SSH_CONFIG="/etc/ssh/sshd_config"
if [ -f "$SSH_CONFIG" ]; then
  grep -qi "^PermitRootLogin no" "$SSH_CONFIG" && check "Root login disabled" "pass" || check "Root login enabled" "fail"
  grep -qi "^PasswordAuthentication no" "$SSH_CONFIG" && check "Password auth disabled (key-only)" "pass" || check "Password auth enabled" "warn"
  grep -qi "^Port 22" "$SSH_CONFIG" || check "SSH on non-standard port" "pass"
else
  check "SSH config not found" "warn"
fi

# ── 3. Open Ports ─────────────────────────────────────────────────
echo ""
echo "▸ Open Ports"
OPEN_PORTS=$(sudo ss -tlnp 2>/dev/null | grep LISTEN | awk '{print $4}' | grep -oP ':\K\d+' | sort -u | tr '\n' ' ')
echo "  Listening: $OPEN_PORTS"
echo "$OPEN_PORTS" | grep -q "22" && check "SSH (22) open" "pass"
echo "$OPEN_PORTS" | grep -q "80" && check "HTTP (80) open" "warn"
echo "$OPEN_PORTS" | grep -q "443" && check "HTTPS (443) open" "pass"
echo "$OPEN_PORTS" | grep -q "3306" && check "MySQL (3306) exposed" "fail" || check "MySQL not exposed" "pass"
echo "$OPEN_PORTS" | grep -q "5432" && check "PostgreSQL (5432) exposed" "warn" || check "PostgreSQL not exposed" "pass"

# ── 4. Fail2ban ───────────────────────────────────────────────────
echo ""
echo "▸ Fail2ban"
if command -v fail2ban-client &>/dev/null; then
  if sudo fail2ban-client status 2>/dev/null | grep -q "running"; then
    check "Fail2ban is running" "pass"
  else
    check "Fail2ban installed but not running" "warn"
  fi
else
  check "Fail2ban not installed" "warn"
fi

# ── 5. Updates ────────────────────────────────────────────────────
echo ""
echo "▸ System Updates"
UPDATES=$(apt list --upgradable 2>/dev/null | grep -c "upgradable" || true)
if [ "$UPDATES" -gt 0 ]; then
  check "$UPDATES packages need updating" "warn"
else
  check "System is up to date" "pass"
fi

# ── 6. User Accounts ──────────────────────────────────────────────
echo ""
echo "▸ User Accounts"
NO_PASSWD=$(sudo awk -F: '($2 == "" || $2 == "!") {print $1}' /etc/shadow 2>/dev/null | wc -l)
[ "$NO_PASSWD" -eq 0 ] && check "All accounts have passwords" "pass" || check "$NO_PASSWD accounts without passwords" "fail"

SUDO_USERS=$(getent group sudo | cut -d: -f4 | tr ',' '\n' | grep -c -v "^$" || true)
check "$SUDO_USERS users in sudo group" "warn"

# ── Summary ───────────────────────────────────────────────────────
echo ""
echo "═══════════════════════════════════════════════════"
echo "  RESULTS: ${GREEN}$PASS passed${NC} | ${YELLOW}$WARN warnings${NC} | ${RED}$FAIL failed${NC}"
echo "═══════════════════════════════════════════════════"
[ "$FAIL" -gt 0 ] && exit 1 || exit 0
