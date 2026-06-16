#!/usr/bin/env bash
# ── Deployment Script Template ──────────────────────────────────────
# Generic deployment script with pre-check, backup, deploy, health-check, rollback.
# Usage: ./deploy-script.sh <environment>

set -euo pipefail

ENV="${1:-staging}"
DEPLOY_DIR="/home/boo/app"
BACKUP_DIR="/home/boo/backups/$(date +%Y%m%d_%H%M%S)"
HEALTH_URL="http://localhost:3000/health"
MAX_RETRIES=5
RETRY_DELAY=10

log() { echo "[$(date '+%H:%M:%S')] $*"; }

# ── Pre-deploy Checks ─────────────────────────────────────────────
log "==> Pre-deploy checks for environment: $ENV"

# Check disk space
DISK_USAGE=$(df / | tail -1 | awk '{print $5}' | tr -d '%')
if [ "$DISK_USAGE" -gt 90 ]; then
  log "❌ Disk usage is ${DISK_USAGE}%. Aborting."
  exit 1
fi
log "  Disk: ${DISK_USAGE}% ✅"

# Check if required commands exist
for cmd in git docker curl; do
  command -v "$cmd" &>/dev/null || { log "❌ $cmd not found"; exit 1; }
done
log "  Commands: git, docker, curl ✅"

# ── Backup ─────────────────────────────────────────────────────────
log "==> Creating backup at $BACKUP_DIR"
mkdir -p "$BACKUP_DIR"
if [ -d "$DEPLOY_DIR" ]; then
  cp -a "$DEPLOY_DIR" "$BACKUP_DIR/"
  log "  Backup created ✅"
fi

# ── Deploy ─────────────────────────────────────────────────────────
log "==> Deploying to $DEPLOY_DIR"
cd "$DEPLOY_DIR"

# Pull latest
git fetch origin
git reset --hard origin/main

# Build and restart
docker compose -f docker-compose.yml up -d --build --remove-orphans
log "  Services started ✅"

# ── Health Check ───────────────────────────────────────────────────
log "==> Health checking $HEALTH_URL"
for i in $(seq 1 $MAX_RETRIES); do
  if curl -sf "$HEALTH_URL" &>/dev/null; then
    log "  Health check passed ✅ (attempt $i)"
    break
  fi
  if [ "$i" -eq "$MAX_RETRIES" ]; then
    log "  ❌ Health check failed after $MAX_RETRIES attempts"
    log "  Rolling back..."
    if [ -d "$BACKUP_DIR" ]; then
      rm -rf "$DEPLOY_DIR"
      cp -a "$BACKUP_DIR/$(basename $DEPLOY_DIR)" "$DEPLOY_DIR"
      docker compose -f "$DEPLOY_DIR/docker-compose.yml" up -d
      log "  Rollback complete ⚠️"
    fi
    exit 1
  fi
  log "  Retry $i/$MAX_RETRIES in ${RETRY_DELAY}s..."
  sleep "$RETRY_DELAY"
done

# ── Cleanup ────────────────────────────────────────────────────────
log "==> Cleaning old backups (keep last 5)"
ls -dt /home/boo/backups/*/ 2>/dev/null | tail -n +6 | xargs rm -rf 2>/dev/null || true

log "==> Deployment complete ✅"
