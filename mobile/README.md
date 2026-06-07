# Naqsh — Mobile Client

The native Android & iOS client for **Naqsh**, built with Flutter and the BLoC pattern. It consumes the shared Naqsh REST API and adds Firebase push notifications and deep linking. See the [root README](../README.md) for the full project overview.

## Features

- Authentication (login, registration, email verification, password reset)
- Posts feed with detail view and unread tracking
- Polls and voting
- Advertisements (gold advert banner)
- Push notifications via Firebase Cloud Messaging + local notifications
- Per-user notification preferences
- Deep linking (`naqsh://post/...` and `https://naqshalibtikar.com/...`)
- Share posts and submit "Join Us" membership requests

## Tech stack

- **Flutter** (Dart 3, SDK `^3.9.2`)
- **State management:** `flutter_bloc`
- **Networking:** `http`
- **Push:** `firebase_core`, `firebase_messaging`, `flutter_local_notifications`
- **Secure storage:** `flutter_secure_storage`
- **Deep links:** `app_links`
- **UI:** Material 3, `google_fonts`, `shimmer`

## Getting started

### Prerequisites

- Flutter SDK 3.9+ (Dart 3)
- Android Studio / Xcode
- A Firebase project (for push notifications)

### Run

```bash
flutter pub get

# Provide your Firebase config (templates are committed in the repo):
cp android/app/google-services.json.example android/app/google-services.json
cp ios/Runner/GoogleService-Info.plist.example ios/Runner/GoogleService-Info.plist
# …then replace the placeholder values with your real Firebase project's files.

flutter run
```

## Configuration

The API base URL and server selection are read from compile-time environment
variables in [`lib/data/env/environment.dart`](lib/data/env/environment.dart),
with safe defaults so the app runs unconfigured.

| Variable | Default | Description |
| --- | --- | --- |
| `API_BASE_URL` | `https://backend.naqshalibtikar.com` | Production API base URL |
| `DEV_API_BASE_URL` | `https://dev-backend.naqshalibtikar.com` | Dev API base URL |
| `USE_DEV_SERVER` | `false` | Use the dev base URL instead of production |

Override at run/build time with `--dart-define`:

```bash
flutter run --dart-define=API_BASE_URL=https://your-backend.example.com
flutter run --dart-define=USE_DEV_SERVER=true
```

## Release signing (Android)

Release signing is optional — without it, builds fall back to **debug signing** automatically.

To produce a signed release:

```bash
# 1. Create an upload keystore
keytool -genkey -v -keystore android/upload-keystore.jks \
  -keyalg RSA -keysize 2048 -validity 10000 -alias upload

# 2. Configure credentials
cp android/key.properties.example android/key.properties
#    …then edit android/key.properties with your store/key passwords

# 3. Build
flutter build apk --release       # or: flutter build appbundle --release
```

> `android/key.properties` and `*.jks` keystores are git-ignored and must never be committed.

## Project structure

```
lib/
├── data/              # Environment config & secure storage
├── domain/
│   ├── bloc/          # BLoC state (user, posts, polls, ads, notifications)
│   ├── models/        # Response models
│   └── services/      # API services & deep linking
├── presentation/
│   ├── components/    # Reusable UI components
│   ├── helpers/       # Dialogs, validation, utilities
│   ├── screens/       # App screens (home, login, posts, intro)
│   └── themes/        # Colors & themes
└── main.dart          # Entry point — FCM, notifications, deep-link wiring
```
