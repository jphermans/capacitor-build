# Capacitor/Ionic Universal Build Script

A one-command solution to build, sync, and prepare your Capacitor/Ionic app for iOS, Android, and Web platforms.

## Features

✅ **Interactive platform selection** - Choose which platforms to build for each time  
✅ **Persistent configuration** - Save your preferences for quick rebuilds  
✅ **Smart platform detection** - Automatically adds or updates platforms as needed  
✅ **Auto-open IDEs** - Optionally open Xcode/Android Studio after build  
✅ **Build command detection** - Finds your build script automatically  
✅ **Beautiful CLI output** - Color-coded status messages

## Installation

1. Copy the `capacitor-build.sh` script to your project root
2. Make it executable:
   ```bash
   chmod +x capacitor-build.sh
   ```

## Usage

### First Run (Interactive)

```bash
./capacitor-build.sh
```

You'll be prompted to:
1. Select target platforms (iOS, Android, Web, or combinations)
2. Confirm your build command
3. Choose whether to auto-open IDEs
4. Save configuration for future builds

### Subsequent Runs

If you saved the configuration, just run:
```bash
./capacitor-build.sh
```

It will use your saved settings, or you can choose to reconfigure.

## Configuration File

The script creates `.capacitor-build-config.json` in your project root:

```json
{
  "platforms": ["ios", "android"],
  "buildCommand": "npm run build",
  "autoOpen": true,
  "lastUpdated": "2025-12-25T10:30:00Z"
}
```

### Configuration Options

- **platforms**: Array of platforms to build (`"ios"`, `"android"`, `"web"`)
- **buildCommand**: The command to build your app (e.g., `"npm run build"`)
- **autoOpen**: Automatically open IDEs after build (`true`/`false`)
- **lastUpdated**: Timestamp of last configuration update

## Platform Selection Options

1. **iOS only**
2. **Android only**
3. **Web only**
4. **iOS + Android**
5. **All platforms** (iOS + Android + Web)
6. **Custom selection** (choose each platform individually)

## NPM Integration

Add these scripts to your `package.json`:

```json
{
  "scripts": {
    "cap:build": "./capacitor-build.sh",
    "cap:ios": "PLATFORMS=ios ./capacitor-build.sh",
    "cap:android": "PLATFORMS=android ./capacitor-build.sh",
    "cap:all": "PLATFORMS=all ./capacitor-build.sh"
  }
}
```

Then use:
```bash
npm run cap:build    # Interactive build
npm run cap:ios      # iOS only (uses config)
npm run cap:android  # Android only (uses config)
npm run cap:all      # All platforms
```

## What It Does

### Step 1: Build
Runs your configured build command (e.g., `npm run build`, `npm run ionic:build`)

### Step 2: Add/Update Platforms
For each selected platform:
- If platform doesn't exist: Runs `npx cap add <platform>`
- If platform exists: Runs `npx cap update <platform>`

### Step 3: Sync
Runs `npx cap sync <platform>` for each selected platform

### Step 4: Open (Optional)
If auto-open is enabled, runs `npx cap open <platform>` for each

## Requirements

- Node.js and npm
- Capacitor CLI (`@capacitor/cli`)
- `jq` (for JSON parsing) - Install with:
  ```bash
  # macOS
  brew install jq
  
  # Linux
  sudo apt-get install jq
  ```

## Examples

### Example 1: First-time iOS + Android build
```bash
$ ./capacitor-build.sh

Select platforms to build for:
  1) iOS
  2) Android
  4) iOS + Android
  
Enter choice: 4

Using build command: npm run build
Automatically open IDEs after build? y
Save this configuration for future builds? y

✓ Build completed successfully
✓ Platform ios is ready!
✓ Platform android is ready!
```

### Example 2: Quick rebuild with saved config
```bash
$ ./capacitor-build.sh

Found existing configuration: .capacitor-build-config.json
{
  "platforms": ["ios", "android"],
  "buildCommand": "npm run build",
  "autoOpen": true
}

Use this configuration? y

✓ Build completed successfully
✓ Platform ios is ready!
✓ Platform android is ready!
```

## Troubleshooting

### "jq: command not found"
Install jq:
```bash
brew install jq  # macOS
sudo apt-get install jq  # Linux
```

### "package.json not found"
Make sure you're running the script from your project root directory.

### Build fails
Check that your build command in `package.json` works:
```bash
npm run build  # or your configured command
```

### Platform not syncing
Try removing the platform and letting the script re-add it:
```bash
npx cap remove ios
./capacitor-build.sh
```

## Customization

### Change default behavior
Edit the config file directly:
```bash
vim .capacitor-build-config.json
```

### Reset configuration
Delete the config file to start fresh:
```bash
rm .capacitor-build-config.json
./capacitor-build.sh
```

## Gitignore

Add to your `.gitignore`:
```
# Capacitor build config (optional - only if you want team members to configure their own)
.capacitor-build-config.json
```

Or commit it to share configuration across your team.

## License

MIT

## Contributing

Feel free to modify and adapt to your workflow!