# Release Notes - SubTrackr v1.1.0

## Features & Improvements

### ✨ Modernized Dashboard
- **New Typography**: Switched to **Inter** font for a cleaner, more legible user experience.
- **Micro-Animations**: Added smooth entrance animations and scaling effects for a more "alive" and premium feel.
- **Improved Visuals**: Refined the spending overview card with modern gradients and Material 3 design principles.

### ⚙️ Performance & Architecture
- **Optimized State Management**: Introduced a new `DashboardProvider` using Riverpod to centralize spending and renewal logic.
- **Faster Loading**: Data fetching is now performed in parallel, reducing the time to see insights on the dashboard.
- **Better Reliability**: Improved error handling and empty states for a smoother user flow under all conditions.

## Deployment Notes
- **Dependencies**: New dependencies `google_fonts` and `flutter_animate` added to `pubspec.yaml`.
- **Firebase**: Ensure your Firebase configuration (`google-services.json` and `GoogleService-Info.plist`) is up to date.
- **In-App Purchases**: Premium flow remains unchanged, but visual calls-to-action on the dashboard have been polished.

---
*For technical details, see the [walkthrough.md](file:///Users/essam/.gemini/antigravity/brain/a8b4a201-9548-409b-9571-7cdd92cb0f5b/walkthrough.md)*
