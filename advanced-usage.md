# Advanced Usage Examples

## Package.json Integration

Add these scripts to your `package.json`:

```json
{
  "scripts": {
    "// Build scripts": "",
    "cap:build": "./capacitor-build.sh",
    "cap:build:silent": "./capacitor-build-advanced.sh --silent",
    "cap:build:dry": "./capacitor-build-advanced.sh --dry-run",
    
    "// Platform-specific builds": "",
    "cap:ios": "./capacitor-build-advanced.sh --platforms ios",
    "cap:android": "./capacitor-build-advanced.sh --platforms android",
    "cap:web": "./capacitor-build-advanced.sh --platforms web",
    "cap:mobile": "./capacitor-build-advanced.sh --platforms ios,android",
    "cap:all": "./capacitor-build-advanced.sh --platforms ios,android,web",
    
    "// CI/CD builds": "",
    "cap:ci:ios": "./capacitor-build-advanced.sh --silent --platforms ios --no-open",
    "cap:ci:android": "./capacitor-build-advanced.sh --silent --platforms android --no-open",
    "cap:ci:all": "./capacitor-build-advanced.sh --silent --platforms ios,android,web --no-open",
    
    "// Development helpers": "",
    "cap:ios:open": "npx cap open ios",
    "cap:android:open": "npx cap open android",
    "cap:sync": "npx cap sync",
    "cap:sync:ios": "npx cap sync ios",
    "cap:sync:android": "npx cap sync android"
  }
}
```

## Usage Examples

### Interactive Build
```bash
npm run cap:build
```

### Quick Platform Builds
```bash
npm run cap:ios        # Build for iOS only
npm run cap:android    # Build for Android only
npm run cap:mobile     # Build for iOS + Android
npm run cap:all        # Build all platforms
```

### CI/CD Builds
```bash
npm run cap:ci:ios     # Silent iOS build (no IDE opening)
npm run cap:ci:all     # Silent build for all platforms
```

### Development Workflow
```bash
npm run cap:build      # Build and sync
npm run cap:ios:open   # Open Xcode
```

## GitHub Actions Workflow

Create `.github/workflows/capacitor-build.yml`:

```yaml
name: Capacitor Build

on:
  push:
    branches: [ main, develop ]
  pull_request:
    branches: [ main ]

jobs:
  build-ios:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'
      
      - name: Install dependencies
        run: |
          npm ci
          brew install jq
      
      - name: Make build script executable
        run: chmod +x capacitor-build-advanced.sh
      
      - name: Build iOS
        run: npm run cap:ci:ios
        env:
          PLATFORMS: ios
          AUTO_OPEN: false
      
      - name: Archive iOS build
        run: |
          cd ios/App
          xcodebuild archive \
            -workspace App.xcworkspace \
            -scheme App \
            -archivePath build/App.xcarchive
      
      - name: Upload iOS artifact
        uses: actions/upload-artifact@v4
        with:
          name: ios-build
          path: ios/App/build/App.xcarchive

  build-android:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'
      
      - name: Setup Java
        uses: actions/setup-java@v4
        with:
          distribution: 'temurin'
          java-version: '17'
      
      - name: Install dependencies
        run: |
          npm ci
          sudo apt-get update
          sudo apt-get install -y jq
      
      - name: Make build script executable
        run: chmod +x capacitor-build-advanced.sh
      
      - name: Build Android
        run: npm run cap:ci:android
        env:
          PLATFORMS: android
          AUTO_OPEN: false
      
      - name: Build APK
        run: |
          cd android
          ./gradlew assembleDebug
      
      - name: Upload Android artifact
        uses: actions/upload-artifact@v4
        with:
          name: android-build
          path: android/app/build/outputs/apk/debug/*.apk

  build-all:
    runs-on: macos-latest
    steps:
      - uses: actions/checkout@v4
      
      - name: Setup Node.js
        uses: actions/setup-node@v4
        with:
          node-version: '20'
          cache: 'npm'
      
      - name: Install dependencies
        run: |
          npm ci
          brew install jq
      
      - name: Make build script executable
        run: chmod +x capacitor-build-advanced.sh
      
      - name: Build all platforms
        run: |
          PLATFORMS=all AUTO_OPEN=false SILENT=true ./capacitor-build-advanced.sh
```

## GitLab CI/CD

Create `.gitlab-ci.yml`:

