# Aushadh Mitra — Flutter

Offline medicine diary and health tracker (Blood Pressure & Blood Sugar) for Android and iPhone. Built with Flutter, Drift (SQLite), Riverpod, local notifications, PDF reports, and password-encrypted local backups.

## Download Android APK

- **[Download Aushadh Mitra v1.6.3 (APK, 92.5 MB)](https://github.com/kambleganesh775/AushadhMitra/raw/main/releases/Aushadh-Mitra-v1.6.3.apk)**
  - Requires Android 7.0+ (`arm64-v8a`, `armeabi-v7a`, `x86_64`), targets **Android 17 (API 37)**.
  - Release-mode test APK (signed with the local debug key). Enable *"Install from unknown sources"* if prompted by Android.

## What's New in v1.6.x

- **Camera Medicine Scanner (100% offline OCR):** Scan tablet strips, capsule strips, syrup bottles, or boxes right inside **Add / Edit medicine** to auto-fill the medicine name and detect **`Tablet (no)` / `Capsule (no)` / `Syrup (ml)`** — no internet needed, and temp photos are deleted right after scanning.
- **BP & Blood Sugar Standard Reference Ranges:** Expandable color-coded adult guide for **BP (`mmHg`)** and **Blood Sugar (`mg/dL` / `mmol/L`)** (Fasting & After Meal / Random) inside the **Health** tab and inside every exported PDF report.
- **Share PDF Reports (WhatsApp & others):** Tap **PDF** in the **Health** tab to **Share directly** via WhatsApp, Gmail, Telegram, Quick Share, etc. (native Android `FileProvider`) or **Save to device**.
- **Spotlight Coach-Mark Guide Tour:** Updated 6-step interactive guide with spotlight cutout, anchored tooltip card, pointer arrow, and **Skip / Next / Done** controls.
- **Direct First-Launch Reminder Prompt:** Immediately triggers Android's native notification permission prompt on first open before starting the guide tour.
- **Stability & Dark Mode Fixes:** Fixed Dark Mode preset chip contrast, date-picker range bounds guards, null-safe PDF notes, live Health tab refresh after backup restore/delete, redundant DB query caching, and `I.P.`/`B.P.`/`U.S.P.` scanner regex handling.

## Screenshots

![Aushadh Mitra overview](docs/ui/en/overview.png)

| Today | Medicines | Add Medicine | History |
| :---: | :---: | :---: | :---: |
| <img src="docs/ui/en/today.png" width="200" alt="Today screen" /> | <img src="docs/ui/en/medicines.png" width="200" alt="Medicines screen" /> | <img src="docs/ui/en/form.png" width="200" alt="Add medicine screen" /> | <img src="docs/ui/en/history.png" width="200" alt="History screen" /> |

| First Launch | Restock | Settings | Encrypted Backup |
| :---: | :---: | :---: | :---: |
| <img src="docs/ui/en/empty.png" width="200" alt="Empty diary screen" /> | <img src="docs/ui/en/restock.png" width="200" alt="Restock dialog" /> | <img src="docs/ui/en/settings.png" width="200" alt="Settings screen" /> | <img src="docs/ui/en/backup.png" width="200" alt="Encrypted backup dialog" /> |

*Preview images are from an earlier English build (`v1.0.x`), before the **Health** tab, **Standard Reference Ranges**, **PDF Share**, **Camera Medicine Scanner**, **Medicine course**, and **Delete** menu were added. The app supports English, Marathi (`मराठी`), and Hindi (`हिंदी`).*

## Features

- **Multi-profile diary:** Switch between family/patient profiles from the header.
- **Medicine types & smart units:**
  - **Tablet** & **Capsule** automatically track quantities in **`no`**.
  - **Syrup** automatically tracks quantities in **`ml`**.
  - **Other** allows entering a custom unit (e.g. drops, puffs, sachets).
  - Supports decimals (e.g. `0.5` tablet) and Devanagari digits (`०–९`).
- **Medicine course (`Lifetime` or `Course days`):** Choose ongoing **Lifetime** medicines or set a fixed number of **Course days** (auto-calculates the inclusive **End date** and displays it on each medicine card).
- **Delete medicines:** Permanently delete active or archived medicines (along with their dose history and restock records) via the **`⋮` → Delete** menu with confirmation.
- **Health Tracking (Blood Pressure & Blood Sugar):**
  - Record multiple daily **BP** (`SYS`, `DIA`, optional `Pulse`, date/time, notes) and **Blood Sugar** (default **`mg/dL`**, optional `mmol/L` with live unit conversion, `Fasting`, `Before Meal`, `After Meal`, `Random`, `Bedtime`, date/time, notes) readings per profile.
  - **Health dashboard** with latest reading, visual status indicator, average, min–max range, pulse average, and total record count.
  - **Date filters:** **Daily**, **Weekly**, **Monthly**, **Quarterly**, **Yearly**, and **Custom** date range.
  - **Interactive trend charts** (`CustomPaint` with tap/drag tooltips) to switch between BP (`SYS`/`DIA`) and Blood Sugar trends.
  - **Standard Reference Ranges:** Expandable color-coded guide for **BP (`mmHg`)** and **Blood Sugar (`mg/dL` / `mmol/L`)** (Fasting & After Meal / Random) inside the **Health** tab and inside exported PDF reports.
  - **PDF Health Reports & Share:** Export printable A4 PDF reports for the selected period including patient details, summary stats, standard reference ranges, vector trend charts, and full BP/Sugar reading tables. Tap **PDF** to **Share directly (WhatsApp, Gmail, Telegram & others)** via Android `FileProvider` or **Save to device**.
- **Schedules, presets & edit:** Daily, alternate-day, and weekly schedules with up to 24 reminder times per day and **1-tap presets (`Once`, `Twice`, `3 times`)**. Use **`⋮` → Edit** on any active medicine to update name, dose, times, or course (replaces pending doses from today onward while preserving past `Taken`/`Skipped` history). Confirm **Taken**, **Skip**, or **Undo** directly from **Today** or **History**.
- **Stock & restock tracking:** Track **Qty**, low-stock alerts, **Date added**, and **Restock history**. Use **⋮ → Edit Qty** to correct stock without logging a refill.
- **Device alarm reminders:** Uses the phone's **default alarm ringtone** (alarm audio stream) with multi-pulse vibration and a safe fallback to the system sound if a device rejects the ringtone URI. Lock-screen notifications hide medicine names and dose instructions (`NotificationVisibility.private`).
- **Languages:** English (default), Marathi (`मराठी`), and Hindi (`हिंदी`).
- **Streamlined home screen:** Reminder status, test notification, and exact-alarm controls live under **Settings → Notifications**.
- **Automatic Dark Mode:** Follows your phone's system Light/Dark theme (`ThemeMode.system`) across all screens, forms, charts, dialogs, and popups.
- **Camera Medicine Scanner (100% offline OCR):** Tap the scan icon inside **Add / Edit medicine** to capture or pick a photo of a tablet strip, capsule strip, syrup bottle, or box. On-device Google ML Kit OCR extracts the top 3 medicine name candidates (filtering out `MFG`, `EXP`, `MRP`, batch numbers, dates, URLs, and packaging labels, while falling back to generic names when no brand is found), auto-detects **`Tablet (no)` / `Capsule (no)` / `Syrup (ml)`**, and deletes the temporary photo immediately after reading.
- **First-launch reminder permission prompt:** Directly triggers the system notification permission prompt on first open (followed by the guide tour), keeping onboarding fast and native.
- **Interactive 6-step Spotlight Guide Tour:** Highlights the actual target buttons/tabs with a spotlight cutout, glowing ring, anchored tooltip card, and pointer arrow (`Skip` / `Next` / `Done`) across `Patient Profile` → `Today's Doses` → `Medicines & Stock` → `Health Tracking & PDF` → `Dose History` → `Settings, Alarms & Backup`. Replay anytime under **Settings → App guide**.
- **Smooth UI Animations & Haptics:** Native Flutter transitions across tabs, forms, dose cards, progress bar, left-to-right animated BP/Sugar charts, popup guide tour steps, and dynamic form fields (respects system Reduce Motion).
- **Bottom-sheet layout polish:** Patient picker and Restock history sheets respect safe-area insets and balanced padding on edge-to-edge Android navigation bars.
- **Offline & private:** No ads, no analytics, no servers, and no Google Drive/cloud dependency. Local encrypted backup & restore uses AES-256-GCM with PBKDF2-HMAC-SHA256 (`.ambackup`, up to 20 MiB, format v3 including `health_records`, backwards-compatible with v1 & v2).

## Current Build Status (`v1.6.3+13`)

- **Package / Bundle ID:** `org.aushadh.aushadh_mitra` (Android) / `org.aushadh.aushadhMitra` (iOS)
- **Version:** `1.6.3+13` (see `pubspec.yaml`)
- **Static analysis:** `flutter analyze` — **0 issues**
- **Automated tests:** `flutter test` — **30/30 passing** (unit, scanner parser, backup v3, restock, schedule, health tracking/PDF, guide tour, and widget tests)
- **Database schema:** Drift SQLite **v3** (`patients`, `medicines`, `doses`, `restocks`, `health_records`)
- **PDF engine:** `pdf: 3.11.3` (with `image: 4.5.4` override for compatibility)
- **Android release build:** Targets **Android 17 (`compileSdk`/`targetSdk` 37)** with R8 minification (`isMinifyEnabled = true`), resource shrinking (`isShrinkResources = true`), and ProGuard keep rules enabled (`android/app/proguard-rules.pro`). Uses **Gradle 8.14.3** and **JDK 21**.
- **Play Store bundle:** Signed `build/app/outputs/bundle/release/app-release.aab` (**61.86 MB**, `v1.6.3+13`, Android 17 / API 37, signature verified with `jarsigner`).
- **Local test APK:** `releases/Aushadh-Mitra-v1.6.3.apk` (**92.51 MB**, debug-signed via `-PlocalTestApk=true`).
- **iOS:** Native Xcode project is included (`ios/`). Building an `.ipa` requires macOS + Xcode or a cloud Mac CI service (e.g. Codemagic / GitHub Actions).

## Setup & Checks

Requires Flutter (Dart `>=3.6.0 <4.0.0`), JDK 21, and the Android SDK (`compileSdk`/`targetSdk` 37 — Android 17).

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
- **Camera scanning privacy:** Camera/gallery access is used **only on-device** when you tap **Scan medicine**. No photos are uploaded, and temporary scan files are deleted right after OCR completes.
- **PDF sharing:** Generated PDF health reports are shared temporarily from app cache via Android `FileProvider` only when you tap **Share PDF**, and old temp PDFs are cleared automatically before the next share.
- Keep your backup password safe — there is no password recovery.
- Aushadh Mitra is a personal diary and reminder tool, not a medical device. Always follow instructions from a healthcare professional.

## Specifications

See `docs/` for architecture, database schema, security, QA testing, and deployment documentation.
