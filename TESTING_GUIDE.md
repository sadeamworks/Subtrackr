# SubTrackr Testing Guide

## Prerequisites

### 1. Install Flutter (if not already installed)

**macOS:**
```bash
# Using Homebrew (recommended)
brew install --cask flutter

# Or download from https://flutter.dev/docs/get-started/install/macos
```

**Verify Installation:**
```bash
flutter --version
flutter doctor
```

### 2. Install Dependencies

```bash
cd subtrackr
flutter pub get
```

This will download all required packages listed in `pubspec.yaml`.

### 3. Set Up Development Environment

**For Android:**
- Install Android Studio
- Install Android SDK (API level 21+)
- Set up Android emulator or connect physical device
- Enable USB debugging on physical device

**For iOS (macOS only):**
- Install Xcode from App Store
- Install Xcode Command Line Tools: `xcode-select --install`
- Install CocoaPods: `sudo gem install cocoapods`
- Open iOS Simulator or connect iPhone/iPad

## Running the App

### Step 1: Check Available Devices

```bash
flutter devices
```

You should see at least one device (emulator, simulator, or physical device).

### Step 2: Run the App

**Run on first available device:**
```bash
flutter run
```

**Run on specific device:**
```bash
flutter devices  # List devices
flutter run -d <device-id>
```

**Run in debug mode (with hot reload):**
```bash
flutter run --debug
```

**Run in release mode:**
```bash
flutter run --release
```

### Step 3: Hot Reload

While the app is running:
- Press `r` in terminal to hot reload
- Press `R` to hot restart
- Press `q` to quit

## Testing Checklist

### ✅ Core Functionality Tests

#### 1. Onboarding Flow
- [ ] App shows onboarding on first launch
- [ ] Can navigate through 3 onboarding screens
- [ ] "Get Started" button navigates to dashboard
- [ ] Onboarding doesn't show again after completion

#### 2. Add Subscription
- [ ] Tap "+" button opens add subscription screen
- [ ] Can enter service name
- [ ] Can select category from dropdown
- [ ] Can enter cost and select billing cycle
- [ ] Can set start date and renewal date
- [ ] Can toggle "Has Free Trial" and set trial end date
- [ ] Can enter payment method details
- [ ] Can add usage notes
- [ ] Form validation works (required fields)
- [ ] "Add" button saves subscription
- [ ] Returns to dashboard after adding

#### 3. View Dashboard
- [ ] Shows monthly spending total
- [ ] Displays pie chart with category breakdown
- [ ] Shows upcoming renewals (next 7 days)
- [ ] Lists all subscriptions
- [ ] Pull to refresh works
- [ ] Empty state shows when no subscriptions

#### 4. Edit Subscription
- [ ] Tap subscription card opens detail screen
- [ ] Edit button opens edit form
- [ ] Form is pre-populated with existing data
- [ ] Can modify all fields
- [ ] "Update" button saves changes
- [ ] Returns to detail screen after update

#### 5. Delete Subscription
- [ ] Can delete subscription (via detail screen)
- [ ] Subscription removed from list
- [ ] Dashboard updates correctly

#### 6. Calendar View
- [ ] Calendar icon opens calendar screen
- [ ] Renewal dates are marked on calendar
- [ ] Trial end dates are marked
- [ ] Tap day shows events for that day
- [ ] Events list shows correct subscriptions

