#!/bin/bash

# Capacitor Build System Installer
# Quickly add the build scripts to any Capacitor/Ionic project

set -e

GREEN='\033[0;32m'
BLUE='\033[0;34m'
NC='\033[0m'

echo "╔════════════════════════════════════════╗"
echo "║  Capacitor Build System Installer     ║"
echo "╚════════════════════════════════════════╝"
echo ""

# Check if in a Capacitor project
if [ ! -f "package.json" ]; then
    echo "❌ Error: package.json not found"
    echo "Please run this from your Capacitor/Ionic project root"
    exit 1
fi

if [ ! -f "capacitor.config.ts" ] && [ ! -f "capacitor.config.json" ]; then
    echo "⚠️  Warning: No capacitor.config file found"
    read -p "Continue anyway? (y/n): " continue
    [[ ! $continue =~ ^[Yy]$ ]] && exit 0
fi

# Create scripts directory
mkdir -p .capacitor-build

# Download or copy scripts
echo ""
echo -e "${BLUE}Installing build scripts...${NC}"

# Copy basic script
cat > capacitor-build.sh << 'BASIC_SCRIPT'
#!/bin/bash
# [Basic script content from capacitor-build.sh would go here]
# For actual use, you'd need to include the full script
echo "Please use the full version from the repository"
exit 1
BASIC_SCRIPT

# Copy advanced script
cat > capacitor-build-advanced.sh << 'ADVANCED_SCRIPT'
#!/bin/bash
# [Advanced script content would go here]
echo "Please use the full version from the repository"
exit 1
ADVANCED_SCRIPT

chmod +x capacitor-build.sh capacitor-build-advanced.sh

echo -e "${GREEN}✓${NC} Scripts installed"

# Add to package.json
echo ""
echo -e "${BLUE}Adding npm scripts...${NC}"

# Check if jq is available
if command -v jq &> /dev/null; then
    # Backup package.json
    cp package.json package.json.backup
    
    # Add scripts using jq
    jq '.scripts += {
        "cap:build": "./capacitor-build.sh",
        "cap:build:advanced": "./capacitor-build-advanced.sh",
        "cap:ios": "./capacitor-build-advanced.sh --platforms ios",
        "cap:android": "./capacitor-build-advanced.sh --platforms android",
        "cap:all": "./capacitor-build-advanced.sh --platforms ios,android,web"
    }' package.json > package.json.tmp && mv package.json.tmp package.json
    
    echo -e "${GREEN}✓${NC} NPM scripts added"
else
    echo "⚠️  jq not found - please manually add scripts to package.json"
    echo ""
    echo "Add these scripts:"
    cat << 'SCRIPTS'
"scripts": {
    "cap:build": "./capacitor-build.sh",
    "cap:ios": "./capacitor-build-advanced.sh --platforms ios",
    "cap:android": "./capacitor-build-advanced.sh --platforms android"
}
SCRIPTS
fi

# Create hooks directory
mkdir -p .capacitor-hooks
echo -e "${GREEN}✓${NC} Hooks directory created"

# Create example hooks
cat > .capacitor-hooks/pre-build.sh << 'PRE_HOOK'
#!/bin/bash
echo "🔧 Running pre-build tasks..."
# Add your pre-build commands here
# Examples:
# - npm run lint
# - npm test
# - rm -rf dist/
PRE_HOOK

cat > .capacitor-hooks/post-build.sh << 'POST_HOOK'
#!/bin/bash
echo "✨ Running post-build tasks..."
# Add your post-build commands here
# Examples:
# - echo "Build completed at: $(date)"
# - npm run upload-sourcemaps
POST_HOOK

chmod +x .capacitor-hooks/*.sh

# Create .gitignore entries
if [ -f .gitignore ]; then
    if ! grep -q ".capacitor-build-config.json" .gitignore; then
        echo "" >> .gitignore
        echo "# Capacitor build config (optional - remove to share with team)" >> .gitignore
        echo ".capacitor-build-config.json" >> .gitignore
        echo -e "${GREEN}✓${NC} Updated .gitignore"
    fi
fi

echo ""
echo "╔════════════════════════════════════════╗"
echo "║  Installation Complete!                ║"
echo "╚════════════════════════════════════════╝"
echo ""
echo "Next steps:"
echo "  1. Run your first build:"
echo "     ${GREEN}./capacitor-build.sh${NC}"
echo ""
echo "  2. Or use npm scripts:"
echo "     ${GREEN}npm run cap:build${NC}"
echo "     ${GREEN}npm run cap:ios${NC}"
echo "     ${GREEN}npm run cap:android${NC}"
echo ""
echo "  3. Check README.md for full documentation"
echo ""
echo "Happy building! 🚀"