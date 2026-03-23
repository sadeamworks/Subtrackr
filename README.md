# SubTrackr

A mobile app designed to help users manage their subscriptions efficiently, addressing common pain points like forgetting trial expiries, unexpected renewals, tracking tied payment methods, and discovering better deals.

## Features

- **Subscription Tracking**: Add, edit, and delete subscriptions with full details
- **Smart Reminders**: Automated notifications for trial expiries and renewals
- **Spending Analytics**: Dashboard with category breakdowns and spending trends
- **Deal Suggestions**: Recommendations for better subscription alternatives
- **Cancellation Helper**: Step-by-step guides to cancel subscriptions easily
- **Offline-First**: Works without internet, syncs when online (premium)

## Tech Stack

- **Frontend**: Flutter 3.x
- **Backend**: Firebase (Auth, Firestore, Cloud Messaging, Analytics)
- **Local Storage**: Hive
- **State Management**: Provider/Riverpod

## Getting Started

1. Install Flutter dependencies:
```bash
flutter pub get
```

2. Set up Firebase:
   - Create a Firebase project
   - Add iOS and Android apps
   - Download configuration files:
     - `ios/Runner/GoogleService-Info.plist`
     - `android/app/google-services.json`

3. Run the app:
```bash
flutter run
```

## Project Structure

```
lib/
├── core/              # Shared utilities, constants, themes
├── data/              # Data layer (repositories, data sources)
├── domain/            # Business logic (entities, use cases)
├── presentation/      # UI layer (screens, widgets, providers)
└── main.dart
```

## License

Copyright (c) 2024 SubTrackr
