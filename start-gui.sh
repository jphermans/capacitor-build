#!/bin/bash

# Capacitor Build Manager GUI Launcher
# Quick start script for the build GUI

set -e

BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

echo ""
echo "╔════════════════════════════════════════╗"
echo "║  Capacitor Build Manager GUI Launcher ║"
echo "╚════════════════════════════════════════╝"
echo ""

# Check if we're in the right directory
if [ ! -f "package.json" ]; then
    echo -e "${YELLOW}⚠️  Warning: No package.json found${NC}"
    echo "Are you in your Capacitor project root?"
    read -p "Continue anyway? (y/n): " continue
    if [[ ! $continue =~ ^[Yy]$ ]]; then
        exit 0
    fi
fi

# Check for required files
missing_files=()
[ ! -f "capacitor-build-gui.html" ] && missing_files+=("capacitor-build-gui.html")
[ ! -f "capacitor-build-server.js" ] && missing_files+=("capacitor-build-server.js")
[ ! -f "capacitor-build-advanced.sh" ] && missing_files+=("capacitor-build-advanced.sh")

if [ ${#missing_files[@]} -ne 0 ]; then
    echo -e "${YELLOW}⚠️  Missing files:${NC}"
    printf '  - %s\n' "${missing_files[@]}"
    echo ""
    echo "Please copy all required files to this directory first."
    exit 1
fi

# Make scripts executable
chmod +x capacitor-build-server.js capacitor-build-advanced.sh 2>/dev/null

# Check if Node.js is installed
if ! command -v node &> /dev/null; then
    echo -e "${YELLOW}⚠️  Node.js not found${NC}"
    echo "Please install Node.js to use the server mode."
    echo ""
    echo "Opening GUI in demo mode..."
    
    # Try to open browser with HTML file
    if [[ "$OSTYPE" == "darwin"* ]]; then
        open capacitor-build-gui.html
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        xdg-open capacitor-build-gui.html
    else
        echo "Please open capacitor-build-gui.html in your browser"
    fi
    exit 0
fi

# Check for port conflicts
PORT=${PORT:-3333}
if lsof -Pi :$PORT -sTCP:LISTEN -t >/dev/null 2>&1 ; then
    echo -e "${YELLOW}⚠️  Port $PORT is already in use${NC}"
    read -p "Try a different port? Enter port number (or press Enter for 3334): " new_port
    PORT=${new_port:-3334}
fi

echo -e "${BLUE}Starting server...${NC}"
echo ""

# Start the server
PORT=$PORT node capacitor-build-server.js &
SERVER_PID=$!

# Wait a moment for server to start
sleep 2

# Check if server started successfully
if ! ps -p $SERVER_PID > /dev/null; then
    echo -e "${YELLOW}⚠️  Server failed to start${NC}"
    echo "Trying to open GUI in demo mode instead..."
    
    if [[ "$OSTYPE" == "darwin"* ]]; then
        open capacitor-build-gui.html
    elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
        xdg-open capacitor-build-gui.html
    fi
    exit 0
fi

echo -e "${GREEN}✓ Server started successfully!${NC}"
echo ""
echo "Opening browser..."

# Open browser
URL="http://localhost:$PORT"
if [[ "$OSTYPE" == "darwin"* ]]; then
    open $URL
elif [[ "$OSTYPE" == "linux-gnu"* ]]; then
    xdg-open $URL
elif [[ "$OSTYPE" == "msys" ]] || [[ "$OSTYPE" == "win32" ]]; then
    start $URL
else
    echo "Please open your browser and navigate to: $URL"
fi

echo ""
echo -e "${GREEN}═══════════════════════════════════════${NC}"
echo -e "  GUI is running at: ${GREEN}$URL${NC}"
echo -e "  Press ${YELLOW}Ctrl+C${NC} to stop the server"
echo -e "${GREEN}═══════════════════════════════════════${NC}"
echo ""

# Handle shutdown
trap "echo '' && echo 'Stopping server...' && kill $SERVER_PID 2>/dev/null && echo 'Server stopped' && exit 0" INT TERM

# Wait for server process
wait $SERVER_PID