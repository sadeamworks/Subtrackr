# Quick Fix: xcodebuild Error

## The Error
```
xcrun: error: unable to find utility "xcodebuild"
```

## The Fix (2 steps)

### 1. Install Command Line Tools
```bash
xcode-select --install
```

**What happens:**
- Dialog box appears
- Click "Install"
- Wait 5-10 minutes
- Installation completes automatically

### 2. Run App Again
```bash
cd /Users/essam/subtrackr
flutter run -d macos
```

## That's It! ✅

After Step 1 completes, the app should run.

## If Dialog Doesn't Appear

Try:
```bash
# Check current status
xcode-select -p

# If error, install manually
sudo xcode-select --reset
xcode-select --install
```

## Verification

After installation:
```bash
xcodebuild -version
```

Should show version info (not an error).

---

**Run `xcode-select --install` now!**
