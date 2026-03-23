# Quick Test Commands

## Fastest Way to Test

### 1. Install Flutter (if needed)
```bash
# macOS
brew install --cask flutter

# Verify
flutter doctor
```

### 2. Get Dependencies
```bash
cd subtrackr
flutter pub get
```

### 3. Check Devices
```bash
flutter devices
```

### 4. Run App
```bash
flutter run
```

## Quick Test Checklist (5 minutes)

1. ✅ App launches
2. ✅ Onboarding appears
3. ✅ Can add a subscription
4. ✅ Dashboard shows spending
5. ✅ Can view subscription detail
6. ✅ Calendar view works
7. ✅ Settings accessible

## Test with Sample Data

Add these subscriptions to test:

1. **Netflix** - $15.99/month, Streaming, Renews in 7 days
2. **Spotify** - $9.99/month, Music, Renews in 3 days  
3. **Adobe** - $52.99/month, Software, Annual billing
4. **Gym** - $29.99/month, Fitness, Renews in 1 day

This will test:
- Multiple categories
- Different billing cycles
- Upcoming renewals
- Spending analytics

## Troubleshooting

**No devices?**
```bash
# Android: Start emulator from Android Studio
# iOS: Open Simulator from Xcode
```

**Build errors?**
```bash
flutter clean
flutter pub get
flutter run
```

**Firebase errors?**
- App works offline without Firebase
- Add Firebase config files for full features

---

**Ready to test!** Run `flutter run` when ready.
