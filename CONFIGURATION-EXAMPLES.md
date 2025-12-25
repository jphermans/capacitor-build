# Example Configuration Files

## Basic Configuration
`.capacitor-build-config.json` - Default setup for iOS and Android:
```json
{
  "platforms": ["ios", "android"],
  "buildCommand": "npm run build",
  "autoOpen": true,
  "lastUpdated": "2025-12-25T10:30:00Z"
}
```

## iOS Only Configuration
For iOS-only development:
```json
{
  "platforms": ["ios"],
  "buildCommand": "npm run build",
  "autoOpen": true,
  "lastUpdated": "2025-12-25T10:30:00Z"
}
```

## Android Only Configuration
For Android-only development:
```json
{
  "platforms": ["android"],
  "buildCommand": "npm run build",
  "autoOpen": true,
  "lastUpdated": "2025-12-25T10:30:00Z"
}
```

## All Platforms Configuration
For comprehensive multi-platform builds:
```json
{
  "platforms": ["ios", "android", "web"],
  "buildCommand": "npm run build",
  "autoOpen": false,
  "lastUpdated": "2025-12-25T10:30:00Z"
}
```

## Production Configuration
For production builds with custom command:
```json
{
  "platforms": ["ios", "android"],
  "buildCommand": "npm run build -- --mode production",
  "autoOpen": false,
  "lastUpdated": "2025-12-25T10:30:00Z"
}
```

## Ionic Angular Configuration
```json
{
  "platforms": ["ios", "android"],
  "buildCommand": "npm run ionic:build",
  "autoOpen": true,
  "lastUpdated": "2025-12-25T10:30:00Z"
}
```

## Ionic React Configuration
```json
{
  "platforms": ["ios", "android"],
  "buildCommand": "npm run build",
  "autoOpen": true,
  "lastUpdated": "2025-12-25T10:30:00Z"
}
```

## CI/CD Configuration
For automated builds without IDE opening:
```json
{
  "platforms": ["ios", "android", "web"],
  "buildCommand": "npm run build:prod",
  "autoOpen": false,
  "lastUpdated": "2025-12-25T10:30:00Z"
}
```

## Web-First Configuration
Focus on web with optional mobile:
```json
{
  "platforms": ["web"],
  "buildCommand": "npm run build",
  "autoOpen": false,
  "lastUpdated": "2025-12-25T10:30:00Z"
}
```

## Team Shared Configuration
Commit this to share across team:
```json
{
  "platforms": ["ios", "android"],
  "buildCommand": "npm run build",
  "autoOpen": false,
  "lastUpdated": "2025-12-25T10:30:00Z"
}
```

## Quick Reference

### Configuration Fields

- **platforms** (required): Array of platforms to build
  - Options: `"ios"`, `"android"`, `"web"`
  - Example: `["ios", "android"]`

- **buildCommand** (required): Command to build your app
  - Common values:
    - `"npm run build"`
    - `"npm run ionic:build"`
    - `"npm run build -- --mode production"`
    - `"yarn build"`
    - `"pnpm build"`

- **autoOpen** (optional): Auto-open IDEs after build
  - Values: `true` or `false`
  - Default: `false`

- **lastUpdated** (auto-generated): ISO timestamp of last update
  - Format: `"2025-12-25T10:30:00Z"`

### Creating Configuration

#### Option 1: Use the build script
Run the script and save configuration when prompted:
```bash
./capacitor-build.sh
# Follow prompts and choose "Save this configuration"
```

#### Option 2: Create manually
Create `.capacitor-build-config.json` in project root:
```bash
cat > .capacitor-build-config.json << 'EOF'
{
  "platforms": ["ios", "android"],
  "buildCommand": "npm run build",
  "autoOpen": true,
  "lastUpdated": "2025-12-25T10:30:00Z"
}
EOF
```

#### Option 3: Copy from examples
```bash
# Copy iOS + Android config
cp examples/.capacitor-build-config.ios-android.json .capacitor-build-config.json

# Or use curl to download
curl -o .capacitor-build-config.json https://example.com/configs/default.json
```

### Modifying Configuration

#### Edit directly
```bash
# Using your editor
vim .capacitor-build-config.json
code .capacitor-build-config.json

# Using jq
jq '.platforms = ["ios"]' .capacitor-build-config.json > tmp.json && mv tmp.json .capacitor-build-config.json
```

#### Re-run interactive setup
```bash
# Delete config and re-run
rm .capacitor-build-config.json
./capacitor-build.sh
```

### Configuration Tips

1. **Commit to Git**: Share configuration across team
   ```bash
   git add .capacitor-build-config.json
   git commit -m "Add Capacitor build configuration"
   ```

2. **Git ignore**: Keep personal preferences private
   ```bash
   echo ".capacitor-build-config.json" >> .gitignore
   ```

3. **Multiple configs**: Use different configs for different scenarios
   ```bash
   # Development
   cp .capacitor-build-config.dev.json .capacitor-build-config.json
   ./capacitor-build.sh
   
   # Production
   cp .capacitor-build-config.prod.json .capacitor-build-config.json
   ./capacitor-build.sh
   ```

4. **Environment override**: Override config with env vars
   ```bash
   PLATFORMS=ios AUTO_OPEN=false ./capacitor-build-advanced.sh --silent
   ```

### Validation

Validate your config file:
```bash
# Check if valid JSON
jq . .capacitor-build-config.json

# Check required fields
jq -e '.platforms, .buildCommand' .capacitor-build-config.json
```

### Troubleshooting

**Config not found**
- Ensure file is in project root
- Check filename is exactly `.capacitor-build-config.json`

**Invalid JSON**
- Validate with: `jq . .capacitor-build-config.json`
- Check for trailing commas, quotes, brackets

**Build command not working**
- Test command separately: `npm run build`
- Check package.json scripts section
- Verify command syntax

**Platforms not recognized**
- Must be exactly: `"ios"`, `"android"`, or `"web"`
- Case-sensitive
- Must be array: `["ios"]` not `"ios"`