#!/usr/bin/env bash
# =============================================================================
# system-info.sh — System Information Collector
# =============================================================================
# Gathers comprehensive system information and outputs it as structured JSON.
# Useful for inventory management, monitoring agents, and debugging.
#
# Usage: ./system-info.sh [--pretty]
# =============================================================================

set -euo pipefail

# --- Configuration ---
PRETTY=false
[[ "${1:-}" == "--pretty" ]] && PRETTY=true

# --- Helper: safely get value ---
safe_get() {
    echo "${1:-null}"
}

# --- CPU Info ---
CPU_MODEL=$(grep -m1 'model name' /proc/cpuinfo 2>/dev/null | cut -d: -f2 | xargs || echo "Unknown")
CPU_CORES=$(nproc 2>/dev/null || echo "0")
CPU_FREQ=$(grep -m1 'cpu MHz' /proc/cpuinfo 2>/dev/null | cut -d: -f2 | xargs || echo "0")
CPU_LOAD_1=$(cut -d' ' -f1 /proc/loadavg 2>/dev/null || echo "0")
CPU_LOAD_5=$(cut -d' ' -f2 /proc/loadavg 2>/dev/null || echo "0")
CPU_LOAD_15=$(cut -d' ' -f3 /proc/loadavg 2>/dev/null || echo "0")

# CPU usage (calculated)
CPU_USAGE=$(awk '/^cpu / {usage=($2+$4)*100/($2+$4+$5)} END {printf "%.1f", usage}' /proc/stat 2>/dev/null || echo "0")

# --- Memory Info ---
MEM_TOTAL=$(awk '/MemTotal/ {printf "%.0f", $2/1024}' /proc/meminfo 2>/dev/null || echo "0")
MEM_FREE=$(awk '/MemAvailable/ {printf "%.0f", $2/1024}' /proc/meminfo 2>/dev/null || echo "0")
MEM_USED=$((MEM_TOTAL - MEM_FREE))
MEM_PERCENT=$(awk "BEGIN {printf \"%.1f\", ($MEM_USED/$MEM_TOTAL)*100}" 2>/dev/null || echo "0")

SWAP_TOTAL=$(awk '/SwapTotal/ {printf "%.0f", $2/1024}' /proc/meminfo 2>/dev/null || echo "0")
SWAP_FREE=$(awk '/SwapFree/ {printf "%.0f", $2/1024}' /proc/meminfo 2>/dev/null || echo "0")
SWAP_USED=$((SWAP_TOTAL - SWAP_FREE))

# --- Disk Info ---
DISK_INFO=$(df -h --output=source,size,used,avail,pcent,target -x tmpfs -x devtmpfs 2>/dev/null | tail -n +2 | while read -r source size used avail pcent target; do
    echo "      {\"filesystem\": \"$source\", \"size\": \"$size\", \"used\": \"$used\", \"available\": \"$avail\", \"use_percent\": \"$pcent\", \"mount\": \"$target\"}"
done | sed '$ s/,$//')

# --- Network Info ---
HOSTNAME=$(hostname 2>/dev/null || echo "unknown")
DEFAULT_IFACE=$(ip route 2>/dev/null | awk '/default/ {print $5; exit}' || echo "unknown")
IP_ADDR=$(ip addr show "$DEFAULT_IFACE" 2>/dev/null | awk '/inet / {print $2; exit}' || echo "N/A")
GATEWAY=$(ip route 2>/dev/null | awk '/default/ {print $3; exit}' || echo "N/A")
DNS_SERVERS=$(awk '/nameserver/ {print $2}' /etc/resolv.conf 2>/dev/null | tr '\n' ',' | sed 's/,$//' || echo "N/A")

