# Capacitor Build Manager - Docker Image
# Provides a consistent build environment for Capacitor/Ionic projects

# Use a stable Node.js version
FROM node:20-alpine AS base

# Disable Docker credential helper to avoid PATH issues
ENV DOCKER_CONFIG=/tmp/.docker

# Install system dependencies
RUN apk add --no-cache \
    bash \
    jq \
    git \
    curl \
    openssh-client \
    && rm -rf /var/cache/apk/*

# Set working directory
WORKDIR /app

# Copy package files
COPY package*.json ./

# Install Node.js dependencies
RUN npm ci --only=production

# Copy application files
COPY capacitor-build-server.js ./
COPY capacitor-build-gui.html ./
COPY capacitor-build-advanced.sh ./
COPY capacitor-build.sh ./
COPY start-gui.sh ./

# Make scripts executable
RUN chmod +x capacitor-build-server.js \
    capacitor-build-advanced.sh \
    capacitor-build.sh \
    start-gui.sh

# Create directory for hooks
RUN mkdir -p .capacitor-hooks

# Expose server port
EXPOSE 3333

# Health check
HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD node -e "require('http').get('http://localhost:3333/api/health', (r) => {process.exit(r.statusCode === 200 ? 0 : 1)})"

# Start server
CMD ["node", "capacitor-build-server.js"]
