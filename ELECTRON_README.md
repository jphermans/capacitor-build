# 🚀 Capacitor Build Manager - Desktop App

A beautiful, cross-platform desktop application for managing Capacitor builds across iOS, Android, and Web platforms.

![Platform](https://img.shields.io/badge/Platform-macOS%20%7C%20Windows%20%7C%20Linux-blue)
![Electron](https://img.shields.io/badge/Electron-28.0.0-47848F)
![License](https://img.shields.io/badge/License-MIT-green)

## 📥 Download

### Pre-built Executables

Download the latest release for your platform:

**macOS:**
- [Universal Binary (Apple Silicon + Intel)](https://github.com/yourusername/capacitor-build-manager/releases) - `.dmg`
- [Apple Silicon only](https://github.com/yourusername/capacitor-build-manager/releases) - `.dmg` 
- [Intel only](https://github.com/yourusername/capacitor-build-manager/releases) - `.dmg`

**Windows:**
- [Installer](https://github.com/yourusername/capacitor-build-manager/releases) - `.exe`
- [Portable](https://github.com/yourusername/capacitor-build-manager/releases) - `.exe` (no installation required)

**Linux:**
- [AppImage](https://github.com/yourusername/capacitor-build-manager/releases) - Universal (x64, ARM64)
- [Debian Package](https://github.com/yourusername/capacitor-build-manager/releases) - `.deb`
- [RPM Package](https://github.com/yourusername/capacitor-build-manager/releases) - `.rpm`

## ✨ Features

- 🎨 **Beautiful Native UI** - Modern, polished interface with native feel
- 📱 **Cross-Platform** - Works on macOS, Windows, and Linux
- ✅ **Visual Platform Selection** - Easy checkboxes for iOS, Android, Web
- 💻 **Real-time Build Console** - Live output with syntax highlighting
- 💾 **Persistent Configuration** - Remembers your settings
- 🚀 **One-Click Builds** - Build all platforms with a single click
- 📊 **Status Indicators** - Visual feedback for build progress
- 🔒 **Secure** - Runs builds locally with no data collection

## 🎯 Quick Start

### Installing from Pre-built Binary

#### macOS
1. Download the `.dmg` file
2. Open it and drag the app to Applications
3. Launch "Capacitor Build Manager"
4. First time: Right-click → Open (to bypass Gatekeeper)

#### Windows
1. Download the installer `.exe`
2. Run the installer
3. Follow installation wizard
4. Launch from Start Menu or Desktop

**Portable Version:**
1. Download the portable `.exe`
2. Run directly - no installation needed!

#### Linux (AppImage)
```bash
# Download AppImage
wget https://github.com/.../CapacitorBuildManager-2.0.0.AppImage

# Make executable
chmod +x CapacitorBuildManager-2.0.0.AppImage

# Run it
./CapacitorBuildManager-2.0.0.AppImage
```

#### Linux (DEB)
```bash
sudo dpkg -i capacitor-build-manager_2.0.0_amd64.deb
capacitor-build-manager
```

#### Linux (RPM)
```bash
sudo rpm -i capacitor-build-manager-2.0.0.x86_64.rpm
capacitor-build-manager
```

## 🛠️ Building from Source

### Prerequisites
- Node.js 18+ 
- npm or yarn
- Git

### Clone and Install
```bash
git clone https://github.com/yourusername/capacitor-build-manager.git
cd capacitor-build-manager
npm install
```

### Development
```bash
# Run in development mode
npm run dev

# or
npm start
```

### Building Executables

#### Build for Your Platform
```bash
npm run build
```

#### Build for Specific Platforms
```bash
# macOS Universal (Apple Silicon + Intel)
npm run build:mac:universal

# macOS Apple Silicon only
npm run build:mac:arm64

# macOS Intel only
npm run build:mac:x64

# Windows
npm run build:win

# Linux AppImage
npm run build:linux:appimage

# Linux DEB
npm run build:linux:deb

# Linux RPM
npm run build:linux:rpm
```

#### Build All Platforms
```bash
npm run build:all
```

**Note:** You can only build for macOS on macOS, but you can build Windows and Linux versions on any platform.

### Output Location
Built executables will be in `dist-electron/`:
```
dist-electron/
├── Capacitor Build Manager-2.0.0.dmg          # macOS
├── Capacitor Build Manager-2.0.0-arm64.dmg    # macOS ARM
├── Capacitor Build Manager Setup 2.0.0.exe    # Windows Installer
├── CapacitorBuildManager-2.0.0-portable.exe   # Windows Portable
├── CapacitorBuildManager-2.0.0.AppImage       # Linux
├── capacitor-build-manager_2.0.0_amd64.deb    # Debian
└── capacitor-build-manager-2.0.0.x86_64.rpm   # RPM
```

## 🤖 Automated Builds with GitHub Actions

This project includes GitHub Actions workflows to automatically build executables for all platforms.

### Setup

1. Fork this repository
2. Go to Settings → Secrets and variables → Actions
3. Workflows will run automatically on:
   - Push to `main` or `develop` branches
   - Pull requests to `main`
   - Manual trigger via "Actions" tab
   - Git tags (creates releases)

### Creating a Release

```bash
# Tag a new version
git tag v2.0.0
git push origin v2.0.0
```

This will:
1. Build executables for macOS, Windows, and Linux
2. Create a GitHub Release
3. Upload all executables to the release
4. Generate release notes automatically

### Download Build Artifacts

Even without creating a release, you can download build artifacts:

1. Go to "Actions" tab
2. Click on the latest workflow run
3. Scroll down to "Artifacts"
4. Download the builds you need

## 📋 Project Structure

```
capacitor-build-manager/
├── electron-main.js              # Electron main process
├── preload.js                    # Electron preload (IPC bridge)
├── capacitor-build-gui.html      # Web UI
├── capacitor-build-server.js     # Backend server
├── capacitor-build-advanced.sh   # Build script
├── package.json                  # Dependencies & build config
├── .gitignore                    # Git ignore rules
├── assets/                       # Icons and resources
│   ├── icon.icns                # macOS icon
│   ├── icon.ico                 # Windows icon
│   ├── icon.png                 # Linux icon
│   └── entitlements.mac.plist   # macOS entitlements
└── .github/
    └── workflows/
        └── build.yml            # GitHub Actions workflow
```

## 🎨 Customization

### Change App Icon

Replace the icon files in `assets/`:
- `icon.icns` - macOS (1024x1024 PNG → ICNS)
- `icon.ico` - Windows (256x256 PNG → ICO)
- `icon.png` - Linux (512x512 PNG)

**Generate Icons:**
```bash
# Install imagemagick
brew install imagemagick  # macOS
sudo apt-get install imagemagick  # Linux

# Convert PNG to ICNS (macOS)
mkdir icon.iconset
sips -z 16 16 icon.png --out icon.iconset/icon_16x16.png
sips -z 32 32 icon.png --out icon.iconset/icon_16x16@2x.png
# ... (more sizes)
iconutil -c icns icon.iconset

# Convert PNG to ICO (Windows)
convert icon.png -define icon:auto-resize=256,128,64,48,32,16 icon.ico
```

### Modify Build Configuration

Edit `package.json` → `build` section:
```json
{
  "build": {
    "appId": "com.yourcompany.buildmanager",
    "productName": "Your Build Manager",
    "copyright": "Copyright © 2025 Your Name"
  }
}
```

### Change App Metadata

Edit `package.json`:
```json
{
  "name": "your-build-manager",
  "version": "2.0.0",
  "description": "Your description",
  "author": "Your Name"
}
```

## 🔧 Troubleshooting

### macOS: "App is damaged and can't be opened"
```bash
# Remove quarantine attribute
xattr -cr /Applications/Capacitor\ Build\ Manager.app
```

### Windows: SmartScreen Warning
- Click "More info" → "Run anyway"
- This happens with unsigned apps
- To avoid: Sign your app with a code signing certificate

### Linux: AppImage won't run
```bash
# Make sure it's executable
chmod +x CapacitorBuildManager-2.0.0.AppImage

# Install FUSE if needed
sudo apt-get install fuse libfuse2  # Debian/Ubuntu
sudo yum install fuse fuse-libs     # Fedora/RHEL
```

### Build fails on macOS
```bash
# Install Xcode Command Line Tools
xcode-select --install

# Accept Xcode license
sudo xcodebuild -license accept
```

### Build fails on Windows
```bash
# Install Windows Build Tools
npm install --global windows-build-tools

# Or install Visual Studio Build Tools manually
```

### Build fails on Linux
```bash
# Install required dependencies
sudo apt-get install -y rpm icnsutils graphicsmagick
```

## 🔒 Code Signing

### macOS

For distribution outside the App Store:

1. Get an Apple Developer certificate
2. Set environment variables:
```bash
export CSC_LINK=/path/to/certificate.p12
export CSC_KEY_PASSWORD=your-password
export APPLE_ID=your@email.com
export APPLE_ID_PASSWORD=app-specific-password
```

3. Build:
```bash
npm run build:mac
```

### Windows

1. Get a code signing certificate
2. Set environment variables:
```bash
export CSC_LINK=/path/to/certificate.pfx
export CSC_KEY_PASSWORD=your-password
```

3. Build:
```bash
npm run build:win
```

## 📦 Distribution

### Via GitHub Releases (Recommended)
- Automatic via GitHub Actions
- Easy version management
- Built-in download tracking

### Via Your Website
```bash
# Upload built files to your server
scp dist-electron/*.dmg user@yourserver:/downloads/
```

### Via App Stores
- **macOS App Store**: Requires additional configuration
- **Microsoft Store**: Use electron-builder's appx target
- **Snap Store**: Use electron-builder's snap target

## 🤝 Contributing

Contributions are welcome!

1. Fork the repository
2. Create a feature branch (`git checkout -b feature/amazing`)
3. Commit your changes (`git commit -m 'Add amazing feature'`)
4. Push to the branch (`git push origin feature/amazing`)
5. Open a Pull Request

## 📄 License

MIT License - see [LICENSE](LICENSE) file for details

## 🙏 Acknowledgments

- Built with [Electron](https://electronjs.org/)
- Packaged with [electron-builder](https://www.electron.build/)
- UI inspired by modern developer tools

## 🎯 Roadmap

- [ ] Auto-update functionality
- [ ] Build history and logs
- [ ] Multiple project management
- [ ] Custom build hooks UI
- [ ] Plugin system
- [ ] Keyboard shortcuts
- [ ] Dark/Light theme toggle
- [ ] Build notifications

## 📞 Support

- 🐛 [Report a bug](https://github.com/yourusername/capacitor-build-manager/issues)
- 💡 [Request a feature](https://github.com/yourusername/capacitor-build-manager/issues)
- 📧 Email: your@email.com

---

Made with ❤️ and ⚡ by JP
