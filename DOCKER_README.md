# 🐳 Docker Guide for Capacitor Build Manager

This guide explains how to use Capacitor Build Manager with Docker for a consistent, isolated build environment.

## 📋 Table of Contents

- [Why Docker?](#why-docker)
- [Prerequisites](#prerequisites)
- [Quick Start](#quick-start)
- [Docker Compose](#docker-compose)
- [Advanced Usage](#advanced-usage)
- [Troubleshooting](#troubleshooting)

---

## 🤔 Why Docker?

Using Docker provides several benefits:

- **Consistent Environment**: Same build environment across all machines
- **Isolation**: No conflicts with system dependencies
- **Reproducibility**: Builds are identical every time
- **Portability**: Run on any system with Docker installed
- **Easy Setup**: No need to install Node.js, jq, or other dependencies

---

## 📦 Prerequisites

- Docker 20.10 or higher
- Docker Compose 2.0 or higher (optional, for docker-compose)

### Install Docker

**macOS:**

```bash
brew install --cask docker
```

**Linux (Ubuntu/Debian):**

```bash
curl -fsSL https://get.docker.com -o get-docker.sh
sudo sh get-docker.sh
sudo usermod -aG docker $USER
```

**Windows:**
Download and install Docker Desktop from [docker.com](https://www.docker.com/products/docker-desktop)

### Verify Installation

```bash
docker --version
docker-compose --version
```

---

## 🚀 Quick Start

### Option 1: Using Docker CLI

1. **Build the Docker image**

   ```bash
   docker build -t capacitor-build-manager:latest .
   ```

2. **Run the container**

   ```bash
   docker run -d \
     --name capacitor-build-manager \
     -p 3333:3333 \
     -v $(pwd)/your-project:/app/project \
     capacitor-build-manager:latest
   ```

3. **Access the GUI**
   Open your browser at `http://localhost:3333`

### Option 2: Using Docker Compose (Recommended)

1. **Edit docker-compose.yml**

   ```yaml
   volumes:
     # Change this to your Capacitor project path
     - ./your-project:/app/project:rw
   ```

2. **Start the container**

   ```bash
   docker-compose up -d
   ```

3. **View logs**

   ```bash
   docker-compose logs -f
   ```

4. **Access the GUI**
   Open your browser at `http://localhost:3333`

---

## 📋 Docker Compose

### Configuration

The [`docker-compose.yml`](docker-compose.yml:1) file provides a complete setup:

```yaml
version: '3.8'

services:
  capacitor-build-manager:
    build:
      context: .
      dockerfile: Dockerfile
    container_name: capacitor-build-manager
    ports:
      - '3333:3333'
    volumes:
      # Mount your Capacitor project directory
      - ./your-project:/app/project:rw
      # Persist configuration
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

### Common Commands

```bash
# Start services
docker-compose up -d

# Stop services
docker-compose down

# Restart services
docker-compose restart

# View logs
docker-compose logs -f

# View status
docker-compose ps

# Rebuild after changes
docker-compose up -d --build

# Remove all containers and volumes
docker-compose down -v
```

---

## 🔧 Advanced Usage

### Custom Port

```bash
docker run -d \
  --name capacitor-build-manager \
  -p 8080:3333 \
  -v $(pwd)/your-project:/app/project \
  capacitor-build-manager:latest
```

Access at `http://localhost:8080`

### Environment Variables

```bash
docker run -d \
  --name capacitor-build-manager \
  -p 3333:3333 \
  -v $(pwd)/your-project:/app/project \
  -e PORT=3333 \
  -e NODE_ENV=production \
  capacitor-build-manager:latest
```

### Multiple Projects

Create multiple services in docker-compose.yml:

```yaml
services:
  project1:
    build: .
    container_name: cap-build-project1
    ports:
      - '3333:3333'
    volumes:
      - ./project1:/app/project

  project2:
    build: .
    container_name: cap-build-project2
    ports:
      - '3334:3333'
    volumes:
      - ./project2:/app/project
```

### Resource Limits

```yaml
services:
  capacitor-build-manager:
    # ... other config ...
    deploy:
      resources:
        limits:
          cpus: '2'
          memory: 2G
        reservations:
          cpus: '1'
          memory: 1G
```

### Custom Network

```yaml
networks:
  capacitor-network:
    driver: bridge
    ipam:
      config:
        - subnet: 172.20.0.0/16
```

### Development Mode

```bash
# Run with development settings
docker run -d \
  --name capacitor-build-manager \
  -p 3333:3333 \
  -v $(pwd)/your-project:/app/project \
  -v $(pwd)/capacitor-build-server.js:/app/capacitor-build-server.js \
  -e NODE_ENV=development \
  capacitor-build-manager:latest
```

---

## 🐛 Troubleshooting

### Docker Credential Error

**Problem:** Error getting credentials - `docker-credential-desktop: executable file not found in $PATH`

**Solution 1: Reset Docker credentials**

```bash
# On macOS
rm -rf ~/.docker/config.json
docker logout
docker login

# Or disable credential helper
export DOCKER_CONFIG=/tmp/.docker
```

**Solution 2: Build without cache**

```bash
# Build with --no-cache flag
docker build --no-cache -t capacitor-build-manager:latest .
```

**Solution 3: Fix Docker Desktop installation**

```bash
# On macOS, ensure Docker Desktop is running
open -a Docker

# Check Docker daemon is running
docker info

# Restart Docker Desktop if needed
# Click Docker Desktop icon → Restart
```

**Solution 4: Use Makefile (Recommended)**

```bash
# Use the Makefile which handles Docker properly
make docker-build
make docker-run
```

### Container Won't Start

**Problem:** Container exits immediately

**Solution:**

```bash
# Check logs
docker logs capacitor-build-manager

# Run in foreground to see errors
docker run --rm -p 3333:3333 capacitor-build-manager:latest
```

### Port Already in Use

**Problem:** Error: Port 3333 is already allocated

**Solution:**

```bash
# Find process using port
lsof -i :3333

# Kill the process or use different port
docker run -d -p 8080:3333 capacitor-build-manager:latest
```

### Permission Issues

**Problem:** Cannot write to mounted volume

**Solution:**

```bash
# Fix permissions on host
sudo chown -R $USER:$USER ./your-project

# Or run container with specific user
docker run -d \
  --user $(id -u):$(id -g) \
  -p 3333:3333 \
  -v $(pwd)/your-project:/app/project \
  capacitor-build-manager:latest
```

### Build Fails

**Problem:** Docker build fails

**Solution:**

```bash
# Clean build cache
docker builder prune -a

# Rebuild without cache
docker build --no-cache -t capacitor-build-manager:latest .
```

### Container Can't Access Project

**Problem:** Container can't see mounted project files

**Solution:**

```bash
# Check volume mount
docker inspect capacitor-build-manager | grep -A 10 Mounts

# Verify path is correct
ls -la ./your-project

# Try absolute path
docker run -d \
  -p 3333:3333 \
  -v /absolute/path/to/project:/app/project \
  capacitor-build-manager:latest
```

### Health Check Failing

**Problem:** Container marked as unhealthy

**Solution:**

```bash
# Check health status
docker inspect --format='{{.State.Health.Status}}' capacitor-build-manager

# Test health endpoint manually
curl http://localhost:3333/api/health

# Check if server is running
docker exec capacitor-build-manager ps aux
```

---

## 📊 Performance Tips

### Use BuildKit

```bash
export DOCKER_BUILDKIT=1
docker build -t capacitor-build-manager:latest .
```

### Multi-stage Builds

The Dockerfile already uses multi-stage builds for smaller images.

### Layer Caching

Docker caches layers automatically. Rebuild only when necessary:

```bash
# Rebuild only if Dockerfile changed
docker-compose up -d --build
```

### Volume Mounts

Use named volumes for persistent data:

```yaml
volumes:
  project-data:
    driver: local
```

---

## 🔒 Security Best Practices

### Run as Non-Root User

```dockerfile
# Add to Dockerfile
RUN addgroup -g 1001 -S nodejs
RUN adduser -S nodejs -u 1001
USER nodejs
```

### Read-Only Root Filesystem

```yaml
services:
  capacitor-build-manager:
    read_only: true
    tmpfs:
      - /tmp
```

### Scan for Vulnerabilities

```bash
docker scan capacitor-build-manager:latest
```

### Use Specific Tags

```bash
# Don't use :latest in production
docker build -t capacitor-build-manager:2.0.0 .
```

---

## 📈 Monitoring

### View Resource Usage

```bash
docker stats capacitor-build-manager
```

### View Logs

```bash
# All logs
docker logs capacitor-build-manager

# Follow logs
docker logs -f capacitor-build-manager

# Last 100 lines
docker logs --tail 100 capacitor-build-manager
```

### Health Status

```bash
docker inspect --format='{{.State.Health.Status}}' capacitor-build-manager
```

---

## 🧹 Cleanup

### Remove Containers

```bash
# Stop and remove container
docker stop capacitor-build-manager
docker rm capacitor-build-manager

# Remove all stopped containers
docker container prune
```

### Remove Images

```bash
# Remove specific image
docker rmi capacitor-build-manager:latest

# Remove all unused images
docker image prune -a
```

### Remove Volumes

```bash
# Remove specific volume
docker volume rm capacitor-build-data

# Remove all unused volumes
docker volume prune
```

### Complete Cleanup

```bash
# Stop all containers
docker-compose down

# Remove all containers, images, and volumes
docker-compose down -v --rmi all
```

---

## 📚 Additional Resources

- [Docker Documentation](https://docs.docker.com/)
- [Docker Compose Documentation](https://docs.docker.com/compose/)
- [Dockerfile Reference](https://docs.docker.com/engine/reference/builder/)
- [Docker Best Practices](https://docs.docker.com/develop/dev-best-practices/)

---

## 🤝 Contributing

If you find issues or have suggestions for Docker improvements, please:

1. Check existing [GitHub Issues](https://github.com/yourusername/capacitor-build-manager/issues)
2. Create a new issue with details
3. Submit a pull request with your improvements

---

**Happy containerizing!** 🐳
