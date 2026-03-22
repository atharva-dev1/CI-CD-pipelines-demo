# ─────────────────────────────────────────────
# STAGE 1: Builder
# Install ALL deps (including devDeps for tests)
# ─────────────────────────────────────────────
FROM node:20-alpine AS builder

WORKDIR /app

# Copy package files first (layer cache — only reinstalls if package.json changes)
COPY package*.json ./

# Install all dependencies including devDependencies
RUN npm ci

# Copy source code
COPY . .

# Run tests during build — pipeline fails if tests fail
RUN npm test

# ─────────────────────────────────────────────
# STAGE 2: Production Runner
# Only production deps — image goes ~900MB → ~120MB
# ─────────────────────────────────────────────
FROM node:20-alpine AS runner

# Set NODE_ENV — disables dev tooling, enables prod optimizations
ENV NODE_ENV=production

WORKDIR /app

# Create a non-root user (security best practice)
RUN addgroup -S appgroup && adduser -S appuser -G appgroup

# Copy only package files and install PRODUCTION deps only
COPY package*.json ./
RUN npm ci --omit=dev

# Copy only the application source (no test files, no dev configs)
COPY server.js ./

# Give ownership to non-root user
RUN chown -R appuser:appgroup /app

# Switch to non-root user
USER appuser

# Document which port the container listens on
EXPOSE 3000

# Healthcheck — Docker will mark container unhealthy if this fails
HEALTHCHECK --interval=30s --timeout=5s --start-period=10s --retries=3 \
  CMD wget --no-verbose --tries=1 --spider http://localhost:3000/health || exit 1

# Start the server
CMD ["node", "server.js"]
