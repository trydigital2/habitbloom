# HabitBloom

[![Flutter CI](https://github.com/trydigital2/habitbloom/actions/workflows/flutter.yml/badge.svg)](https://github.com/trydigital2/habitbloom/actions/workflows/flutter.yml)

HabitBloom is a polished Flutter habit tracker designed to turn small daily actions into lasting routines. It combines streak-aware tracking, gentle reminders, progress analytics, achievements, and a calm green-and-white interface.

**Version:** 1.0.0

**Stack:** Flutter 3.41+ / Dart 3.11+

**Repository:** git@github.com:trydigital2/habitbloom.git

---

## Features

- **Habit management** — create, edit, pause, resume, and delete habits with categories, icons, colors, goals, and schedules.
- **Flexible scheduling** — daily, weekly, or custom weekday routines with streak-aware logic that respects rest days.
- **Daily dashboard** — personalized greeting, progress ring, today's habits, one-tap completion, and rotating motivational quotes.
- **History and streaks** — 30-day activity heatmaps, recent completion history, undo actions, current streak, longest streak, and completion rate.
- **Insights and charts** — weekly and monthly completion trends plus daily completion bars powered by `fl_chart`.
- **Achievements** — unlock milestones for first habits, first completions, streaks, perfect weeks, consistency, and full gardens.
- **Notifications** — local scheduled reminders, test notifications, and Firebase Cloud Messaging support when cloud mode is enabled.
- **Authentication** — email/password, Google Sign-In, password reset, onboarding flow, and secure per-user data scopes.
- **Hybrid data mode** — fully functional local mode out of the box, with optional Firebase/Firestore sync behind a single flag.
- **Profile and settings** — editable display name and photo, light/dark/system themes, reminder preferences, privacy information, and account deletion.
- **Premium UI** — Material 3 theming, soft green palette, custom cards, loading/error/empty states, snackbars, and responsive layouts.

---

## Tech Stack

| Layer | Technologies |
| --- | --- |
| UI | Flutter, Material 3, Custom widgets |
| State | Riverpod `StateNotifierProvider`, `StreamProvider`, `Provider` |
| Navigation | GoRouter with shell routing and auth redirects |
| Charts | `fl_chart` |
| Local storage | `shared_preferences` |
| Cloud | Firebase Auth, Cloud Firestore, Firebase Storage, FCM |
| Notifications | `flutter_local_notifications`, `timezone` |
| Utilities | `intl`, `uuid`, `crypto`, `image_picker`, `path_provider` |
| Tests | `flutter_test` |

---

## Getting Started

### Prerequisites

- Flutter SDK 3.41.6 or newer
- Dart SDK 3.11.4 or newer
- Android Studio / Xcode or your preferred Flutter editor
- Java 17 for Android builds

### Clone and run

```bash
git clone git@github.com:trydigital2/habitbloom.git
cd habitbloom
flutter pub get
flutter run
```

The app starts in **local mode**, so no Firebase project is required to explore the complete feature set.

---

## Firebase Setup (Optional)

Cloud sync is disabled by default:

```dart
// lib/core/config/app_config.dart
static const bool useFirebase = false;
```

To enable Firebase:

1. Install or update the Firebase CLI.
2. Run `flutterfire configure` from the project root.
3. Add the generated platform config files:
   - Android: `android/app/google-services.json`
   - iOS: `ios/Runner/GoogleService-Info.plist`
4. Replace placeholder values in `lib/firebase_options.dart` with the generated ones.
5. Set `AppConfig.useFirebase` to `true`.
6. Deploy the included security rules:
   - `firestore.rules`
   - `storage.rules`
7. Configure Google Sign-In and email/password providers in the Firebase console.

All data access is scoped to the signed-in user through Firestore and Storage rules.

---

## Project Structure

```text
lib/
├── app.dart                    # MaterialApp.router and theme wiring
├── main.dart                   # App bootstrap and service initialization
├── firebase_options.dart       # Firebase platform options
├── core/
│   ├── config/                 # AppConfig and runtime flags
│   ├── constants/              # Colors, spacing, strings, habit catalog
│   ├── errors/                 # Typed app exceptions
│   ├── router/                 # GoRouter routes and redirects
│   ├── theme/                  # Light and dark themes
│   └── utils/                  # Dates, validators, IDs, streaks
├── data/
│   ├── models/                 # User, habit, log, achievement, statistics
│   ├── repositories/           # Repository layer for data access
│   └── services/               # Auth, Firestore, local storage, notifications, stats
├── features/
│   ├── auth/                   # Splash, onboarding, login, register, reset flows
│   ├── home/                   # Dashboard
│   ├── habits/                 # List, form, detail, tracking
│   ├── statistics/             # Charts and insights
│   ├── achievements/           # Achievement gallery
│   └── profile/                # Profile, settings, privacy, about
├── providers/                  # Riverpod providers and controllers
└── shared/widgets/             # Reusable UI components

firestore.rules                 # Per-user Firestore security rules
storage.rules                   # Profile image storage rules
test/unit/                      # Calculator, stats, achievement, validator tests
```

---

## Verification

```bash
flutter analyze
flutter test
flutter build apk --debug
```

Verified on Flutter 3.41.6:

- `flutter analyze` — no issues
- `flutter test` — all tests passing
- `flutter build apk --debug` — successful

---

## Data and Privacy

- Local mode keeps profile, habits, logs, and achievements on the device.
- Firebase mode stores user-owned documents with per-user access rules.
- Passwords are never stored in plain text.
- Users can delete their account and all associated data from **Settings**.
- Notification preferences and reminder times can be disabled at any time.

---

## Contributing

1. Fork the repository.
2. Create a feature branch.
3. Keep changes focused and add tests where practical.
4. Run `flutter analyze` and `flutter test` before opening a pull request.

---

Maintained by **trydigital2**.