#### 7. Reminders & Notifications
- [ ] Notifications permission requested
- [ ] Reminders scheduled when subscription added
- [ ] Can see reminder settings
- [ ] Notifications appear at scheduled times (test with tomorrow's date)

#### 8. Deal Suggestions
- [ ] Deal suggestions appear in detail screen
- [ ] Suggestions are relevant to subscription
- [ ] Can tap to open deal links

#### 9. Cancellation Helper
- [ ] Cancellation guide appears in detail screen
- [ ] Step-by-step instructions are clear
- [ ] "Open Website" button works
- [ ] Generic guide shows for unknown services

#### 10. Settings
- [ ] Settings screen accessible
- [ ] Can toggle notifications
- [ ] Can change currency
- [ ] Premium upgrade option visible (if not premium)
- [ ] About section shows version

#### 11. Premium Features
- [ ] Premium screen shows features
- [ ] Monthly and annual pricing displayed
- [ ] Can attempt purchase (will fail in test, but UI should work)
- [ ] Free tier limit enforced (try adding 11th subscription)

### ✅ Edge Cases & Error Handling

#### 12. Offline Mode
- [ ] App works without internet connection
- [ ] Can add/edit subscriptions offline
- [ ] Data persists after app restart
- [ ] Sync works when back online (premium)

#### 13. Empty States
- [ ] Empty state shows when no subscriptions
- [ ] Empty state shows when no upcoming renewals
- [ ] Empty state has helpful message and action button

#### 14. Form Validation
- [ ] Required fields show error if empty
- [ ] Invalid cost shows error
- [ ] Date validation works
- [ ] Error messages are clear

#### 15. Free Tier Limit
- [ ] Can add up to 10 subscriptions (free)
- [ ] 11th subscription shows upgrade prompt
- [ ] Upgrade prompt has working link to premium screen

### ✅ UI/UX Tests

#### 16. Dark Mode
- [ ] App respects system theme
- [ ] Dark mode looks good
- [ ] All screens work in dark mode
- [ ] Text is readable in both modes

#### 17. Navigation
- [ ] Back button works correctly
- [ ] Navigation flows are intuitive
- [ ] No broken navigation paths

#### 18. Responsiveness
- [ ] App works on different screen sizes
- [ ] Text doesn't overflow
- [ ] Buttons are tappable
- [ ] Lists scroll smoothly

#### 19. Performance
- [ ] App starts quickly (< 2 seconds)
- [ ] Smooth scrolling
- [ ] No lag when adding subscriptions
- [ ] Charts render quickly

### ✅ Platform-Specific Tests

#### 20. Android
- [ ] Material Design elements
- [ ] Back button works
- [ ] Notifications work
- [ ] App builds successfully

#### 21. iOS
- [ ] Cupertino design elements
- [ ] Swipe gestures work
- [ ] Notifications work
- [ ] App builds successfully

## Quick Test Scenarios

### Scenario 1: First-Time User
1. Install and launch app
2. Complete onboarding
3. Add first subscription (Netflix, $15.99/month)
4. View dashboard
5. Check calendar
6. View subscription detail

### Scenario 2: Power User
1. Add 5+ subscriptions
2. Mix of monthly and annual
3. Some with trials
4. View spending analytics
5. Check upcoming renewals
6. Use cancellation helper

### Scenario 3: Free Tier User
1. Add 10 subscriptions
2. Try to add 11th (should prompt for premium)
3. View premium screen
4. Continue using free tier

## Testing Notifications

To test notifications quickly:

1. Add a subscription with renewal date set to tomorrow
2. Set system time forward (or wait)
3. Check that notification appears
4. Tap notification to open app

**Note:** For immediate testing, you can temporarily modify the notification scheduling code to use minutes instead of days.

## Common Issues & Solutions

### Issue: "Flutter not found"
**Solution:** Add Flutter to PATH or use full path to Flutter binary

### Issue: "No devices found"
**Solution:** 
- Start Android emulator or iOS simulator
- Or connect physical device with USB debugging enabled

### Issue: "Gradle build failed"
**Solution:**
- Run `flutter clean`
- Run `flutter pub get`
- Check `android/local.properties` has correct paths

### Issue: "Firebase not initialized"
**Solution:** 
- App works offline, but for full features:
- Add `google-services.json` (Android)
- Add `GoogleService-Info.plist` (iOS)

### Issue: "Dependencies not found"
**Solution:**
```bash
flutter clean
flutter pub get
```

## Performance Testing

### Measure App Startup
```bash
flutter run --profile
# Check startup time in logs
```

### Check Memory Usage
- Use Android Studio Profiler
- Or Xcode Instruments for iOS

## Automated Testing (Future)

The project structure supports:
- Unit tests (in `test/` directory)
- Widget tests
- Integration tests

To run tests:
```bash
flutter test
```

## Reporting Issues

When testing, note:
- Device/OS version
- Flutter version
- Steps to reproduce
- Expected vs actual behavior
- Screenshots if possible

## Next Steps After Testing

1. Fix any bugs found
2. Improve UI based on testing
3. Add missing test cases
4. Prepare for beta testing
5. Submit to app stores

---

**Happy Testing!** 🧪📱
