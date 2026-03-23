# Fix: Xcode Command Line Tools Missing

## The Problem
```
xcrun: error: unable to find utility "xcodebuild", not a developer tool or in PATH
```

This means Xcode Command Line Tools are not installed or not properly configured.

## Solution

### Step 1: Install Xcode Command Line Tools

Run this command:
```bash
xcode-select --install
```

This will:
- Open a dialog box
- Ask you to install Command Line Tools
- Click "Install"
- Wait for download and installation (5-10 minutes)

### Step 2: Verify Installation

After installation completes, verify:
```bash
xcode-select -p
```

Should show something like:
```
/Library/Developer/CommandLineTools
```

### Step 3: Set the Path (if needed)

If Step 2 shows a different path or error, set it manually:
```bash
sudo xcode-select --switch /Library/Developer/CommandLineTools
```

### Step 4: Verify xcodebuild Works

```bash
xcodebuild -version
```

Should show Xcode version information.

### Step 5: Try Running App Again

```bash
cd /Users/essam/subtrackr
flutter run -d macos
```

## Alternative: Install Full Xcode (If Above Doesn't Work)

If you need full Xcode (for iOS development):

1. **Install Xcode from App Store** (large download, ~10GB)
2. **Open Xcode once** to accept license agreement
3. **Install additional components** when prompted
4. **Set Xcode path**:
   ```bash
   sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
   ```

## Quick Fix Summary

```bash
# Install Command Line Tools
xcode-select --install

# Wait for installation dialog, click "Install"

# After installation, verify
xcodebuild -version

# Then try running app again
cd /Users/essam/subtrackr
flutter run -d macos
```

## Why This Happens

macOS development requires Xcode Command Line Tools. These provide:
- `xcodebuild` - Build tool
- `xcrun` - Developer utilities
- Compilers and SDKs

Flutter needs these tools to build macOS/iOS apps.

## After Fix

Once Command Line Tools are installed:
- ✅ macOS desktop app will build
- ✅ iOS Simulator will work
- ✅ You can build for iOS devices

## Note

- Command Line Tools are **free** (no Apple Developer account needed)
- Installation takes 5-10 minutes
- Requires internet connection
- ~500MB download

---

**Next Step**: Run `xcode-select --install` and follow the prompts!
