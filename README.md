<div align="center">

# Naqsh · نقش الابتكار

**A content & engagement platform that lets an organization broadcast posts, advertisements, and polls to its members — delivered through a React web app and a native Flutter mobile app over a shared REST API.**

[![React](https://img.shields.io/badge/React-18-61DAFB?logo=react&logoColor=white)](https://react.dev/)
[![Vite](https://img.shields.io/badge/Vite-5-646CFF?logo=vite&logoColor=white)](https://vitejs.dev/)
[![Tailwind CSS](https://img.shields.io/badge/Tailwind_CSS-3-06B6D4?logo=tailwindcss&logoColor=white)](https://tailwindcss.com/)
[![Flutter](https://img.shields.io/badge/Flutter-3.9+-02569B?logo=flutter&logoColor=white)](https://flutter.dev/)
[![Dart](https://img.shields.io/badge/Dart-3-0175C2?logo=dart&logoColor=white)](https://dart.dev/)
[![Firebase](https://img.shields.io/badge/Firebase-Messaging-FFCA28?logo=firebase&logoColor=black)](https://firebase.google.com/products/cloud-messaging)
[![License: MIT](https://img.shields.io/badge/License-MIT-yellow.svg)](LICENSE)

[**Live demo →**](https://naqshalibtikar.com)

</div>

---

## Overview

**Naqsh** ("نقش الابتكار", *Naqsh AlIbtikar*) is an Arabic-first, right-to-left platform used by an organization to publish content to its community and to grow membership. Members can read posts and announcements, view advertisements, vote in polls, receive push notifications, and submit "Join Us" membership requests.

This repository is a **monorepo containing the two client applications**:

| Folder | App | Stack |
| --- | --- | --- |
| [`web/`](web) | Responsive web client | React 18 + Vite + Tailwind CSS |
| [`mobile/`](mobile) | Native Android & iOS client | Flutter (Dart) + BLoC |

Both clients talk to the same **REST API** (a Django/DRF-style backend hosted separately — not included in this repo) and share the same feature set, so a user gets a consistent experience whether they are on the web or on their phone.

## Features

- 🔐 **Authentication** — login, registration, email verification, and password reset (request code → verify code → set new password)
- 📰 **Posts feed** — paginated feed with rich post detail pages and unread tracking
- 📊 **Polls** — view active polls and vote
- 📢 **Advertisements** — featured "gold advert" banner served from the backend
- 🔔 **Push notifications** — Firebase Cloud Messaging + local notifications, with per-user notification preferences *(mobile)*
- 🔗 **Deep linking** — open a specific post from a notification or a shared link (`naqsh://post/...` and `https://naqshalibtikar.com/...`)
- ↗️ **Sharing** — share posts to other apps
- 🙋 **Join Us** — membership request form with full client-side validation
- 🌐 **Arabic / RTL first** — Cairo typography and a fully right-to-left interface

## Architecture

```
        ┌──────────────────┐          ┌────────────────────┐
        │    Web client    │          │   Mobile client    │
        │  React + Vite    │          │      Flutter       │
        │  (Tailwind, SPA) │          │   (BLoC, native)   │
        └────────┬─────────┘          └─────────┬──────────┘
                 │                               │
                 │      HTTPS · JSON · REST      │
                 └───────────────┬───────────────┘
                                 ▼
                  ┌────────────────────────────────┐
                  │      Naqsh REST API (external)  │
                  │  accounts · posts · polls ·     │
                  │  core · notifications           │
                  └───────────────┬─────────────────┘
                                  │  device tokens / pushes
                                  ▼
                  ┌────────────────────────────────┐
                  │   Firebase Cloud Messaging      │
                  └────────────────────────────────┘
```

**Layers**

- **Web** follows a simple, layered SPA structure: `pages/` (routed screens) → `components/` (reusable UI) → `services/` (Axios API clients) → `context/` (auth state). A single Axios instance ([`web/src/services/api.js`](web/src/services/api.js)) injects the bearer token and centralizes 401 handling.
- **Mobile** follows a clean, layered architecture: `presentation/` (screens, widgets, themes) → `domain/` (BLoC state management, services, models) → `data/` (environment config & secure token storage). State is managed with `flutter_bloc`; the auth token lives in `flutter_secure_storage`.
- **Backend** is a separate REST service. The clients are configured to point at the production API by default and require no backend setup to run against it.

## Tech stack

| Area | Web (`web/`) | Mobile (`mobile/`) |
| --- | --- | --- |
| Language | JavaScript (ES modules) | Dart |
| Framework | React 18 | Flutter 3.9+ |
| Build tool | Vite 5 | Flutter SDK / Gradle / CocoaPods |
| Styling | Tailwind CSS, Cairo font | Material 3, google_fonts |
| Routing | React Router 6 | Custom navigator + deep links (`app_links`) |
| State | React Context | `flutter_bloc` |
| HTTP | Axios | `http` |
| Storage | `localStorage` | `flutter_secure_storage` |
| Notifications | — | `firebase_messaging`, `flutter_local_notifications` |
| Icons | `lucide-react` | `cupertino_icons` |

## Project structure

```
naqsh/
├── web/                     # React + Vite web client
│   ├── src/
│   │   ├── pages/           # Routed screens (Home, Login, Posts, About, …)
│   │   ├── components/      # Reusable UI (PostWidget, AppDrawer, modals, …)
│   │   ├── services/        # Axios API clients (api, posts, user, ads)
│   │   ├── context/         # AuthContext
│   │   └── utils/           # Date formatting & validators
│   ├── public/              # Static assets (logos, images)
│   ├── .env.example         # Documented environment variables
│   └── package.json
│
├── mobile/                  # Flutter mobile client (Android & iOS)
│   ├── lib/
│   │   ├── presentation/    # Screens, widgets, components, themes
│   │   ├── domain/          # BLoC, services, response models
│   │   ├── data/            # Environment config & secure storage
│   │   └── main.dart        # Entry point, FCM & deep-link wiring
│   ├── android/ · ios/      # Native projects (+ *.example config templates)
│   ├── assets/              # App icons & images
│   └── pubspec.yaml
│
├── LICENSE
└── README.md                # You are here
```

## Getting started

### Prerequisites

- **Web:** [Node.js](https://nodejs.org/) 18+ and npm
- **Mobile:** [Flutter](https://docs.flutter.dev/get-started/install) 3.9+ (Dart 3), plus Android Studio / Xcode for device builds
- A [Firebase](https://firebase.google.com/) project *(mobile only — required for push notifications)*

> Both clients default to the live production API, so you can run either one with **zero backend setup**.

### Web

```bash
cd web
npm install
cp .env.example .env      # optional — defaults work out of the box
npm run dev               # starts Vite on http://localhost:3000
```

Build for production:

```bash
npm run build             # outputs to web/dist
npm run preview           # preview the production build
```

### Mobile

```bash
cd mobile
flutter pub get

# Add your Firebase config files (templates are committed):
#   android/app/google-services.json      (from android/app/google-services.json.example)
#   ios/Runner/GoogleService-Info.plist    (from ios/Runner/GoogleService-Info.plist.example)

flutter run                               # run on a connected device / emulator
```

Override the backend without touching source:

```bash
flutter run --dart-define=API_BASE_URL=https://your-backend.example.com
flutter run --dart-define=USE_DEV_SERVER=true
```

For a signed release build, copy `android/key.properties.example` → `android/key.properties` and provide your keystore (see [`mobile/README.md`](mobile/README.md)). Without it, builds fall back to debug signing automatically.

## API reference

All endpoints are served by the external REST API under the configured base URL (default `https://backend.naqshalibtikar.com`). Protected endpoints expect an `Authorization: Bearer <token>` header.

| Method | Endpoint | Purpose |
| --- | --- | --- |
| `POST` | `/accounts/login/` | Log in → `{ user, access }` |
| `POST` | `/accounts/register/` | Register a new account |
| `POST` | `/accounts/verify-email/` | Verify email with a code |
| `POST` | `/accounts/resend-verification/` | Resend the verification code |
| `POST` | `/accounts/forgot-password/` | Request a password-reset code |
| `POST` | `/accounts/reset-password/` | Reset password with `{ code, new_password }` |
| `GET`  | `/posts/` | Posts feed |
| `GET`  | `/posts/unread-count/` | Unread posts count |
| `GET`  | `/api/posts/polls/` | Active polls |
| `GET`  | `/core/gold-advert/` | Featured advertisement |
| `POST` | `/core/join-request/` | Submit a membership ("Join Us") request |
| `POST` | `/api/notifications/devices/register/` | Register an FCM device token |
| `GET`  | `/api/notifications/` | List notifications |
| `POST` | `/api/notifications/mark-read/` | Mark notifications as read |
| `GET`/`PUT` | `/api/notifications/settings/` | Read / update notification preferences |

## Security notes

- **No secrets in the repo.** API base URLs are read from environment variables (`.env` for web, `--dart-define` for mobile) with safe public defaults. Real `.env` files, Android keystores (`*.jks`, `key.properties`), and Firebase config files are git-ignored; committed `*.example` templates document their shape.
- **Firebase config files are not committed.** `google-services.json` / `GoogleService-Info.plist` are environment-specific — bring your own from the Firebase console.
- **Token handling.** The web client stores its bearer token in `localStorage` and clears it on `401`; the mobile client stores it in the platform secure storage (Keychain / Keystore).
- **Signing keys never ship.** The upload keystore and its passwords stay on the developer's machine; release builds degrade to debug signing when no keystore is present.

## Roadmap

- [ ] Centralize the REST contract in a shared, typed API client / OpenAPI spec
- [ ] Offline caching for the posts feed
- [ ] Web push notifications to reach parity with mobile
- [ ] English locale alongside Arabic (full i18n)
- [ ] Automated tests + CI (GitHub Actions) for both clients
- [ ] In-app polls results visualization

## Author

**Saeed Alskaf**
- GitHub: [@saeedskaf](https://github.com/saeedskaf)

## License

Released under the [MIT License](LICENSE).
