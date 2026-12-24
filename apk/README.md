# apk/ — RemindMeThere

Release APKs for **RemindMeThere** are copied here after building. Generated artifacts — do not edit by hand.

## Current Build

- **File**: `remind_me_there-1.0.0.apk` (kept locally; **not committed to Git** because it is 53.65 MB, above GitHub's 50 MB recommendation)
- **Size**: `56,261,198` bytes (**53.65 MB**)
- **Package ID**: `com.example.remind_me_there` (`version 1.0.0+1`)
- **Gradle output**: `Source-Code/build/app/outputs/flutter-apk/app-release.apk`

## Rebuild Command

```powershell
cd ..\Source-Code
flutter build apk --release
Copy-Item .\build\app\outputs\flutter-apk\app-release.apk ..\apk\remind_me_there-1.0.0.apk -Force
```

## Install on an Android Phone

```powershell
adb install -r apk\remind_me_there-1.0.0.apk
```

Or copy `apk\remind_me_there-1.0.0.apk` to your phone and open it to install (allow *Install unknown apps* if prompted).

Release builds currently use Flutter's debug signing config. Configure a production keystore before publishing to a store.
