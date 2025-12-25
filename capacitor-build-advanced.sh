#!/bin/bash

# Capacitor/Ionic Universal Build Script - Enhanced Version
# Supports: Environment variables for CI/CD, Silent mode, Pre/Post hooks
# Author: JP
# Version: 2.0

set -e

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

CONFIG_FILE=".capacitor-build-config.json"
SILENT_MODE=${SILENT:-false}
DRY_RUN=${DRY_RUN:-false}

# Parse command line arguments
while [[ $# -gt 0 ]]; do
    case $1 in
        --silent|-s)
            SILENT_MODE=true
            shift
            ;;
        --dry-run|-d)
            DRY_RUN=true
            shift
            ;;
        --platforms|-p)
            ENV_PLATFORMS="$2"
            shift 2
            ;;
        --build-cmd|-b)
            ENV_BUILD_CMD="$2"
            shift 2
            ;;
        --no-open)
            ENV_NO_OPEN=true
            shift
            ;;
        --help|-h)
            echo "Usage: $0 [OPTIONS]"
            echo ""
            echo "Options:"
            echo "  -s, --silent          Silent mode (no prompts, use config)"
            echo "  -d, --dry-run         Show what would be done without executing"
            echo "  -p, --platforms       Platforms to build (comma-separated: ios,android,web)"
            echo "  -b, --build-cmd       Build command to use"
            echo "  --no-open             Don't open IDEs automatically"
            echo "  -h, --help            Show this help message"
            echo ""
            echo "Environment variables:"
            echo "  PLATFORMS             Platforms to build"
            echo "  BUILD_COMMAND         Build command"
            echo "  AUTO_OPEN             Auto-open IDEs (true/false)"
            echo "  SILENT                Silent mode (true/false)"
            echo "  DRY_RUN               Dry run mode (true/false)"
            echo ""
            echo "Examples:"
            echo "  $0 --platforms ios,android"
            echo "  PLATFORMS=ios AUTO_OPEN=false $0 --silent"
            echo "  $0 --dry-run --platforms ios"
            exit 0
            ;;
        *)
            echo "Unknown option: $1"
            echo "Use --help for usage information"
            exit 1
            ;;
    esac
done

print_info() {
    [[ $SILENT_MODE == "true" ]] && return
    echo -e "${BLUE}ℹ ${NC}$1"
}

print_success() {
    [[ $SILENT_MODE == "true" ]] && return
    echo -e "${GREEN}✓ ${NC}$1"
}

print_warning() {
    echo -e "${YELLOW}⚠ ${NC}$1" >&2
}

print_error() {
    echo -e "${RED}✗ ${NC}$1" >&2
}

execute_command() {
    local cmd="$1"
    local description="$2"
    
    if [[ $DRY_RUN == "true" ]]; then
        print_info "[DRY RUN] Would execute: $cmd"
        return 0
    fi
    
    if eval "$cmd"; then
        [[ -n "$description" ]] && print_success "$description"
        return 0
    else
        [[ -n "$description" ]] && print_error "$description failed"
        return 1
    fi
}

check_dependencies() {
    local missing_deps=()
    
    if ! command -v jq &> /dev/null; then
        missing_deps+=("jq")
    fi
    
    if ! command -v npx &> /dev/null; then
        missing_deps+=("npx (Node.js)")
    fi
    
    if [ ${#missing_deps[@]} -ne 0 ]; then
        print_error "Missing dependencies: ${missing_deps[*]}"
        print_info "Install with:"
        [[ " ${missing_deps[*]} " =~ " jq " ]] && echo "  brew install jq  # macOS"
        exit 1
    fi
}

check_project_root() {
    if [ ! -f "package.json" ]; then
        print_error "package.json not found. Run from project root."
        exit 1
    fi
}

run_hook() {
    local hook_name="$1"
    local hook_script=".capacitor-hooks/$hook_name.sh"
    
    if [ -f "$hook_script" ] && [ -x "$hook_script" ]; then
        print_info "Running $hook_name hook..."
        execute_command "$hook_script" "$hook_name hook"
    fi
}

load_config() {
    # Priority: CLI args > Environment vars > Config file > Interactive
    
    if [ -n "$ENV_PLATFORMS" ]; then
        IFS=',' read -ra SELECTED_PLATFORMS <<< "$ENV_PLATFORMS"
    elif [ -n "$PLATFORMS" ]; then
        case "$PLATFORMS" in
            all) SELECTED_PLATFORMS=("ios" "android" "web") ;;
            ios) SELECTED_PLATFORMS=("ios") ;;
            android) SELECTED_PLATFORMS=("android") ;;
            web) SELECTED_PLATFORMS=("web") ;;
            *) IFS=',' read -ra SELECTED_PLATFORMS <<< "$PLATFORMS" ;;
        esac
    elif [ -f "$CONFIG_FILE" ]; then
        if [[ $SILENT_MODE == "true" ]]; then
            PLATFORMS_JSON=$(jq -r '.platforms[]' "$CONFIG_FILE" | tr '\n' ' ')
            read -ra SELECTED_PLATFORMS <<< "$PLATFORMS_JSON"
            BUILD_COMMAND=$(jq -r '.buildCommand' "$CONFIG_FILE")
            AUTO_OPEN=$(jq -r '.autoOpen' "$CONFIG_FILE")
            return 0
        else
            print_info "Found existing configuration"
            cat "$CONFIG_FILE" | jq .
            echo ""
            read -p "Use this configuration? (y/n): " use_existing
            if [[ $use_existing =~ ^[Yy]$ ]]; then
                PLATFORMS_JSON=$(jq -r '.platforms[]' "$CONFIG_FILE" | tr '\n' ' ')
                read -ra SELECTED_PLATFORMS <<< "$PLATFORMS_JSON"
                BUILD_COMMAND=$(jq -r '.buildCommand' "$CONFIG_FILE")
                AUTO_OPEN=$(jq -r '.autoOpen' "$CONFIG_FILE")
                return 0
            fi
        fi
    fi
    
    return 1
}

