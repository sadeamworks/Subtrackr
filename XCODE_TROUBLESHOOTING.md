# Xcode Command Line Tools Troubleshooting

## Current Status
Command Line Tools appear to be installed, but there's a configuration issue.

## Quick Fixes

### Fix 1: Reset and Reinstall (Recommended)

```bash
# Reset Xcode path
sudo xcode-select --reset

# Reinstall Command Line Tools
xcode-select --install
```

Wait for installation dialog, click "Install", then try again.

### Fix 2: Accept Xcode License

```bash
sudo xcodebuild -license accept
```

### Fix 3: Update Command Line Tools

```bash
# Check for updates
softwareupdate --list

# Install updates if available
softwareupdate --install --all
```

### Fix 4: Set Correct Path

```bash
# If you have full Xcode installed
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer

# Or if using Command Line Tools only
sudo xcode-select --switch /Library/Developer/CommandLineTools
```

### Fix 5: Verify Installation

```bash
# Check current path
xcode-select -p

# Test xcodebuild
xcodebuild -version

# Test xcrun
xcrun --version
```

## Common Issues

### Issue: "not a developer tool"
**Solution**: Command Line Tools need to be reinstalled or updated

### Issue: License not accepted
**Solution**: Run `sudo xcodebuild -license accept`

### Issue: Wrong path set
**Solution**: Reset with `sudo xcode-select --reset`

## After Fixing

Try running the app again:
```bash
cd /Users/essam/subtrackr
flutter clean
flutter run -d macos
```

## Alternative: Use iOS Simulator Instead

If macOS desktop continues to have issues, use iOS Simulator:

```bash
# Open Simulator
open -a Simulator

# In Simulator: File → Open Simulator → iPhone 15

# Run app
flutter run
```

This avoids macOS-specific build issues.

## Full Xcode Installation (Last Resort)

If nothing works, install full Xcode:

1. Open App Store
2. Search "Xcode"
3. Install (large download, ~10GB)
4. Open Xcode once to accept license
5. Run: `sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer`

---

**Try Fix 1 first** - it resolves most issues!
