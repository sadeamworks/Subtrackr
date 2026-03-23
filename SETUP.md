# SubTrackr Setup Guide

## Prerequisites

1. **Flutter SDK**: Install Flutter 3.0 or higher
   - Check installation: `flutter doctor`
   - Ensure Android Studio / Xcode is configured

2. **Firebase Account**: Create a Firebase project
   - Go to [Firebase Console](https://console.firebase.google.com)
   - Create a new project
   - Enable Authentication (Email/Password)
   - Enable Firestore Database
   - Enable Cloud Messaging
   - Enable Analytics

## Setup Steps

### 1. Install Dependencies

```bash
cd subtrackr
flutter pub get
```

### 2. Firebase Configuration

#### Android Setup:
1. In Firebase Console, add an Android app
2. Package name: `com.subtrackr.app`
3. Download `google-services.json`
4. Place it in `android/app/google-services.json`

#### iOS Setup:
1. In Firebase Console, add an iOS app
2. Bundle ID: `com.subtrackr.app` (or your custom bundle ID)
3. Download `GoogleService-Info.plist`
4. Place it in `ios/Runner/GoogleService-Info.plist`

### 3. Generate Firebase Options (Optional)

If using `firebase_core` with auto-configuration:
```bash
flutter pub global activate flutterfire_cli
flutterfire configure
```

### 4. Run the App

```bash
# For Android
flutter run

# For iOS (macOS only)
flutter run -d ios
```

## Project Structure

```
lib/
├── core/                    # Core utilities, constants, themes
│   ├── constants/          # App constants
│   ├── di/                 # Dependency injection
│   ├── theme/              # App themes
│   └── utils/              # Utility functions
├── data/                   # Data layer
│   ├── datasources/        # Local & remote data sources
│   ├── models/             # Data models
│   ├── repositories/       # Repository implementations
│   └── services/           # Business services
├── domain/                 # Domain layer (business logic)
│   ├── entities/           # Domain entities
│   ├── repositories/       # Repository interfaces
│   └── usecases/           # Use cases
└── presentation/           # UI layer
    ├── providers/          # State management
    ├── screens/            # App screens
    └── widgets/            # Reusable widgets
```

## Features Implemented

✅ **Core Features:**
- Subscription CRUD operations
- Offline-first storage (Hive)
- Cloud sync (Premium)
- Smart reminders & notifications
- Spending analytics & charts
- Calendar view
- Deal suggestions
- Cancellation helper

✅ **Premium Features:**
- Unlimited subscriptions
- Cloud sync across devices
- Ad-free experience
- Advanced analytics

✅ **Additional:**
- Onboarding flow
- Settings & preferences
- Dark mode support
- Multi-currency support
- Firebase Analytics integration

## Testing

Run tests:
```bash
flutter test
```

## Building for Production

### Android
```bash
flutter build apk --release
# or
flutter build appbundle --release
```

### iOS
```bash
flutter build ios --release
```

## Troubleshooting

### Firebase not initialized
- Ensure `google-services.json` (Android) and `GoogleService-Info.plist` (iOS) are in place
- Check Firebase project configuration
- Verify package name / bundle ID matches Firebase project

### Build errors
- Run `flutter clean`
- Run `flutter pub get`
- Check Flutter version: `flutter --version`

### Notification permissions
- Android: Automatically requested
- iOS: Requires manual permission request in Info.plist

## Next Steps

1. Configure Firebase project
2. Set up in-app purchases (App Store Connect / Google Play Console)
3. Configure AdMob (if using ads)
4. Test on physical devices
5. Submit to app stores

## License

Copyright (c) 2024 SubTrackr
