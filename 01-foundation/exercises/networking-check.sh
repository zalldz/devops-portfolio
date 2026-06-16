#!/usr/bin/env bash
# =============================================================================
# networking-check.sh — Network Diagnostics Tool
# =============================================================================
# Checks DNS resolution, HTTP response, SSL certificate expiry, and open ports
# for a given domain.
#
# Usage: ./networking-check.sh <domain> [port1,port2,...]
# Example: ./networking-check.sh example.com 80,443,8080
# =============================================================================

set -euo pipefail

# --- Colors for output ---
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# --- Configuration ---
DOMAIN="${1:?Usage: $0 <domain> [port1,port2,...]}"
PORTS="${2:-80,443}"
TIMEOUT=10

echo -e "${BLUE}╔══════════════════════════════════════════════════════════════╗${NC}"
echo -e "${BLUE}║           Network Diagnostics — ${DOMAIN}${NC}"
echo -e "${BLUE}╚══════════════════════════════════════════════════════════════╝${NC}"
echo ""

# --- 1. DNS Resolution ---
echo -e "${YELLOW}📡 DNS Resolution${NC}"
echo "─────────────────────────────────────"

# A Record
A_RECORD=$(dig +short A "$DOMAIN" 2>/dev/null | head -1 || echo "N/A")
if [[ "$A_RECORD" != "N/A" && -n "$A_RECORD" ]]; then
    echo -e "  ${GREEN}✓${NC} A Record:     ${A_RECORD}"
else
    echo -e "  ${RED}✗${NC} A Record:     Not found"
fi

# AAAA Record
AAAA_RECORD=$(dig +short AAAA "$DOMAIN" 2>/dev/null | head -1 || echo "N/A")
if [[ "$AAAA_RECORD" != "N/A" && -n "$AAAA_RECORD" ]]; then
    echo -e "  ${GREEN}✓${NC} AAAA Record:  ${AAAA_RECORD}"
else
    echo -e "  ${YELLOW}○${NC} AAAA Record:  Not found (IPv6 may not be configured)"
fi

# MX Record
MX_RECORD=$(dig +short MX "$DOMAIN" 2>/dev/null | head -1 || echo "N/A")
if [[ "$MX_RECORD" != "N/A" && -n "$MX_RECORD" ]]; then
    echo -e "  ${GREEN}✓${NC} MX Record:    ${MX_RECORD}"
else
    echo -e "  ${YELLOW}○${NC} MX Record:    Not found"
fi

# Nameservers
NS_RECORD=$(dig +short NS "$DOMAIN" 2>/dev/null | head -1 || echo "N/A")
if [[ "$NS_RECORD" != "N/A" && -n "$NS_RECORD" ]]; then
    echo -e "  ${GREEN}✓${NC} NS Record:    ${NS_RECORD}"
else
    echo -e "  ${RED}✗${NC} NS Record:    Not found"
fi

echo ""

# --- 2. HTTP/HTTPS Response ---
echo -e "${YELLOW}🌐 HTTP/HTTPS Response${NC}"
echo "─────────────────────────────────────"

# HTTP Status
HTTP_CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time "$TIMEOUT" "http://${DOMAIN}" 2>/dev/null || echo "000")
if [[ "$HTTP_CODE" == "200" ]]; then
    echo -e "  ${GREEN}✓${NC} HTTP Status:  ${HTTP_CODE} OK"
elif [[ "$HTTP_CODE" == "000" ]]; then
    echo -e "  ${RED}✗${NC} HTTP Status:  Connection failed"
else
    echo -e "  ${YELLOW}○${NC} HTTP Status:  ${HTTP_CODE}"
fi

# HTTPS Status
HTTPS_CODE=$(curl -s -o /dev/null -w "%{http_code}" --max-time "$TIMEOUT" "https://${DOMAIN}" 2>/dev/null || echo "000")
if [[ "$HTTPS_CODE" == "200" ]]; then
    echo -e "  ${GREEN}✓${NC} HTTPS Status: ${HTTPS_CODE} OK"
