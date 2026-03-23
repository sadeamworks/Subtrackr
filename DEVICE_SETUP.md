# Device Setup Guide - Running SubTrackr

## Current Situation
Flutter detected macOS desktop but the project doesn't have macOS platform support enabled. You have 3 options:

## Option 1: Enable macOS Desktop Support (Quickest) ⚡

This lets you run the app as a macOS desktop app:

```bash
cd /Users/essam/subtrackr
flutter create --platforms=macos .
```

Then run:
```bash
flutter run -d macos
```

**Pros:**
- Fastest to set up
- No emulator needed
- Good for UI testing

**Cons:**
- Not a mobile experience
- Some mobile-specific features may behave differently
- Not suitable for final testing

## Option 2: Set Up iOS Simulator (Recommended for iOS Testing) 📱

### Step 1: Open Simulator
```bash
# Option A: From command line
open -a Simulator

# Option B: From Xcode
# Xcode → Open Developer Tool → Simulator
```

### Step 2: Select a Device
In Simulator: **File → Open Simulator → iPhone 15** (or any iPhone)

### Step 3: Check Devices
```bash
flutter devices
```

You should see:
```
iPhone 15 (mobile) • <device-id> • ios • iOS 17.0
```

### Step 4: Run App
```bash
flutter run -d <device-id>
# Or just:
flutter run  # if only one device
```

**Pros:**
- Native iOS experience
- Best for iOS testing
- Fast and responsive

**Cons:**
- Requires Xcode installed
- macOS only

## Option 3: Set Up Android Emulator (For Android Testing) 🤖

### Step 1: Open Android Studio
- Launch Android Studio
- Go to **Tools → Device Manager**

### Step 2: Create Virtual Device
- Click **Create Device**
- Select a device (e.g., Pixel 7)
- Select system image (API 33 or 34 recommended)
- Finish setup

### Step 3: Start Emulator
- Click the ▶️ play button next to your device
- Wait for emulator to boot

### Step 4: Check Devices
```bash
flutter devices
```

You should see:
```
sdk gphone64 arm64 (mobile) • <device-id> • android-arm64 • Android 13
```

### Step 5: Run App
```bash
flutter run -d <device-id>
```

**Pros:**
- Native Android experience
- Best for Android testing
- Works on any OS

**Cons:**
- Requires Android Studio
- Emulator can be slow on some machines
- Uses more resources

## Option 4: Use Physical Device 📲

### For iOS:
1. Connect iPhone/iPad via USB
2. Trust computer on device
3. Enable Developer Mode (Settings → Privacy & Security)
4. Run: `flutter devices` to see device
5. Run: `flutter run`

### For Android:
1. Connect Android device via USB
2. Enable USB Debugging (Settings → Developer Options)
3. Accept debugging prompt on device
4. Run: `flutter devices` to see device
5. Run: `flutter run`

## Quick Commands Reference

```bash
# List all available devices
flutter devices

# Run on specific device
flutter run -d <device-id>

# Run on macOS desktop (after enabling)
flutter run -d macos

# Run on first available device
flutter run

# Enable macOS support
flutter create --platforms=macos .

# Enable iOS support (if missing)
flutter create --platforms=ios .

# Enable Android support (if missing)
flutter create --platforms=android .
```

## Recommended Testing Approach

1. **Quick UI Test**: Use macOS desktop (Option 1)
2. **iOS Testing**: Use iOS Simulator (Option 2)
3. **Android Testing**: Use Android Emulator (Option 3)
4. **Final Testing**: Use physical devices (Option 4)

## Troubleshooting

### "No devices found"
- Make sure emulator/simulator is running
- Check `flutter devices` output
- Restart emulator/simulator

### "iOS Simulator not found"
- Install Xcode from App Store
- Run: `xcode-select --install`
- Open Simulator from Xcode

### "Android emulator not found"
- Install Android Studio
- Set up Android SDK
- Create virtual device in Device Manager

### "macOS platform not supported"
- Run: `flutter create --platforms=macos .`
- This adds macOS desktop support

## Next Steps

1. Choose your preferred option above
2. Follow the setup steps
3. Run `flutter devices` to verify
4. Run `flutter run` to launch the app

---

**Tip**: For fastest testing, use Option 1 (macOS desktop) or Option 2 (iOS Simulator).
