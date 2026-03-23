# CLAUDE.md

This file provides guidance to Claude Code (claude.ai/code) when working with code in this repository.

## Project Overview

SubTrackr is a Flutter mobile app for managing subscriptions — tracking costs, renewal dates, trial expiries, and spending analytics. It supports offline-first local storage (Hive) with optional Firebase cloud sync for premium users.

## Common Commands

```bash
flutter pub get              # Install dependencies
flutter run                  # Run on connected device/simulator
flutter test                 # Run all tests
flutter test test/widget_test.dart  # Run a single test file
flutter analyze              # Run static analysis (uses analysis_options.yaml)
dart run build_runner build  # Generate Hive adapters and other codegen
```

Firebase is optional — the app gracefully falls back to offline-only mode if Firebase isn't configured.

## Architecture

Clean Architecture with three layers, all under `lib/`:

- **`domain/`** — Entities (`Subscription`, `Category`, `PaymentMethod`, `Reminder`), repository interfaces, and use cases (`AddSubscription`, `GetSubscriptions`, `UpdateSubscription`, `DeleteSubscription`). Pure Dart, no Flutter/framework imports.
- **`data/`** — Repository implementations, data sources (local via Hive, remote via Firestore), service classes (auth, notifications, deals, cancellation helper, premium, analytics), and the `SubscriptionModel` for serialization.
- **`presentation/`** — Screens, widgets, and Riverpod providers. State management uses `flutter_riverpod` with `AsyncNotifier` pattern.

### Dependency Injection

`get_it` is the service locator, configured in `core/di/service_locator.dart`. All services, data sources, repositories, and use cases are registered there as lazy singletons. Riverpod providers access use cases via `getIt<T>()`.

### Offline-First Data Flow

`SubscriptionRepositoryImpl` always reads/writes local (Hive) first. Remote sync (Firestore) only happens for premium users and silently fails without disrupting the local operation.

### State Management

Riverpod `AsyncNotifierProvider` in `presentation/providers/`. The `SubscriptionNotifier` wraps domain use cases and exposes `AsyncValue<List<Subscription>>` to the UI.

## Lint Rules

Configured in `analysis_options.yaml` extending `flutter_lints`. Key rules: `prefer_const_constructors`, `prefer_single_quotes`, `avoid_print`, `always_declare_return_types`.

## Notes

- The existing widget test (`test/widget_test.dart`) is a default Flutter counter template and doesn't match the actual app — expect it to fail.
- No `firebase_options.dart` exists yet; Firebase init is wrapped in try/catch.
- Hive codegen (`hive_generator` + `build_runner`) is in dev_dependencies but the model currently uses manual JSON serialization.