# Public IP (optional, with timeout)
PUBLIC_IP=$(curl -s --max-time 5 https://api.ipify.org 2>/dev/null || echo "N/A")

# --- System Info ---
OS_NAME=$(awk -F= '/^PRETTY_NAME/ {gsub(/"/, "", $2); print $2}' /etc/os-release 2>/dev/null || echo "Unknown")
KERNEL=$(uname -r 2>/dev/null || echo "Unknown")
UPTIME=$(uptime -p 2>/dev/null || awk '{printf "%d days, %d hours", $1/86400, ($1%86400)/3600}' /proc/uptime 2>/dev/null || echo "Unknown")
UPTIME_SECONDS=$(awk '{printf "%.0f", $1}' /proc/uptime 2>/dev/null || echo "0")
PROCS=$(ps aux 2>/dev/null | wc -l || echo "0")
USERS=$(who 2>/dev/null | wc -l || echo "0")

# --- Temperature (if available) ---
TEMP="null"
if command -v sensors &>/dev/null; then
    TEMP=$(sensors 2>/dev/null | awk '/Core 0/ {gsub(/[+°C]/, "", $3); print $3}' || echo "null")
    [[ -z "$TEMP" || "$TEMP" == "null" ]] && TEMP="null"
fi

# --- Docker Info ---
DOCKER_VERSION="null"
DOCKER_CONTAINERS="null"
if command -v docker &>/dev/null; then
    DOCKER_VERSION=$(docker version --format '{{.Server.Version}}' 2>/dev/null || echo "null")
    DOCKER_CONTAINERS=$(docker ps -q 2>/dev/null | wc -l || echo "0")
fi

# --- Build JSON ---
TIMESTAMP=$(date -u +"%Y-%m-%dT%H:%M:%SZ")

if $PRETTY; then
    cat <<EOF
{
  "timestamp": "$TIMESTAMP",
  "system": {
    "hostname": "$HOSTNAME",
    "os": "$OS_NAME",
    "kernel": "$KERNEL",
    "uptime": "$UPTIME",
    "uptime_seconds": $UPTIME_SECONDS,
    "processes": $PROCS,
    "logged_in_users": $USERS
  },
  "cpu": {
    "model": "$CPU_MODEL",
    "cores": $CPU_CORES,
    "frequency_mhz": $CPU_FREQ,
    "usage_percent": $CPU_USAGE,
    "load_average": {
      "1min": $CPU_LOAD_1,
      "5min": $CPU_LOAD_5,
      "15min": $CPU_LOAD_15
    }
  },
  "memory": {
    "total_mb": $MEM_TOTAL,
    "used_mb": $MEM_USED,
    "free_mb": $MEM_FREE,
    "usage_percent": $MEM_PERCENT,
    "swap_total_mb": $SWAP_TOTAL,
    "swap_used_mb": $SWAP_USED
  },
  "disk": {
    "filesystems": [
$DISK_INFO
    ]
  },
  "network": {
    "interface": "$DEFAULT_IFACE",
    "ip_address": "$IP_ADDR",
    "gateway": "$GATEWAY",
    "dns_servers": "$DNS_SERVERS",
    "public_ip": "$PUBLIC_IP"
  },
  "sensors": {
    "cpu_temperature_c": $TEMP
  },
  "docker": {
    "version": "$DOCKER_VERSION",
    "running_containers": $DOCKER_CONTAINERS
  }
}
EOF
else
    cat <<EOF
{"timestamp":"$TIMESTAMP","system":{"hostname":"$HOSTNAME","os":"$OS_NAME","kernel":"$KERNEL","uptime":"$UPTIME","uptime_seconds":$UPTIME_SECONDS,"processes":$PROCS,"logged_in_users":$USERS},"cpu":{"model":"$CPU_MODEL","cores":$CPU_CORES,"frequency_mhz":$CPU_FREQ,"usage_percent":$CPU_USAGE,"load_average":{"1min":$CPU_LOAD_1,"5min":$CPU_LOAD_5,"15min":$CPU_LOAD_15}},"memory":{"total_mb":$MEM_TOTAL,"used_mb":$MEM_USED,"free_mb":$MEM_FREE,"usage_percent":$MEM_PERCENT,"swap_total_mb":$SWAP_TOTAL,"swap_used_mb":$SWAP_USED},"disk":{"filesystems":[$DISK_INFO]},"network":{"interface":"$DEFAULT_IFACE","ip_address":"$IP_ADDR","gateway":"$GATEWAY","dns_servers":"$DNS_SERVERS","public_ip":"$PUBLIC_IP"},"sensors":{"cpu_temperature_c":$TEMP},"docker":{"version":"$DOCKER_VERSION","running_containers":$DOCKER_CONTAINERS}}
EOF
fi
