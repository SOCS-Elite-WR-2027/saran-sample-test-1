# RemindMeThere

A modern, offline-first **Flutter** Android application for **location-based reminders** using arrival and departure alerts.

> Package ID: `com.example.remind_me_there` · Version: `1.0.0` · Flutter `3.50.4` / Dart `3.14.4`

---

## Features

- **Splash & Onboarding**: Animated splash screen with the RemindMeThere logo and 3-slide onboarding covering location-based reminders, arrival alerts, and departure alerts.
- **Home Dashboard**: Today, Upcoming, and Completed reminder summaries with working quick actions (**Add Reminder**, **My Reminders**, **History**, **Settings**).
- **Reminders CRUD**: Add, edit, delete, complete, and reopen reminders with form validation, date/time pickers, priority levels, and geofence radius slider (`50 m` – `1000 m`).
- **Map & Location Selection**: Uses **OpenStreetMap** (`flutter_map` — no Google Maps API key required) with tap-to-pin, GPS current location, preset place chips, and an offline **Manual coordinate fallback**.
- **Geofencing & Permissions**: Haversine distance-based arrival/departure transition evaluation (`GeofenceService`) with Android foreground & background location permissions and safe handling when denied.
- **Local Notifications**: Configured with `flutter_local_notifications` and Android 13+ `POST_NOTIFICATIONS` permission, including a test notification button in Settings and clearly labeled local alert simulation in Reminder Details.
- **History, Search & Filters**: Local activity log with search and filter chips (All, Completed, Alerts, Activity).
- **Shared Reminders (Demo Mode)**: Explicitly labeled **DEMO MODE — Local Only** because no cloud backend (e.g., Firebase) is configured yet.
- **Settings**: Local profile editing, Material 3 **System / Light / Dark** theme switcher, notification toggles, geofence monitoring toggle, and default radius slider.

---

## Folder Structure

| Folder | Purpose |
| :--- | :--- |
| `Source-Code/` | Flutter app source (`lib/`), Android config (`android/`), web config (`web/`), tests (`test/`), and `pubspec.yaml`. |
| `apk/` | Release APK artifact (`remind_me_there-1.0.0.apk`, 53.65 MB locally — kept out of Git). |
| `assets/` | Documentation screenshots (`assets/screenshots/`). |
| `setup/` | Project scaffolding, commit-progression agent skill, `AGENTS.md`, `COMMIT_COMMAND.md`, and Windows keylogger source. |

---

## Getting Started

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080   # Quick web preview
flutter run                              # On a connected Android device / emulator
```

### Build Release APK

```powershell
cd Source-Code
flutter build apk --release
```

Output: `Source-Code/build/app/outputs/flutter-apk/app-release.apk` (copied locally to `apk/remind_me_there-1.0.0.apk`).

---

## Verification Status

| Check | Result |
| :--- | :--- |
| `flutter pub get` | **PASS** (109 dependencies) |
| `flutter analyze` | **PASS** (`No issues found!`) |
| `flutter test` | **PASS** (`+9: All tests passed!`) |
| `flutter build apk --release` | **PASS** (`53.65 MB`) |
| Physical Android device test | **Not performed** (no device attached to `adb`) — test real background GPS geofencing & notification delivery on a physical phone. |

---

## Important Notes

- **Maps**: Uses OpenStreetMap tiles instead of Google Maps so it works out of the box without an API key.
- **Sharing**: Stored locally only (**DEMO MODE**) until a backend such as Firebase is connected.
- **Signing**: Release APKs currently use Flutter's debug signing config; configure a production keystore before publishing to Google Play.
- **Changelog**: Commit-by-commit progressions are tracked in [`CHANGELOG.md`](CHANGELOG.md).
