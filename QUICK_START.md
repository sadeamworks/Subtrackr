# SubTrackr Quick Start Guide

## 🚀 Get Started in 5 Minutes

### Step 1: Install Dependencies
```bash
cd subtrackr
flutter pub get
```

### Step 2: Configure Firebase (Required for full functionality)

#### Option A: Using FlutterFire CLI (Recommended)
```bash
# Install FlutterFire CLI
dart pub global activate flutterfire_cli

# Configure Firebase
flutterfire configure
```

#### Option B: Manual Setup
1. Create a Firebase project at [console.firebase.google.com](https://console.firebase.google.com)
2. Add Android app:
   - Package name: `com.subtrackr.app`
   - Download `google-services.json` → Place in `android/app/`
3. Add iOS app:
   - Bundle ID: `com.subtrackr.app`
   - Download `GoogleService-Info.plist` → Place in `ios/Runner/`

### Step 3: Run the App
```bash
# For Android
flutter run

# For iOS (macOS only)
flutter run -d ios
```

## 📱 First Time Setup

1. **Onboarding**: Complete the 3-screen onboarding flow
2. **Add Your First Subscription**: Tap the "+" button
3. **Set Reminders**: Notifications will be scheduled automatically
4. **View Dashboard**: See your spending overview

## 🎯 Key Features to Try

### Core Features
- ✅ **Add Subscription**: Service name, cost, billing cycle, renewal date
- ✅ **View Dashboard**: Monthly spending, category breakdown, upcoming renewals
- ✅ **Calendar View**: See all renewals in calendar format
- ✅ **Reminders**: Automatic notifications before renewals (7, 3, 1 days)
- ✅ **Deal Suggestions**: Get recommendations for alternatives
- ✅ **Cancellation Helper**: Step-by-step guides to cancel subscriptions

### Premium Features
- 💎 **Unlimited Subscriptions**: Free tier allows 10, Premium = unlimited
- 💎 **Cloud Sync**: Sync across all your devices
- 💎 **Advanced Analytics**: Detailed spending insights
- 💎 **Ad-Free**: No interruptions

## 🔧 Troubleshooting

### "Firebase not initialized" warning
- **Solution**: Add Firebase configuration files (see Step 2)
- **Note**: App works offline, but cloud sync requires Firebase

### Notifications not working
- **Android**: Check app notification permissions in Settings
- **iOS**: Ensure notifications are enabled in device Settings

### Build errors
```bash
flutter clean
flutter pub get
flutter run
```

## 📊 Testing Checklist

- [ ] Add a subscription
- [ ] Edit a subscription
- [ ] Delete a subscription
- [ ] View dashboard spending
- [ ] Check calendar view
- [ ] Test offline mode (airplane mode)
- [ ] Verify notifications (set renewal date to tomorrow)
- [ ] View deal suggestions
- [ ] Try cancellation helper
- [ ] Test free tier limit (add 11th subscription)
- [ ] Explore premium upgrade screen

## 🎨 App Structure

```
Main Screens:
├── Onboarding (first launch)
├── Dashboard (home)
├── Add/Edit Subscription
├── Subscription Detail
├── Calendar
├── Settings
└── Premium Upgrade
```

## 💡 Tips

1. **Offline Mode**: App works without internet - data stored locally
2. **Free Tier**: Track up to 10 subscriptions for free
3. **Reminders**: Set renewal dates accurately for best reminder experience
4. **Categories**: Use categories to organize and analyze spending
5. **Trial Tracking**: Enable "Has Free Trial" to get trial end reminders

## 📚 Next Steps

- Read `SETUP.md` for detailed setup instructions
- Read `IMPLEMENTATION_SUMMARY.md` for feature details
- Check `PROJECT_STATUS.md` for current status

## 🆘 Need Help?

- Check the documentation files in the project root
- Review code comments in `lib/` directory
- Firebase issues: Check Firebase Console configuration

---

**Ready to track your subscriptions!** 🎉
