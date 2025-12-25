# 🚀 Quick Reference Cheat Sheet

## ⚡ Super Quick Start

```bash
# Launch the GUI (easiest!)
./start-gui.sh

# Or use CLI
./capacitor-build.sh

# Or advanced CLI with flags
./capacitor-build-advanced.sh --platforms ios,android
```

## 📋 Common Commands

### GUI Mode
```bash
# Start server + open browser
./start-gui.sh

# Start server only (manual browser)
node capacitor-build-server.js

# Custom port
PORT=8080 ./start-gui.sh
```

### CLI Mode
```bash
# Interactive build (remembers your choices)
./capacitor-build.sh

# iOS only
./capacitor-build-advanced.sh --platforms ios

# Android only  
./capacitor-build-advanced.sh --platforms android

# All platforms
./capacitor-build-advanced.sh --platforms ios,android,web

# Silent mode (no prompts)
./capacitor-build-advanced.sh --silent --platforms ios

# Dry run (show what would happen)
./capacitor-build-advanced.sh --dry-run --platforms ios

# Custom build command
./capacitor-build-advanced.sh -p ios -b "npm run build:prod"

# No auto-open IDEs
./capacitor-build-advanced.sh -p ios --no-open
```

## 🎯 Environment Variables

```bash
# Platform selection
PLATFORMS=ios,android ./capacitor-build-advanced.sh --silent

# Build command
BUILD_COMMAND="npm run build:prod" ./capacitor-build-advanced.sh --silent

# Auto-open
AUTO_OPEN=false ./capacitor-build-advanced.sh --silent

# Silent mode
SILENT=true ./capacitor-build-advanced.sh

# Dry run
DRY_RUN=true ./capacitor-build-advanced.sh
```

## 📝 NPM Scripts (Add to package.json)

```json
{
  "scripts": {
    "build:gui": "./start-gui.sh",
    "build:ios": "./capacitor-build-advanced.sh -p ios",
    "build:android": "./capacitor-build-advanced.sh -p android", 
    "build:all": "./capacitor-build-advanced.sh -p ios,android,web",
    "build:prod": "./capacitor-build-advanced.sh -p ios,android -b 'npm run build -- --mode production'"
  }
}
```

Then use:
```bash
npm run build:gui
npm run build:ios
npm run build:android
npm run build:all
npm run build:prod
```

## 🔌 API Endpoints

### Server running on http://localhost:3333

```bash
# Get config
curl http://localhost:3333/api/config

# Save config
curl -X POST http://localhost:3333/api/config \
  -H "Content-Type: application/json" \
  -d '{"platforms":["ios"],"buildCommand":"npm run build","autoOpen":true}'

# Build
curl -X POST http://localhost:3333/api/build \
  -H "Content-Type: application/json" \
  -d '{"platforms":["ios"],"buildCommand":"npm run build","autoOpen":false}'

# Sync
curl -X POST http://localhost:3333/api/sync \
  -H "Content-Type: application/json" \
  -d '{"platforms":["ios","android"]}'

# Health check
curl http://localhost:3333/api/health
```

## 📁 Configuration File

Location: `.capacitor-build-config.json`

```json
{
  "platforms": ["ios", "android"],
  "buildCommand": "npm run build",
  "autoOpen": true,
  "lastUpdated": "2025-12-25T10:30:00Z"
}
```

### Quick Config Changes

```bash
# Edit manually
vim .capacitor-build-config.json

# Or use jq
jq '.platforms = ["ios"]' .capacitor-build-config.json > tmp && mv tmp .capacitor-build-config.json

# Reset config
rm .capacitor-build-config.json
./capacitor-build.sh  # Will create new one
```

## 🛠️ Troubleshooting

### Server Issues
```bash
# Port in use?
lsof -i :3333
kill -9 <PID>

# Or use different port
PORT=8080 ./start-gui.sh

# Server not responding?
curl http://localhost:3333/api/health
```

### Build Issues
```bash
# Make scripts executable
chmod +x capacitor-build.sh capacitor-build-advanced.sh capacitor-build-server.js start-gui.sh

# Check build command works
npm run build

# Verify Capacitor is installed
npx cap --version

# Check platforms exist
ls -la ios/ android/
```

### GUI Issues
```bash
# Can't connect to server?
# 1. Check server is running
ps aux | grep capacitor-build-server

# 2. Try demo mode
open capacitor-build-gui.html

# 3. Check browser console
# Press F12 → Look for errors
```