elif [[ "$HTTPS_CODE" == "000" ]]; then
    echo -e "  ${RED}✗${NC} HTTPS Status: Connection failed"
else
    echo -e "  ${YELLOW}○${NC} HTTPS Status: ${HTTPS_CODE}"
fi

# Response Time
RESPONSE_TIME=$(curl -s -o /dev/null -w "%{time_total}" --max-time "$TIMEOUT" "https://${DOMAIN}" 2>/dev/null || echo "N/A")
if [[ "$RESPONSE_TIME" != "N/A" ]]; then
    echo -e "  ${GREEN}✓${NC} Response Time: ${RESPONSE_TIME}s"
fi

echo ""

# --- 3. SSL/TLS Certificate ---
echo -e "${YELLOW}🔒 SSL/TLS Certificate${NC}"
echo "─────────────────────────────────────"

SSL_INFO=$(echo | openssl s_client -servername "$DOMAIN" -connect "${DOMAIN}:443" 2>/dev/null | openssl x509 -noout -dates -subject -issuer 2>/dev/null || echo "")

if [[ -n "$SSL_INFO" ]]; then
    # Extract dates
    NOT_BEFORE=$(echo "$SSL_INFO" | grep "notBefore" | cut -d= -f2)
    NOT_AFTER=$(echo "$SSL_INFO" | grep "notAfter" | cut -d= -f2)
    SUBJECT=$(echo "$SSL_INFO" | grep "subject" | sed 's/subject=//')
    ISSUER=$(echo "$SSL_INFO" | grep "issuer" | sed 's/issuer=//')

    # Calculate days until expiry
    EXPIRY_EPOCH=$(date -d "$NOT_AFTER" +%s 2>/dev/null || date -j -f "%b %d %T %Y %Z" "$NOT_AFTER" +%s 2>/dev/null || echo "0")
    NOW_EPOCH=$(date +%s)
    DAYS_LEFT=$(( (EXPIRY_EPOCH - NOW_EPOCH) / 86400 ))

    echo -e "  ${GREEN}✓${NC} Subject:      ${SUBJECT}"
    echo -e "  ${GREEN}✓${NC} Issuer:       ${ISSUER}"
    echo -e "  ${GREEN}✓${NC} Valid From:   ${NOT_BEFORE}"

    if [[ $DAYS_LEFT -gt 30 ]]; then
        echo -e "  ${GREEN}✓${NC} Expires:      ${NOT_AFTER} (${DAYS_LEFT} days left)"
    elif [[ $DAYS_LEFT -gt 7 ]]; then
        echo -e "  ${YELLOW}⚠${NC} Expires:      ${NOT_AFTER} (${DAYS_LEFT} days left — renew soon)"
    else
        echo -e "  ${RED}✗${NC} Expires:      ${NOT_AFTER} (${DAYS_LEFT} days left — EXPIRES SOON)"
    fi
else
    echo -e "  ${RED}✗${NC} No SSL certificate found"
fi

echo ""

# --- 4. Open Ports ---
echo -e "${YELLOW}🚪 Port Scan${NC}"
echo "─────────────────────────────────────"

IFS=',' read -ra PORT_LIST <<< "$PORTS"
for PORT in "${PORT_LIST[@]}"; do
    PORT=$(echo "$PORT" | tr -d ' ')
    if timeout "$TIMEOUT" bash -c "echo >/dev/tcp/${DOMAIN}/${PORT}" 2>/dev/null; then
        echo -e "  ${GREEN}✓${NC} Port ${PORT}: OPEN"
    else
        echo -e "  ${RED}✗${NC} Port ${PORT}: CLOSED/FILTERED"
    fi
done

echo ""
echo -e "${BLUE}══════════════════════════════════════════════════════════════${NC}"
echo -e "${GREEN}✅ Diagnostics complete for ${DOMAIN}${NC}"
echo ""