select_platforms() {
    [[ $SILENT_MODE == "true" ]] && return
    
    echo ""
    print_info "Select platforms:"
    echo "  1) iOS"
    echo "  2) Android"
    echo "  3) Web"
    echo "  4) iOS + Android"
    echo "  5) All platforms"
    echo "  6) Custom"
    echo ""
    read -p "Choice (1-6): " choice
    
    case $choice in
        1) SELECTED_PLATFORMS=("ios") ;;
        2) SELECTED_PLATFORMS=("android") ;;
        3) SELECTED_PLATFORMS=("web") ;;
        4) SELECTED_PLATFORMS=("ios" "android") ;;
        5) SELECTED_PLATFORMS=("ios" "android" "web") ;;
        6)
            SELECTED_PLATFORMS=()
            read -p "iOS? (y/n): " inc && [[ $inc =~ ^[Yy]$ ]] && SELECTED_PLATFORMS+=("ios")
            read -p "Android? (y/n): " inc && [[ $inc =~ ^[Yy]$ ]] && SELECTED_PLATFORMS+=("android")
            read -p "Web? (y/n): " inc && [[ $inc =~ ^[Yy]$ ]] && SELECTED_PLATFORMS+=("web")
            ;;
        *) print_error "Invalid choice"; exit 1 ;;
    esac
}

detect_build_command() {
    if [ -n "$ENV_BUILD_CMD" ]; then
        BUILD_COMMAND="$ENV_BUILD_CMD"
    elif [ -n "$BUILD_COMMAND_ENV" ]; then
        BUILD_COMMAND="$BUILD_COMMAND_ENV"
    elif grep -q "\"ionic:build\"" package.json 2>/dev/null; then
        BUILD_COMMAND="npm run ionic:build"
    elif grep -q "\"build\"" package.json 2>/dev/null; then
        BUILD_COMMAND="npm run build"
    else
        if [[ $SILENT_MODE == "true" ]]; then
            print_error "No build command configured"
            exit 1
        fi
        read -p "Build command: " BUILD_COMMAND
    fi
}

save_config() {
    [[ $DRY_RUN == "true" ]] && return
    
    local platforms_array=$(printf '%s\n' "${SELECTED_PLATFORMS[@]}" | jq -R . | jq -s .)
    
    cat > "$CONFIG_FILE" <<EOF
{
  "platforms": $platforms_array,
  "buildCommand": "$BUILD_COMMAND",
  "autoOpen": ${AUTO_OPEN:-false},
  "lastUpdated": "$(date -u +"%Y-%m-%dT%H:%M:%SZ")"
}
EOF
    
    print_success "Config saved"
}

platform_exists() {
    [ -d "$1" ]
}

add_platform() {
    local platform=$1
    
    if platform_exists "$platform"; then
        execute_command "npx cap update $platform" "Updated $platform"
    else
        execute_command "npx cap add $platform" "Added $platform"
    fi
}

build_project() {
    print_info "Building..."
    execute_command "$BUILD_COMMAND" "Build completed" || exit 1
}

sync_capacitor() {
    local platform=$1
    execute_command "npx cap sync $platform" "Synced $platform" || exit 1
}

open_platform() {
    local platform=$1
    
    [[ $ENV_NO_OPEN == "true" ]] && return
    [[ ${AUTO_OPEN:-false} != "true" ]] && return
    
    execute_command "npx cap open $platform" "Opened $platform"
}

main() {
    [[ $SILENT_MODE != "true" ]] && clear
    [[ $SILENT_MODE != "true" ]] && echo "╔════════════════════════════════════════╗"
    [[ $SILENT_MODE != "true" ]] && echo "║  Capacitor Universal Build v2.0        ║"
    [[ $SILENT_MODE != "true" ]] && echo "╚════════════════════════════════════════╝"
    [[ $SILENT_MODE != "true" ]] && echo ""
    
    check_dependencies
    check_project_root
    
    # Pre-build hook
    run_hook "pre-build"
    
    if ! load_config; then
        select_platforms
        detect_build_command
        
        if [[ $SILENT_MODE != "true" ]]; then
            read -p "Auto-open IDEs? (y/n): " auto_open
            AUTO_OPEN=$([[ $auto_open =~ ^[Yy]$ ]] && echo "true" || echo "false")
            
            read -p "Save config? (y/n): " save_conf
            [[ $save_conf =~ ^[Yy]$ ]] && save_config
        fi
    fi
    
    [[ ${#SELECTED_PLATFORMS[@]} -eq 0 ]] && { print_error "No platforms selected"; exit 1; }
    
    detect_build_command
    
    print_info "Platforms: ${SELECTED_PLATFORMS[*]}"
    print_info "Build: $BUILD_COMMAND"
    [[ $DRY_RUN == "true" ]] && print_warning "DRY RUN MODE - No changes will be made"
    echo ""
    
    build_project
    
    for platform in "${SELECTED_PLATFORMS[@]}"; do
        echo ""
        print_info "Processing: $platform"
        add_platform "$platform"
        sync_capacitor "$platform"
        open_platform "$platform"
        print_success "$platform ready!"
    done
    
    # Post-build hook
    run_hook "post-build"
    
    echo ""
    print_success "Build complete!"
    [[ $SILENT_MODE != "true" ]] && echo ""
}

main "$@"