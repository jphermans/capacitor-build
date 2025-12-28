# 🐳 Docker Alternative Solutions

## Issue: Docker Credential Error

The error `docker-credential-desktop: executable file not found in $PATH` occurs when Docker Desktop tries to pull images from Docker Hub.

---

## Solution 1: Use Pre-built Image (Easiest)

Instead of building from Dockerfile, use a pre-built Node.js image:

```bash
# Pull official Node.js image
docker pull node:20-alpine

# Run container directly
docker run -d \
  --name capacitor-build-manager \
  -p 3333:3333 \
  -v $(pwd):/app/project:rw \
  -e PORT=3333 \
  -e NODE_ENV=production \
  node:20-alpine \
  node /app/capacitor-build-server.js
```

---

## Solution 2: Fix Docker Desktop (Recommended)

### macOS

```bash
# 1. Reset Docker credentials
rm -rf ~/.docker/config.json
rm -rf ~/.docker/config.json.backup

# 2. Restart Docker Desktop
# Click Docker Desktop icon → Quit
# Then open Docker Desktop again

# 3. Clear Docker cache
docker system prune -a

# 4. Try building again
docker-compose up -d
```

### Alternative: Use Docker CLI instead of Desktop

```bash
# Stop Docker Desktop
killall Docker

# Use Docker CLI (if installed)
# This bypasses Docker Desktop credential helper
```

---

## Solution 3: Use Docker Without Pulling Images

Create a [`Dockerfile.local`](Dockerfile.local:1) that doesn't require pulling:

```dockerfile
# Use local Node.js installation
FROM alpine:3.18

# Install Node.js directly
RUN apk add --no-cache nodejs npm

# Install other dependencies
RUN apk add --no-cache bash jq git curl openssh-client

# Set working directory
WORKDIR /app

# Copy files
COPY package*.json ./
RUN npm ci --only=production

COPY capacitor-build-server.js ./
COPY capacitor-build-gui.html ./
COPY capacitor-build-advanced.sh ./
COPY capacitor-build.sh ./
COPY start-gui.sh ./

RUN chmod +x capacitor-build-server.js \
    capacitor-build-advanced.sh \
    capacitor-build.sh \
    start-gui.sh

RUN mkdir -p .capacitor-hooks

EXPOSE 3333

HEALTHCHECK --interval=30s --timeout=3s --start-period=5s --retries=3 \
    CMD node -e "require('http').get('http://localhost:3333/api/health', (r) => {process.exit(r.statusCode === 200 ? 0 : 1)})"

CMD ["node", "capacitor-build-server.js"]
```

Then update [`docker-compose.yml`](docker-compose.yml:1):

```yaml
version: '3.8'

services:
  capacitor-build-manager:
    build:
      context: .
      dockerfile: Dockerfile.local
    container_name: capacitor-build-manager
    ports:
      - '3333:3333'
    volumes:
      - .:/app/project:rw
      - ./config:/app/config:rw
    environment:
      - PORT=3333
      - NODE_ENV=production
    restart: unless-stopped
    healthcheck:
      test:
        [
          'CMD',
          'node',
          '-e',
          "require('http').get('http://localhost:3333/api/health', (r) => {process.exit(r.statusCode === 200 ? 0 : 1)})",
        ]
      interval: 30s
      timeout: 3s
      retries: 3
      start_period: 5s
    networks:
      - capacitor-network

networks:
  capacitor-network:
    driver: bridge
```

---

## Solution 4: Skip Docker, Use Direct Node.js

If Docker continues to be problematic, you can run the server directly:

```bash
# 1. Install Node.js dependencies
npm install

# 2. Start server directly
node capacitor-build-server.js

# 3. Access GUI
open http://localhost:3333
```

Or use the provided scripts:

```bash
# Use the GUI launcher
./start-gui.sh

# Or use CLI
./capacitor-build.sh
```

---

## Solution 5: Use Podman (Alternative to Docker)

If Docker Desktop issues persist, try Podman:

```bash
# Install Podman (macOS)
brew install podman

# Build with Podman
podman build -t capacitor-build-manager .

# Run with Podman
podman run -d \
  --name capacitor-build-manager \
  -p 3333:3333 \
  -v $(pwd):/app/project:rw \
  -e PORT=3333 \
  capacitor-build-manager
```

---

## Solution 6: Use Colima (macOS Alternative)

Colima provides Docker Desktop alternative for macOS:

```bash
# Install Colima
brew install colima docker docker-compose

# Start Colima
colima start

# Use Docker commands normally
docker-compose up -d
```

---

## Quick Test: Verify Docker Works

```bash
# Test Docker is working
docker run --rm hello-world

# Should see:
# Hello from Docker!
```

If this works, Docker is functional. The credential issue is specific to Docker Desktop configuration.

---

## Recommended Approach

**For Most Users:**

1. Try Solution 2 (Fix Docker Desktop) first
2. If that fails, use Solution 4 (Direct Node.js)
3. Docker is optional - the project works perfectly without it!

**For Production:**

- Use Solution 3 (Dockerfile.local) for self-contained builds
- Or use Solution 4 (Direct Node.js) for simplicity

---

## Summary

The Capacitor Build Manager works perfectly without Docker. Docker is an **optional** enhancement for containerization. If Docker Desktop continues to cause issues, simply:

```bash
# Use the project directly
./start-gui.sh

# Or
./capacitor-build.sh
```

All features work identically! 🚀