## 🎨 Customization Quick Edits

### Change Colors (GUI)
Edit `capacitor-build-gui.html` CSS:
```css
:root {
    --accent-primary: #00d4ff;    /* Your primary color */
    --accent-secondary: #7c3aed;  /* Your secondary color */
}
```

### Change Port
```bash
# In start-gui.sh or direct:
PORT=8080 node capacitor-build-server.js
```

### Change Build Command Default
Edit script or config:
```json
{
  "buildCommand": "npm run ionic:build"
}
```

## 🔥 Pro Tips

### 1. Keyboard Shortcuts
```
Ctrl+Shift+J - Open browser console
Ctrl+R       - Reload GUI
Ctrl+C       - Stop server
```

### 2. Fast Platform Switch
```bash
# Create aliases in ~/.bashrc or ~/.zshrc
alias build-ios="./capacitor-build-advanced.sh -p ios --silent"
alias build-android="./capacitor-build-advanced.sh -p android --silent"
alias build-all="./start-gui.sh"
```

### 3. CI/CD One-Liner
```bash
PLATFORMS=ios,android AUTO_OPEN=false SILENT=true ./capacitor-build-advanced.sh
```

### 4. Team Configuration
```bash
# Commit config for team
git add .capacitor-build-config.json
git commit -m "Standard build config"

# Or gitignore for personal
echo ".capacitor-build-config.json" >> .gitignore
```

### 5. Build Hooks
Create `.capacitor-hooks/pre-build.sh`:
```bash
#!/bin/bash
echo "Running tests..."
npm test
echo "Linting..."
npm run lint
```

Make executable: `chmod +x .capacitor-hooks/pre-build.sh`

## 📱 Mobile Access

```bash
# 1. Find your IP
ipconfig getifaddr en0  # macOS
hostname -I             # Linux

# 2. Start server
./start-gui.sh

# 3. On phone browser:
http://YOUR_IP:3333
```

## 🎯 Decision Tree

**What should I use?**

```
Need visual interface? 
├─ Yes → ./start-gui.sh
└─ No
   ├─ One platform? → ./capacitor-build-advanced.sh -p <platform>
   ├─ CI/CD? → Use env vars + --silent flag
   └─ Regular use? → ./capacitor-build.sh (remembers settings)
```

## 📊 Feature Matrix

| Feature | CLI Basic | CLI Advanced | GUI |
|---------|-----------|--------------|-----|
| Platform selection | ✅ Menu | ✅ Flags | ✅ Checkboxes |
| Config save | ✅ | ✅ | ✅ |
| Silent mode | ❌ | ✅ | ✅ |
| Real-time output | ✅ | ✅ | ✅ Styled |
| Mobile access | ❌ | ❌ | ✅ |
| Visual feedback | ❌ | ❌ | ✅ |
| Remote control | ❌ | ❌ | ✅ API |

## ⚡ Speed Comparison

```
Full manual process:     ~5-10 minutes ⏱️
CLI script:              ~30 seconds ⚡
GUI (saved config):      ~10 seconds ⚡⚡⚡
```

## 🎓 Learning Order

1. **Day 1**: Try `./start-gui.sh` and click around
2. **Day 2**: Save a config, rebuild with it
3. **Day 3**: Try `./capacitor-build.sh` CLI
4. **Week 1**: Add npm scripts to package.json
5. **Week 2**: Set up CI/CD integration
6. **Month 1**: Customize colors, add hooks

## 💾 File Size Reference

```
capacitor-build.sh            ~8 KB   (Basic script)
capacitor-build-advanced.sh   ~10 KB  (Advanced script)
capacitor-build-gui.html      ~30 KB  (Full GUI)
capacitor-build-server.js     ~10 KB  (Backend)
.capacitor-build-config.json  ~200 B  (Your config)
```

## 🎁 Quick Wins

```bash
# 1. One-line install
curl -O https://your-repo/start-gui.sh && chmod +x start-gui.sh && ./start-gui.sh

# 2. Instant iOS build
./capacitor-build-advanced.sh -p ios --silent

# 3. Demo to team
./start-gui.sh  # Show the beautiful interface!

# 4. Save 5 minutes per build
# Before: Manual 10 steps
# After: One click/command
```

---

**Remember:**
- `./start-gui.sh` = Easiest (GUI)
- `./capacitor-build.sh` = Interactive (CLI)
- `./capacitor-build-advanced.sh -p <platform>` = Fast (CLI)

**Happy building!** 🚀