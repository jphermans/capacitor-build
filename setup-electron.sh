#!/bin/bash

# Capacitor Build Manager - Electron Setup Script
# Initializes the desktop application for development

set -e

BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
RED='\033[0;31m'
NC='\033[0m'

echo ""
echo "╔════════════════════════════════════════╗"
echo "║  Capacitor Build Manager - Setup      ║"
echo "╚════════════════════════════════════════╝"
echo ""

# Check Node.js
echo -e "${BLUE}Checking Node.js...${NC}"
if ! command -v node &> /dev/null; then
    echo -e "${RED}✗ Node.js not found${NC}"
    echo "Please install Node.js 18 or higher"
    echo "Download from: https://nodejs.org/"
    exit 1
fi

NODE_VERSION=$(node --version | cut -d 'v' -f 2 | cut -d '.' -f 1)
if [ "$NODE_VERSION" -lt 18 ]; then
    echo -e "${YELLOW}⚠ Node.js version $NODE_VERSION detected${NC}"
    echo "Node.js 18 or higher recommended"
fi
echo -e "${GREEN}✓ Node.js $(node --version)${NC}"

# Check npm
echo -e "${BLUE}Checking npm...${NC}"
if ! command -v npm &> /dev/null; then
    echo -e "${RED}✗ npm not found${NC}"
    exit 1
fi
echo -e "${GREEN}✓ npm $(npm --version)${NC}"

# Install dependencies
echo ""
echo -e "${BLUE}Installing dependencies...${NC}"
npm install

echo ""
echo -e "${GREEN}✓ Dependencies installed${NC}"

# Create assets directory if needed
if [ ! -d "assets" ]; then
    echo ""
    echo -e "${BLUE}Creating assets directory...${NC}"
    mkdir -p assets
    echo -e "${GREEN}✓ Assets directory created${NC}"
fi

# Check for icon files
echo ""
echo -e "${BLUE}Checking for icon files...${NC}"
missing_icons=()

[ ! -f "assets/icon.png" ] && missing_icons+=("icon.png")
[ ! -f "assets/icon.icns" ] && missing_icons+=("icon.icns")
[ ! -f "assets/icon.ico" ] && missing_icons+=("icon.ico")

if [ ${#missing_icons[@]} -ne 0 ]; then
    echo -e "${YELLOW}⚠ Missing icon files:${NC}"
    printf '  - %s\n' "${missing_icons[@]}"
    echo ""
    echo "You can add custom icons later to assets/"
    echo "For now, Electron will use default icons"
else
    echo -e "${GREEN}✓ All icon files present${NC}"
fi

# Platform-specific checks
echo ""
echo -e "${BLUE}Platform-specific checks...${NC}"

if [[ "$OSTYPE" == "darwin"* ]]; then
    echo "macOS detected"
    
    # Check for Xcode Command Line Tools
    if ! xcode-select -p &> /dev/null; then
        echo -e "${YELLOW}⚠ Xcode Command Line Tools not found${NC}"
        echo "To build macOS apps, install with:"
        echo "  xcode-select --install"
    else
        echo -e "${GREEN}✓ Xcode Command Line Tools installed${NC}"
    fi
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    echo "Linux detected"
    
    # Check for required packages
    missing_packages=()
    command -v rpm &> /dev/null || missing_packages+=("rpm")
    command -v convert &> /dev/null || missing_packages+=("imagemagick")
    
    if [ ${#missing_packages[@]} -ne 0 ]; then
        echo -e "${YELLOW}⚠ Missing packages (optional):${NC}"
        printf '  - %s\n' "${missing_packages[@]}"
        echo ""
        echo "Install with:"
        echo "  sudo apt-get install rpm icnsutils graphicsmagick"
    else
        echo -e "${GREEN}✓ All build tools installed${NC}"
    fi
elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "win32" ]]; then
    echo "Windows detected"
    echo -e "${GREEN}✓ Ready to build${NC}"
fi

echo ""
echo "╔════════════════════════════════════════╗"
echo "║  Setup Complete!                       ║"
echo "╚════════════════════════════════════════╝"
echo ""
echo "Next steps:"
echo ""
echo "  ${GREEN}Development:${NC}"
echo "    npm run dev             # Run in development mode"
echo "    npm start              # Run normally"
echo ""
echo "  ${GREEN}Building:${NC}"
echo "    npm run build          # Build for your platform"
echo "    npm run build:mac      # Build for macOS"
echo "    npm run build:win      # Build for Windows"
echo "    npm run build:linux    # Build for Linux"
echo "    npm run build:all      # Build for all platforms"
echo ""
echo "  ${GREEN}Documentation:${NC}"
echo "    cat ELECTRON_README.md # Full guide"
echo ""
echo -e "${BLUE}Ready to build something amazing! 🚀${NC}"
echo ""
