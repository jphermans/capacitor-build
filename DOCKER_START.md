# 🚀 Quick Start with Docker Compose

## Step-by-Step Instructions

### 1. Copy Files to Your Project

```bash
# Navigate to your Capacitor project root
cd /path/to/your/capacitor-project

# Copy necessary files from capacitor-build-manager
cp /path/to/capacitor-build-manager/capacitor-build-gui.html ./
cp /path/to/capacitor-build-manager/capacitor-build-server.js ./
cp /path/to/capacitor-build-manager/capacitor-build-advanced.sh ./
cp /path/to/capacitor-build-manager/Dockerfile ./
cp /path/to/capacitor-build-manager/docker-compose.yml ./
```

### 2. Verify Files Are Present

```bash
# Check that all files are copied
ls -la | grep -E "(Dockerfile|docker-compose|capacitor-build)"

# You should see:
# - Dockerfile
# - docker-compose.yml
# - capacitor-build-gui.html
# - capacitor-build-server.js
# - capacitor-build-advanced.sh
```

### 3. Start Docker Compose

```bash
# Start the services
docker-compose up -d

# Expected output:
# Creating network "capacitor-network"...
# Building capacitor-build-manager...
# Creating capacitor-build-manager...
# Creating capacitor-build-manager ... done
```

### 4. Verify It's Running

```bash
# Check container status
docker-compose ps

# Should show:
# NAME                      STATUS    PORTS
# capacitor-build-manager   Up        0.0.0.0:3333->3333/tcp
```

### 5. View Logs (Optional)

```bash
# Follow logs to see startup
docker-compose logs -f

# Press Ctrl+C to stop following logs
```

### 6. Access the GUI

Open your browser and navigate to:

```
http://localhost:3333
```

You should see the beautiful Capacitor Build Manager interface!

---

## 🛠️ Troubleshooting

### Issue: "docker-compose: command not found"

**Solution:**

```bash
# Install Docker Compose
# macOS
brew install docker-compose

# Linux
sudo apt-get install docker-compose

# Or use Docker Compose V2 (included with Docker Desktop)
docker compose version
```

### Issue: "Cannot connect to Docker daemon"

**Solution:**

```bash
# Start Docker Desktop (macOS)
open -a Docker

# Or start Docker daemon (Linux)
sudo systemctl start docker

# Verify Docker is running
docker info
```

### Issue: "Port 3333 is already allocated"

**Solution:**

```bash
# Find what's using the port
lsof -i :3333

# Kill the process or change port in docker-compose.yml
# Change: "3333:3333" to "8080:3333"
```

### Issue: "Volume mount error"

**Solution:**

```bash
# Make sure you're in the right directory
pwd

# Should show your Capacitor project root
ls package.json capacitor.config.*

# If not, navigate to correct directory
cd /path/to/your/capacitor-project
```

### Issue: "Build fails with credential error"

**Solution:**

```bash
# Build without cache
docker-compose build --no-cache

# Or reset Docker credentials
rm -rf ~/.docker/config.json
docker logout
docker-compose up -d
```

---

## 📋 Common Commands

```bash
# Start services
docker-compose up -d

# Stop services
docker-compose down

# Restart services
docker-compose restart

# View logs
docker-compose logs -f

# Rebuild after changes
docker-compose up -d --build

# Remove everything
docker-compose down -v
```

---

## ✅ Success Indicators

You know it's working when:

1. ✅ `docker-compose ps` shows "Up" status
2. ✅ `docker-compose logs` shows "Server running at: http://localhost:3333"
3. ✅ Browser opens http://localhost:3333 successfully
4. ✅ GUI displays "Connected to server" status

---

## 🎯 Next Steps

Once Docker Compose is running:

1. **Open the GUI** at http://localhost:3333
2. **Select platforms** (iOS, Android, Web)
3. **Configure build command** (e.g., `npm run build`)
4. **Click "Build All Platforms"**
5. **Watch real-time output** in the console

---

**Happy building with Docker!** 🐳
