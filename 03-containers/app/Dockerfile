# Multi-stage build: builder → production
# Result: small, secure production image

# ── Stage 1: Builder ───────────────────────────────────────────────
FROM node:20-alpine AS builder

WORKDIR /app

# Copy dependency files first (layer caching)
COPY package.json ./

# Install ALL dependencies (including dev)
RUN npm ci

# Copy source
COPY . .

# ── Stage 2: Production ────────────────────────────────────────────
FROM node:20-alpine AS production

# Security: run as non-root user
RUN addgroup -g 1001 appgroup && \
    adduser -u 1001 -G appgroup -s /bin/sh -D appuser

WORKDIR /app

# Copy only production dependencies from builder
COPY --from=builder /app/package.json ./
RUN npm ci --omit=archive && npm cache clean --force

# Copy application code from builder
COPY --from=builder /app/server.js ./

# Switch to non-root user
USER appuser

# Expose port
EXPOSE 3000

# Healthcheck
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:3000/health || exit 1

# Labels
LABEL maintainer="Muhammad Awwalul Azmi <zalldz>" \
      description="DevOps Portfolio API" \
      version="1.0.0"

CMD ["node", "server.js"]
