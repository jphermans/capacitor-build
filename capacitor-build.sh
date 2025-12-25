#!/bin/bash

# Capacitor/Ionic Universal Build Script
# Handles: build → sync → capacitor add/update
# Supports: iOS, Android, Web
# Author: JP
# Version: 1.0

set -e  # Exit on error

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

# Configuration file name
CONFIG_FILE=".capacitor-build-config.json"

# Function to print colored output
print_info() {
    echo -e "${BLUE}ℹ ${NC}$1"
}

print_success() {
    echo -e "${GREEN}✓ ${NC}$1"
}

print_warning() {
    echo -e "${YELLOW}⚠ ${NC}$1"
}

print_error() {
    echo -e "${RED}✗ ${NC}$1"
}

# Function to check if running in project root
check_project_root() {
    if [ ! -f "package.json" ]; then
        print_error "package.json not found. Please run this script from your project root."
        exit 1
    fi
    
    if [ ! -f "capacitor.config.ts" ] && [ ! -f "capacitor.config.json" ]; then
        print_warning "No capacitor.config file found. Make sure Capacitor is initialized."
    fi
}

# Function to load existing config
load_config() {
    if [ -f "$CONFIG_FILE" ]; then
        print_info "Found existing configuration: $CONFIG_FILE"
        cat "$CONFIG_FILE"
        echo ""
        read -p "Use this configuration? (y/n): " use_existing
        if [[ $use_existing =~ ^[Yy]$ ]]; then
            PLATFORMS=$(jq -r '.platforms[]' "$CONFIG_FILE" | tr '\n' ' ')
            BUILD_COMMAND=$(jq -r '.buildCommand' "$CONFIG_FILE")
            AUTO_OPEN=$(jq -r '.autoOpen' "$CONFIG_FILE")
            return 0
        fi
    fi
    return 1
}

# Function to save config
save_config() {
    local platforms_array=$(printf '%s\n' "${SELECTED_PLATFORMS[@]}" | jq -R . | jq -s .)
    
    cat > "$CONFIG_FILE" <<EOF
{
  "platforms": $platforms_array,
  "buildCommand": "$BUILD_COMMAND",
  "autoOpen": $AUTO_OPEN,
  "lastUpdated": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
}
EOF
    
    print_success "Configuration saved to $CONFIG_FILE"
}

# Function to select platforms
select_platforms() {
    echo ""
    print_info "Select platforms to build for:"
    echo "  1) iOS"
    echo "  2) Android"
    echo "  3) Web"
    echo "  4) iOS + Android"
    echo "  5) All platforms (iOS + Android + Web)"
    echo "  6) Custom selection"
    echo ""
    read -p "Enter choice (1-6): " choice
    
    case $choice in
        1) SELECTED_PLATFORMS=("ios") ;;
        2) SELECTED_PLATFORMS=("android") ;;
        3) SELECTED_PLATFORMS=("web") ;;
        4) SELECTED_PLATFORMS=("ios" "android") ;;
        5) SELECTED_PLATFORMS=("ios" "android" "web") ;;
        6)
            SELECTED_PLATFORMS=()
            read -p "Include iOS? (y/n): " inc_ios
            [[ $inc_ios =~ ^[Yy]$ ]] && SELECTED_PLATFORMS+=("ios")
            read -p "Include Android? (y/n): " inc_android
            [[ $inc_android =~ ^[Yy]$ ]] && SELECTED_PLATFORMS+=("android")
            read -p "Include Web? (y/n): " inc_web
            [[ $inc_web =~ ^[Yy]$ ]] && SELECTED_PLATFORMS+=("web")
            ;;
        *)
            print_error "Invalid choice"
            exit 1
            ;;
    esac
    
    if [ ${#SELECTED_PLATFORMS[@]} -eq 0 ]; then
        print_error "No platforms selected"
        exit 1
    fi
    
    print_success "Selected platforms: ${SELECTED_PLATFORMS[*]}"
}

# Function to detect build command
detect_build_command() {
    if grep -q "\"ionic:build\"" package.json; then
        BUILD_COMMAND="npm run ionic:build"
    elif grep -q "\"build\"" package.json; then
        BUILD_COMMAND="npm run build"
    else
        print_warning "No build script detected in package.json"
        read -p "Enter your build command (e.g., 'npm run build'): " BUILD_COMMAND
    fi
    
    print_info "Using build command: $BUILD_COMMAND"
}

# Function to check if platform is already added
platform_exists() {
    local platform=$1
    if [ -d "$platform" ]; then
        return 0
    else
        return 1
    fi
}

# Function to add or update platform
add_platform() {
    local platform=$1
    
    if platform_exists "$platform"; then
        print_info "Platform '$platform' already exists, updating..."
        npx cap update $platform
    else
        print_info "Adding platform '$platform'..."
        npx cap add $platform
    fi
}

# Function to build the project
build_project() {
    print_info "Building project..."
    echo "Running: $BUILD_COMMAND"
    
    if eval $BUILD_COMMAND; then
        print_success "Build completed successfully"
    else
        print_error "Build failed"
        exit 1
    fi
}

# Function to sync capacitor
sync_capacitor() {
    local platform=$1
    print_info "Syncing Capacitor for $platform..."
    
    if npx cap sync $platform; then
        print_success "Sync completed for $platform"
    else
        print_error "Sync failed for $platform"
        exit 1
    fi
}

# Function to open platform
open_platform() {
    local platform=$1
    
    if [[ $AUTO_OPEN == "true" ]]; then
        print_info "Opening $platform..."
        npx cap open $platform
    fi
}

# Main execution
main() {
    clear
    echo "╔════════════════════════════════════════╗"
    echo "║  Capacitor/Ionic Universal Build      ║"
    echo "╚════════════════════════════════════════╝"
    echo ""
    
    check_project_root
    
    # Try to load existing config
    if ! load_config; then
        select_platforms
        detect_build_command
        
        read -p "Automatically open IDEs after build? (y/n): " auto_open
        if [[ $auto_open =~ ^[Yy]$ ]]; then
            AUTO_OPEN="true"
        else
            AUTO_OPEN="false"
        fi
        
        # Save configuration
        read -p "Save this configuration for future builds? (y/n): " save_conf
        if [[ $save_conf =~ ^[Yy]$ ]]; then
            save_config
        fi
    fi
    
    echo ""
    print_info "Starting build process..."
    echo ""
    
    # Step 1: Build
    build_project
    
    # Step 2: Process each platform
    for platform in "${SELECTED_PLATFORMS[@]}"; do
        echo ""
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        print_info "Processing platform: $platform"
        echo "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
        
        # Add/update platform
        add_platform "$platform"
        
        # Sync platform
        sync_capacitor "$platform"
        
        # Open platform (if enabled)
        open_platform "$platform"
        
        print_success "Platform $platform is ready!"
    done
    
    echo ""
    echo "╔════════════════════════════════════════╗"
    echo "║  Build process completed successfully! ║"
    echo "╚════════════════════════════════════════╝"
    echo ""
    
    print_info "Next steps:"
    for platform in "${SELECTED_PLATFORMS[@]}"; do
        case $platform in
            ios)
                echo "  • iOS: Open Xcode and build/run the app"
                echo "    → npx cap open ios"
                ;;
            android)
                echo "  • Android: Open Android Studio and build/run the app"
                echo "    → npx cap open android"
                ;;
            web)
                echo "  • Web: Deploy your built files from the build directory"
                ;;
        esac
    done
    
    echo ""
    print_info "Configuration file: $CONFIG_FILE"
    print_info "To rebuild with same settings, just run: ./capacitor-build.sh"
}

# Run main function
main "$@"