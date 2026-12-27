# Aushadh Mitra — Flutter

Offline medicine diary for Android and iPhone. Built with Flutter, Drift (SQLite), Riverpod, local notifications, and password-encrypted local backups.

## Download Android APK

- **[Download Aushadh Mitra v1.1.0 (APK, 59 MB)](https://github.com/kambleganesh775/AushadhMitra/raw/main/releases/Aushadh-Mitra-v1.1.0.apk)**
  - Requires Android 7.0+ (`arm64-v8a`, `armeabi-v7a`, `x86_64`).
  - Release-mode test APK (signed with the local debug key). Enable *"Install from unknown sources"* if prompted by Android.

## Features

- **Multi-profile diary:** Switch between family/patient profiles from the header.
- **Medicine types & smart units:**
  - **Tablet** & **Capsule** automatically track quantities in **`no`**.
  - **Syrup** automatically tracks quantities in **`ml`**.
  - **Other** allows entering a custom unit (e.g. drops, puffs, sachets).
  - Supports decimals (e.g. `0.5` tablet) and Devanagari digits (`०–९`).
- **Schedules & history:** Daily, alternate-day, and weekly schedules with multiple reminder times per day. Confirm **Taken**, **Skip**, or **Undo** directly from **Today** or **History**.
- **Stock & restock tracking:** Track **Qty**, low-stock alerts, **Date added**, and **Restock history**. Use **⋮ → Edit Qty** to correct stock without logging a refill.
- **Device alarm reminders:** Uses the phone's **default alarm ringtone** (alarm audio stream) with multi-pulse vibration and a safe fallback to the system sound if a device rejects the ringtone URI. Lock-screen notifications hide medicine names and dose instructions (`NotificationVisibility.private`).
- **Languages:** English (default), Marathi (`मराठी`), and Hindi (`हिंदी`).
- **Streamlined home screen:** Reminder status, test notification, and exact-alarm controls live under **Settings → Notifications**.
- **Offline & private:** No ads, no analytics, no servers, and no Google Drive/cloud dependency. Local encrypted backup & restore uses AES-256-GCM with PBKDF2-HMAC-SHA256 (`.ambackup`, up to 20 MiB).

## Current Build Status (`v1.1.0+4`)

- **Package / Bundle ID:** `org.aushadh.aushadh_mitra` (Android) / `org.aushadh.aushadhMitra` (iOS)
- **Version:** `1.1.0+4` (see `pubspec.yaml`)
- **Static analysis:** `flutter analyze` — **0 issues**
- **Automated tests:** `flutter test` — **18/18 passing** (including unit, backup, restock, schedule, and widget tests)
- **Android release build:** R8 minification (`isMinifyEnabled = true`), resource shrinking (`isShrinkResources = true`), and ProGuard keep rules enabled (`android/app/proguard-rules.pro`). Uses **Gradle 8.14.3** and **JDK 21**.
- **Play Store bundle:** Signed `build/app/outputs/bundle/release/app-release.aab` (**46.31 MB**, signature verified with `jarsigner`).
- **Local test APK:** `build/app/outputs/flutter-apk/app-release.apk` (**59.13 MB**, debug-signed via `-PlocalTestApk=true`).
- **iOS:** Native Xcode project is included (`ios/`). Building an `.ipa` requires macOS + Xcode or a cloud Mac CI service (e.g. Codemagic / GitHub Actions).

## Setup & Checks

Requires Flutter (Dart `>=3.6.0 <4.0.0`), JDK 21, and the Android SDK (`compileSdk`/`targetSdk` 36).

```sh
flutter doctor
flutter pub get
dart run build_runner build --delete-conflicting-outputs  # only after schema changes
flutter analyze
flutter test
flutter run
```

## Release Builds

### Android App Bundle (Google Play Store)

1. Copy `android/key.properties.example` to `android/key.properties` and fill in your private upload keystore path, alias, and passwords. *(Never commit `android/key.properties` or your `.jks`/`.p12` keystore.)*
2. Build the signed bundle:
   ```sh
   flutter build appbundle --release
   ```
   Output: `build/app/outputs/bundle/release/app-release.aab`

### Local Release-Mode Test APK (without upload key)

```sh
cd android
./gradlew assembleRelease -PlocalTestApk=true -Ptarget-platform=android-arm,android-arm64,android-x64
```
Output: `build/app/outputs/flutter-apk/app-release.apk`

### iOS (macOS / Xcode required)

```sh
flutter pub get
cd ios && pod install && cd ..
open ios/Runner.xcworkspace   # configure Signing & Capabilities Team
flutter build ipa --release
```

## Reminder Behavior

- Enable notifications and (on Android) allow **precise alarms** in **Settings → Notifications**.
- Schedules up to 48 upcoming notifications across all profiles, looking ahead 14 days from today or a medicine's start date.
- Open the app periodically to renew the schedule beyond the displayed date.
- Notification delivery depends on device battery/OEM settings; always test on a physical device.

## Backups & Privacy

- All diary data stays in the local SQLite database on the device.
- **Settings → Backup → Save backup** encrypts all profiles into a password-protected `.ambackup` file stored in **local device storage** (`EXTRA_LOCAL_ONLY = true` on Android).
- **Settings → Backup → Restore backup** opens a chosen `.ambackup` file from device storage, previews its name, requires the original password, and replaces local records after confirmation.
- Keep your backup password safe — there is no password recovery.
- Aushadh Mitra is a personal diary and reminder tool, not a medical device. Always follow instructions from a healthcare professional.

## Specifications

See `docs/` for architecture, database schema, security, QA testing, and deployment documentation.
