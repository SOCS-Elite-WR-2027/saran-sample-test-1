# Source-Code/ — RemindMeThere

The **RemindMeThere** Flutter application lives here (`package:remind_me_there`, `com.example.remind_me_there`). All `flutter` commands run from this folder.

## Commands

```powershell
cd Source-Code
flutter pub get
flutter analyze
flutter test
flutter run -d chrome --web-port=8080   # Quick web preview
flutter run                              # Connected Android device / emulator
flutter build apk --release              # Builds build/app/outputs/flutter-apk/app-release.apk
```

## App Architecture (`lib/`)

```text
lib/
├── main.dart
├── app.dart
├── core/
│   ├── constants/        # AppConstants & PresetLocations
│   ├── theme/            # Material 3 light & dark AppTheme
│   └── utils/            # DateFormatter & Haversine DistanceUtils
├── models/               # Reminder, ReminderHistoryItem, SharedReminderDemo, AppSettings
├── services/             # StorageService, LocationService, GeofenceService, NotificationService
├── state/                # AppController (ChangeNotifier)
├── widgets/              # AppLogo, ReminderCard, StatTile, EmptyState, SectionHeader
└── screens/
    ├── splash/           # SplashScreen
    ├── onboarding/       # OnboardingScreen
    ├── home/             # HomeShell & DashboardScreen
    ├── reminders/        # RemindersListScreen, ReminderFormScreen, ReminderDetailScreen
    ├── map/              # LocationPickerScreen (OpenStreetMap + GPS + manual fallback)
    ├── history/          # HistoryScreen
    ├── sharing/          # SharedRemindersScreen (Demo Mode)
    └── settings/         # SettingsScreen
```

## Android Configuration

- `compileSdk = 37` with core library desugaring (`com.android.tools:desugar_jdk_libs:2.1.4`) in `android/app/build.gradle.kts`.
- Permissions in `android/app/src/main/AndroidManifest.xml`: `INTERNET`, `ACCESS_COARSE_LOCATION`, `ACCESS_FINE_LOCATION`, `ACCESS_BACKGROUND_LOCATION`, `FOREGROUND_SERVICE`, `FOREGROUND_SERVICE_LOCATION`, `POST_NOTIFICATIONS`, `RECEIVE_BOOT_COMPLETED`, `VIBRATE`, and `WAKE_LOCK`.
- Never commit `android/local.properties` (already ignored by `.gitignore`).

## Tests (`test/`)

- `test/geofence_service_test.dart` — Haversine distance and arrival/departure transition tests.
- `test/reminder_model_test.dart` — Reminder JSON round-trip and geofence eligibility tests.
- `test/widget_test.dart` — Splash → onboarding → dashboard → demo-sharing flow and form validation tests.
