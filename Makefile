# Capacitor Build Manager - Makefile
# Convenient commands for common tasks

.PHONY: help install dev build clean test lint format docker-build docker-run docker-stop

# Default target
help:
	@echo "Capacitor Build Manager - Available Commands:"
	@echo ""
	@echo "Development:"
	@echo "  make install      - Install dependencies"
	@echo "  make dev          - Run in development mode"
	@echo "  make start        - Start the GUI server"
	@echo "  make test         - Run tests"
	@echo "  make lint         - Run linter"
	@echo "  make format       - Format code"
	@echo ""
	@echo "Building:"
	@echo "  make build        - Build for current platform"
	@echo "  make build:all    - Build for all platforms"
	@echo "  make build:mac    - Build for macOS"
	@echo "  make build:win    - Build for Windows"
	@echo "  make build:linux  - Build for Linux"
	@echo ""
	@echo "Docker:"
	@echo "  make docker-build     - Build Docker image (no cache)"
	@echo "  make docker-build-fast - Build Docker image (with cache)"
	@echo "  make docker-run      - Run Docker container"
	@echo "  make docker-stop     - Stop Docker container"
	@echo ""
	@echo "Utilities:"
	@echo "  make clean        - Clean build artifacts"
	@echo "  make setup        - Initial project setup"
	@echo "  make check        - Check dependencies"

# Installation
install:
	@echo "Installing dependencies..."
	npm install
	@echo "✓ Dependencies installed"

# Development
dev:
	@echo "Starting development mode..."
	NODE_ENV=development npm start

start:
	@echo "Starting GUI server..."
	./start-gui.sh

# Testing
test:
	@echo "Running tests..."
	npm test

lint:
	@echo "Running linter..."
	npm run lint

format:
	@echo "Formatting code..."
	npm run format

# Building
build:
	@echo "Building for current platform..."
	npm run build

build:all:
	@echo "Building for all platforms..."
	npm run build:all

build:mac:
	@echo "Building for macOS..."
	npm run build:mac

build:mac:universal:
	@echo "Building macOS Universal binary..."
	npm run build:mac:universal

build:mac:arm64:
	@echo "Building macOS ARM64 binary..."
	npm run build:mac:arm64

build:mac:x64:
	@echo "Building macOS x64 binary..."
	npm run build:mac:x64

build:win:
	@echo "Building for Windows..."
	npm run build:win

build:linux:
	@echo "Building for Linux..."
	npm run build:linux

build:linux:appimage:
	@echo "Building Linux AppImage..."
	npm run build:linux:appimage

build:linux:deb:
	@echo "Building Linux DEB package..."
	npm run build:linux:deb

build:linux:rpm:
	@echo "Building Linux RPM package..."
	npm run build:linux:rpm

# Docker
docker-build:
	@echo "Building Docker image..."
	docker build --no-cache -t capacitor-build-manager:latest .

docker-build-fast:
	@echo "Building Docker image (with cache)..."
	docker build -t capacitor-build-manager:latest .

docker-run:
	@echo "Running Docker container..."
	docker-compose up -d

docker-stop:
	@echo "Stopping Docker container..."
	docker-compose down

docker-logs:
	@echo "Showing Docker logs..."
	docker-compose logs -f

# Utilities
clean:
	@echo "Cleaning build artifacts..."
	rm -rf dist-electron/
	rm -rf node_modules/.cache/
	@echo "✓ Cleaned"

setup:
	@echo "Setting up project..."
	@chmod +x capacitor-build.sh capacitor-build-advanced.sh start-gui.sh capacitor-build-server.js
	@mkdir -p .capacitor-hooks
	@mkdir -p dist-electron
	@echo "✓ Project setup complete"

check:
	@echo "Checking dependencies..."
	@command -v node >/dev/null 2>&1 || { echo "❌ Node.js not found"; exit 1; }
	@command -v npm >/dev/null 2>&1 || { echo "❌ npm not found"; exit 1; }
	@command -v jq >/dev/null 2>&1 || { echo "❌ jq not found"; exit 1; }
	@echo "✓ All dependencies installed"

# Quick commands
quick-build:
	@echo "Quick build (iOS + Android)..."
	./capacitor-build-advanced.sh --silent --platforms ios,android

quick-sync:
	@echo "Quick sync (iOS + Android)..."
	./capacitor-build-advanced.sh --silent --platforms ios,android --no-open

# Release
release: clean build:all
	@echo "Creating release..."
	@echo "✓ Release ready in dist-electron/"

# Documentation
docs:
	@echo "Opening documentation..."
	@open PROJECT_OVERVIEW.md || xdg-open PROJECT_OVERVIEW.md || start PROJECT_OVERVIEW.md
