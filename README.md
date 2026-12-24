# RemindMeThere

A modern, offline-first **Flutter** Android application for **location-based reminders** using arrival and departure alerts.

---

## Name of the App

- **App Name**: `RemindMeThere`
- **Package Name / ID**: `com.example.remind_me_there`
- **Version**: `1.0.0+1`
- **Platform**: Android (primary) & Web preview

---

## Parameters

| Parameter | Value / Specification |
| :--- | :--- |
| **Reminder Types** | `Arrival`, `Departure`, `Time + Location`, `Time Only` |
| **Priority Levels** | `Low`, `Medium`, `High` |
| **Geofence Radius Range** | `50 m` (min) – `1000 m` (max), default `150 m` |
| **Location Trigger Metric** | Haversine great-circle distance (meters) with boundary transition detection |
| **GPS Distance Filter** | `15 m` (high accuracy stream) |
| **Notification Channel ID** | `remind_me_there_geofence` (`Importance.high`, `Priority.high`) |
| **Local Storage Keys** | `onboarding_complete`, `reminders_v1`, `history_v1`, `shared_demo_v1`, `settings_v1` |
| **History Log Cap** | Up to `200` most recent entries (local only) |
| **Theme Modes** | `System`, `Light`, `Dark` (Material 3) |
| **Default Map Center (Fallback)** | `12.9716, 77.5946` (Bengaluru) when GPS is unavailable |
| **Release APK Size** | `56,261,198` bytes (`53.65 MB`, stored locally at `apk/remind_me_there-1.0.0.apk`) |

---

## Sequence of Coding

1. **Environment Audit & Project Setup** — Verified Flutter (`3.50.4`), Dart (`3.14.4`), Java (`OpenJDK 17.0.21.1`), and Android SDK (`platform-tools/adb.exe`). Scaffolded `Source-Code/` with Android & Web targets.
2. **Dependencies & Android Configuration** — Added `shared_preferences`, `intl`, `geolocator`, `permission_handler`, `flutter_local_notifications`, `flutter_map`, and `latlong2`. Configured location, foreground service, and notification permissions in `AndroidManifest.xml`, enabled core library desugaring, and set `compileSdk = 37` in `android/app/build.gradle.kts`.
3. **Core Layer & Theme** — Built `AppConstants`, `PresetLocations`, Material 3 light/dark `AppTheme`, `DateFormatter`, and Haversine `DistanceUtils`.
4. **Data Models** — Created `Reminder`, `ReminderHistoryItem`, `SharedReminderDemo`, and `AppSettings` with JSON serialization.
5. **Services & State Management** — Implemented `StorageService`, `LocationService`, `GeofenceService`, `NotificationService`, and centralized `AppController` (`ChangeNotifier`).
6. **Shared UI Widgets** — Built `AppLogo`, `ReminderCard`, `StatTile`, `EmptyState`, and `SectionHeader`.
7. **App Screens** — Developed in order:
   - `SplashScreen` → `OnboardingScreen` (location-based, arrival, departure, **Get Started**)
   - `HomeShell` & `DashboardScreen` (today, upcoming, completed, quick actions)
   - `RemindersListScreen`, `ReminderFormScreen` (validation & radius slider), `ReminderDetailScreen` (edit, delete, complete, local test simulation)
   - `LocationPickerScreen` (OpenStreetMap tap-to-pin, GPS, presets, manual coordinate fallback)
   - `HistoryScreen` (search & filters), `SharedRemindersScreen` (**DEMO MODE — Local Only**), `SettingsScreen` (profile, theme, permissions, test notification)
8. **Testing & Quality Checks** — Added unit tests (`geofence_service_test.dart`, `reminder_model_test.dart`) and widget tests (`widget_test.dart`), then ran `flutter pub get`, `flutter analyze`, and `flutter test`.
9. **Release APK Build** — Ran `flutter build apk --release`, verified `Source-Code/build/app/outputs/flutter-apk/app-release.apk`, and copied it to `apk/remind_me_there-1.0.0.apk`.

---

## Technical Aspects

- **Framework & Language**: Flutter `3.50.4` / Dart `3.14.4` (Material 3 via `material_ui`).
- **Architecture**: Clean layered structure (`core/`, `models/`, `services/`, `state/`, `widgets/`, `screens/`) using `ChangeNotifier` + `ListenableBuilder` for reactive state updates.
- **Persistence (Offline-First)**: Local JSON serialization in `SharedPreferences` — no login or remote server required.
- **Maps & Geolocation**: `flutter_map` + `latlong2` rendering OpenStreetMap tiles (no Google Maps API key required), paired with `geolocator` and an offline manual latitude/longitude fallback.
- **Geofencing Engine**: Great-circle Haversine distance evaluation comparing previous vs. current inside/outside state to emit `arrival` / `departure` transitions.
- **Permissions Handling**: Runtime handling via `permission_handler` for `ACCESS_FINE_LOCATION`, `ACCESS_COARSE_LOCATION`, `ACCESS_BACKGROUND_LOCATION`, and Android 13+ `POST_NOTIFICATIONS`, with graceful fallback messages when denied.
- **Notifications**: `flutter_local_notifications` (`v23.2.0`) with high-importance Android channel and Java 8+ core library desugaring (`desugar_jdk_libs:2.1.4`).
- **Android Build Stack**: OpenJDK 17, Gradle `9.5.0`, AGP `9.3.1`, Kotlin `2.4.20`, `compileSdk = 37`, NDK `28.2.13676358`, CMake `3.22.1`.
- **Sharing Mode**: Explicitly labeled **DEMO MODE — Local Only** because no backend (e.g., Firebase) is configured yet.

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