```yaml
stages:
  - build
  - deploy

variables:
  NODE_VERSION: "20"

.build_template: &build_template
  before_script:
    - npm ci
    - chmod +x capacitor-build-advanced.sh
  cache:
    paths:
      - node_modules/

build:ios:
  <<: *build_template
  stage: build
  image: node:${NODE_VERSION}
  tags:
    - macos
  script:
    - brew install jq
    - PLATFORMS=ios AUTO_OPEN=false SILENT=true ./capacitor-build-advanced.sh
  artifacts:
    paths:
      - ios/
    expire_in: 1 week

build:android:
  <<: *build_template
  stage: build
  image: node:${NODE_VERSION}
  script:
    - apt-get update && apt-get install -y jq
    - PLATFORMS=android AUTO_OPEN=false SILENT=true ./capacitor-build-advanced.sh
  artifacts:
    paths:
      - android/
    expire_in: 1 week

build:all:
  <<: *build_template
  stage: build
  image: node:${NODE_VERSION}
  tags:
    - macos
  script:
    - brew install jq
    - npm run cap:ci:all
  artifacts:
    paths:
      - ios/
      - android/
      - dist/
    expire_in: 1 week
  only:
    - main
    - develop
```

## Environment Variables Reference

All environment variables for advanced script:

```bash
# Platform selection
export PLATFORMS="ios,android"     # or "all", "ios", "android", "web"

# Build configuration  
export BUILD_COMMAND="npm run build"
export AUTO_OPEN="false"           # true/false
export SILENT="true"               # true/false
export DRY_RUN="true"              # true/false

# Run build
./capacitor-build-advanced.sh
```

## Custom Build Hooks

Create `.capacitor-hooks/` directory with custom scripts:

### Pre-build Hook
`.capacitor-hooks/pre-build.sh`:
```bash
#!/bin/bash
echo "Running pre-build tasks..."

# Clean build directories
rm -rf dist/
rm -rf www/

# Update version from package.json
VERSION=$(jq -r .version package.json)
echo "Building version: $VERSION"

# Run linting
npm run lint

# Run tests
npm test
```

### Post-build Hook
`.capacitor-hooks/post-build.sh`:
```bash
#!/bin/bash
echo "Running post-build tasks..."

# Generate build report
echo "Build completed at: $(date)" > build-report.txt
echo "Platforms: ${SELECTED_PLATFORMS[*]}" >> build-report.txt

# Send notification (example)
# curl -X POST https://hooks.slack.com/... -d "Build completed!"

# Upload sourcemaps (example)
# npm run upload-sourcemaps
```

Make hooks executable:
```bash
chmod +x .capacitor-hooks/*.sh
```

## Docker Build Example

Create `Dockerfile`:
```dockerfile
FROM node:20

# Install dependencies
RUN apt-get update && apt-get install -y \
    jq \
    && rm -rf /var/lib/apt/lists/*

WORKDIR /app

# Copy package files
COPY package*.json ./
RUN npm ci

# Copy source
COPY . .

# Make script executable
RUN chmod +x capacitor-build-advanced.sh

# Build command
CMD ["npm", "run", "cap:ci:all"]
```

Build and run:
```bash
docker build -t my-app-builder .
docker run -v $(pwd)/output:/app/dist my-app-builder
```

## Makefile Integration

Create `Makefile`:
```makefile
.PHONY: build-ios build-android build-all clean help

help:
	@echo "Available targets:"
	@echo "  build-ios      - Build for iOS"
	@echo "  build-android  - Build for Android"
	@echo "  build-all      - Build all platforms"
	@echo "  clean          - Clean build artifacts"

build-ios:
	./capacitor-build-advanced.sh --platforms ios

build-android:
	./capacitor-build-advanced.sh --platforms android

build-all:
	./capacitor-build-advanced.sh --platforms ios,android,web

clean:
	rm -rf ios/App/build
	rm -rf android/app/build
	rm -rf dist
	rm -rf www
```

Usage:
```bash
make build-ios
make build-all
```

## Production Build Example

`.capacitor-build-config.json` for production:
```json
{
  "platforms": ["ios", "android"],
  "buildCommand": "npm run build -- --mode production",
  "autoOpen": false,
  "lastUpdated": "2025-12-25T10:30:00Z"
}
```

Environment-specific builds:
```bash
# Development
BUILD_COMMAND="npm run build:dev" npm run cap:build

# Staging
BUILD_COMMAND="npm run build:staging" npm run cap:build

# Production
BUILD_COMMAND="npm run build:prod" npm run cap:build
```