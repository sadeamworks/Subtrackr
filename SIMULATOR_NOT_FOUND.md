# Simulator Not Found - Solutions

## The Problem
```
Unable to find application named 'Simulator'
```

This means Xcode is not installed on your Mac.

## Solution Options

### ✅ Option 1: Install Xcode (For iOS Simulator)

**Step 1: Install Xcode**
1. Open **App Store**
2. Search for **"Xcode"**
3. Click **"Get"** or **"Install"**
4. Wait for download (10-15GB, 30-60 minutes)

**Step 2: Open Simulator**
After Xcode installs:
```bash
open -a Simulator
```

Or from Xcode:
- Xcode → Open Developer Tool → Simulator

**Step 3: Run App**
```bash
cd /Users/essam/subtrackr
flutter run
```

### ✅ Option 2: Use Android Emulator (No Xcode Needed)

If you have Android Studio installed:

**Step 1: Open Android Studio**
- Launch Android Studio

**Step 2: Open Device Manager**
- **Tools → Device Manager**

**Step 3: Create/Start Emulator**
- Click **"Create Device"** (if none exist)
- Select a device (e.g., Pixel 7)
- Select system image (API 33 or 34)
- Click **"Finish"**
- Click **▶️ Play** button to start emulator

**Step 4: Run App**
```bash
cd /Users/essam/subtrackr
flutter run
```

### ✅ Option 3: Use Physical Device

#### For iOS (iPhone/iPad):
1. Connect device via USB
2. Trust computer on device
3. Enable Developer Mode:
   - Settings → Privacy & Security → Developer Mode
4. Run: `flutter run`

#### For Android:
1. Connect device via USB
2. Enable USB Debugging:
   - Settings → About Phone → Tap "Build Number" 7 times
   - Settings → Developer Options → Enable USB Debugging
3. Run: `flutter run`

### ✅ Option 4: Install Xcode Command Line Tools Only (Limited)

Command Line Tools are already installed, but they don't include Simulator.

For Simulator, you need full Xcode.

## Quick Decision Guide

**Want iOS testing?** → Install Xcode (Option 1)
**Want Android testing?** → Use Android Studio (Option 2)
**Have a phone?** → Use physical device (Option 3)
**Just want to see it work?** → Android Emulator is fastest

## Recommended: Android Emulator

If you have Android Studio, this is the fastest path:

1. Open Android Studio
2. **Tools → Device Manager**
3. Start an emulator
4. Run `flutter run`

No Xcode installation needed!

## Check What You Have

```bash
# Check for Android Studio
ls -la /Applications/ | grep -i android

# Check for Xcode
ls -la /Applications/ | grep -i xcode

# Check Flutter devices
flutter devices
```

## Next Steps

1. **If you have Android Studio**: Use Option 2 (Android Emulator)
2. **If you want iOS**: Install Xcode (Option 1)
3. **If you have a phone**: Use Option 3 (Physical Device)

---

**Fastest path**: Use Android Emulator if you have Android Studio installed!
