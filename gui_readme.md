# Capacitor Build Manager GUI

A beautiful, modern web interface for managing Capacitor builds with visual platform selection, real-time build output, and persistent configuration.

![GUI Preview](https://img.shields.io/badge/UI-Modern-blue) ![Server](https://img.shields.io/badge/Backend-Node.js-green) ![Platform](https://img.shields.io/badge/Platform-Cross--Platform-orange)

## ✨ Features

- **🎨 Modern, Beautiful UI** - Gradient backgrounds, smooth animations, and polished design
- **✅ Visual Platform Selection** - Easy checkbox interface for iOS, Android, and Web
- **⚡ Real-time Build Output** - Live console with color-coded messages
- **💾 Persistent Configuration** - Save your preferences for quick rebuilds
- **🔄 Two Modes** - Demo mode for testing, Server mode for real builds
- **📱 Responsive Design** - Works on desktop, tablet, and mobile
- **🎯 Status Indicators** - Visual feedback for build progress and completion

## 🚀 Quick Start

### Option 1: With Backend Server (Recommended for Real Builds)

1. **Copy files to your project root:**
   ```bash
   cp capacitor-build-gui.html capacitor-build-server.js capacitor-build-advanced.sh ./
   chmod +x capacitor-build-server.js capacitor-build-advanced.sh
   ```

2. **Start the server:**
   ```bash
   node capacitor-build-server.js
   # or
   ./capacitor-build-server.js
   ```

3. **Open your browser:**
   ```
   http://localhost:3333
   ```

4. **Select platforms and build!**

### Option 2: Standalone HTML (Demo Mode)

1. **Just open the HTML file:**
   ```bash
   open capacitor-build-gui.html
   # or double-click the file in Finder/Explorer
   ```

2. **Works in demo mode** - simulates builds without executing commands

## 🎯 Usage Guide

### Main Interface

The GUI is divided into four sections:

#### 1. **Target Platforms**
- ✅ Check/uncheck platforms to build
- 🍎 **iOS** - Build for iPhone & iPad
- 🤖 **Android** - Build for Android devices
- 🌐 **Web** - Progressive Web App

#### 2. **Configuration**
- **Build Command** - The npm/yarn command to build your app
  - Default: `npm run build`
  - Examples: `npm run ionic:build`, `yarn build`, `pnpm build`
- **Auto-open IDEs** - Automatically open Xcode/Android Studio after build
- **Save Configuration** - Remember settings for next time

#### 3. **Build Actions**
- **🔨 Build All Platforms** - Full build pipeline (build → sync → add/update)
- **🔄 Sync Only** - Quick sync without rebuilding
- **🗑️ Clear Console** - Clear the output log
- **Load Config** - Reload saved configuration

#### 4. **Build Console**
- Real-time output from build process
- Color-coded messages:
  - 🔵 **Blue** - Info messages
  - 🟢 **Green** - Success messages
  - 🟡 **Yellow** - Warnings
  - 🔴 **Red** - Errors

### Build Process

When you click "Build All Platforms":

1. **Validates** - Checks that at least one platform is selected
2. **Saves Config** - Stores your preferences (if enabled)
3. **Builds** - Runs your build command
4. **Processes Each Platform:**
   - Adds platform (if new) or updates (if exists)
   - Syncs Capacitor files
   - Opens IDE (if auto-open enabled)
5. **Reports** - Shows success or error status

## 🔧 Server API

The backend server provides these endpoints:

### GET /
Serves the GUI interface

### GET /api/config
Get saved configuration
```bash
curl http://localhost:3333/api/config
```

### POST /api/config
Save configuration
```bash
curl -X POST http://localhost:3333/api/config \
  -H "Content-Type: application/json" \
  -d '{"platforms":["ios","android"],"buildCommand":"npm run build","autoOpen":true}'
```

### POST /api/build
Execute build (returns Server-Sent Events stream)
```bash
curl -X POST http://localhost:3333/api/build \
  -H "Content-Type: application/json" \
  -d '{"platforms":["ios"],"buildCommand":"npm run build","autoOpen":false}'
```

### POST /api/sync
Sync platforms only
```bash
curl -X POST http://localhost:3333/api/sync \
  -H "Content-Type: application/json" \
  -d '{"platforms":["ios","android"]}'
```

### GET /api/health
Health check
```bash
curl http://localhost:3333/api/health
```

## 🎨 Customization

### Change Server Port

Edit `capacitor-build-server.js`:
```javascript
const PORT = process.env.PORT || 3333;
```

Or set environment variable:
```bash
PORT=8080 node capacitor-build-server.js
```

### Customize Colors

Edit the CSS variables in `capacitor-build-gui.html`:
```css
:root {
    --accent-primary: #00d4ff;    /* Primary accent color */
    --accent-secondary: #7c3aed;  /* Secondary accent */
    --bg-primary: #0a0e27;        /* Main background */
    /* ... more variables */
}
```

### Add Custom Build Scripts

Modify the build command dropdown or add presets:
```javascript
const presets = {
    'development': 'npm run build:dev',
    'staging': 'npm run build:staging',
    'production': 'npm run build:prod'
};
```

## 📦 Integration with Existing Projects

### Add to package.json

```json
{
  "scripts": {
    "build:gui": "node capacitor-build-server.js",
    "build:gui:dev": "PORT=3000 node capacitor-build-server.js"
  }
}
```

Then run:
```bash
npm run build:gui
```

### Docker Support

Create `Dockerfile`:
```dockerfile
FROM node:20-alpine

WORKDIR /app
COPY . .

EXPOSE 3333
CMD ["node", "capacitor-build-server.js"]
```

Build and run:
```bash
docker build -t cap-build-manager .
docker run -p 3333:3333 -v $(pwd):/app cap-build-manager
```

## 🔒 Security Notes

### Local Development Only

This GUI is designed for **local development** use. For security:

- Server binds to all interfaces (0.0.0.0)
- No authentication required
- Direct shell command execution
- **DO NOT** expose to public internet without:
  - Adding authentication
  - Implementing rate limiting
  - Validating all inputs
  - Running behind reverse proxy

### Production Considerations

If you need to use this in production/team environment:

1. Add authentication middleware
2. Use environment variables for sensitive config
3. Implement request validation
4. Add rate limiting
5. Use HTTPS
6. Implement proper error handling
7. Add logging and monitoring

Example authentication:
```javascript
const basicAuth = require('express-basic-auth');
app.use(basicAuth({
    users: { 'admin': 'secretpassword' },
    challenge: true
}));
```

## 🐛 Troubleshooting

### Server Won't Start

**Error: Port already in use**
```bash
# Find process using port
lsof -i :3333

# Kill the process or change port
PORT=8080 node capacitor-build-server.js
```

**Error: Cannot find module**
```bash
# Make sure you're running from project root
cd /path/to/your/project
node capacitor-build-server.js
```

### GUI Shows "Demo Mode"

This means the server isn't running or can't be reached:

1. Start the server: `node capacitor-build-server.js`
2. Check server is running: `curl http://localhost:3333/api/health`
3. Verify port is correct in browser URL

### Build Script Not Found

```bash
# Make sure script is executable
chmod +x capacitor-build-advanced.sh

# Check script exists
ls -la capacitor-build-advanced.sh

# Verify you're in project root
pwd
```

### Builds Not Actually Running

In demo mode, builds are simulated. To run real builds:

1. Start the server
2. Refresh the browser
3. Check console shows "Connected to server"

## 📱 Mobile Access

Access the GUI from your phone/tablet on the same network:

1. Find your computer's IP:
   ```bash
   # macOS
   ipconfig getifaddr en0
   
   # Linux
   hostname -I
   ```

2. Access from mobile device:
   ```
   http://YOUR_IP:3333
   ```

## 🎯 Advanced Usage

### Programmatic Builds

Use the server API programmatically:

```javascript
const axios = require('axios');

async function buildApp() {
    const response = await axios.post('http://localhost:3333/api/build', {
        platforms: ['ios', 'android'],
        buildCommand: 'npm run build',
        autoOpen: false
    });
    
    // Handle streaming response
    response.data.on('data', (chunk) => {
        const data = JSON.parse(chunk.toString().replace('data: ', ''));
        console.log(data.message);
    });
}
```

### Custom Build Hooks

Add pre/post build hooks in the server:

```javascript
// In capacitor-build-server.js
function executeBuild(platforms, buildCommand, autoOpen, onProgress, onComplete) {
    // Pre-build hook
    onProgress({ type: 'info', message: 'Running pre-build checks...' });
    runPreBuildChecks();
    
    // ... existing build logic ...
    
    // Post-build hook
    onProgress({ type: 'info', message: 'Running post-build tasks...' });
    runPostBuildTasks();
}
```

### CI/CD Integration

Use the API in CI/CD pipelines:

```yaml
# .github/workflows/build.yml
- name: Build via GUI API
  run: |
    node capacitor-build-server.js &
    SERVER_PID=$!
    sleep 5
    curl -X POST http://localhost:3333/api/build \
      -H "Content-Type: application/json" \
      -d '{"platforms":["ios","android"],"buildCommand":"npm run build","autoOpen":false}'
    kill $SERVER_PID
```

## 💡 Tips & Tricks

1. **Keyboard Shortcuts**: Use browser developer tools (F12) to debug
2. **Save Frequently**: Enable "Save Configuration" to preserve settings
3. **Console Export**: Right-click console → Copy to export build logs
4. **Multiple Windows**: Open multiple tabs for parallel config testing
5. **Bookmarklet**: Bookmark `http://localhost:3333` for quick access

## 📄 License

MIT License - Feel free to modify and use in your projects!

## 🙏 Credits

Built with love for the Capacitor community by JP 🚀