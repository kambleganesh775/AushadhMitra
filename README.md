# Aushadh Mitra — Flutter source

Offline medicine diary for Android and iPhone. The Dart source includes a patient selector, medicine entry, recurring schedules, dose marking, stock tracking, history, language labels and password-encrypted backup/restore.

## Interface

![Today, medicine quantities and medicine entry in English](docs/ui/en/overview.png)

These Flutter previews use sample records in a temporary database. Individual screens show the [first launch](docs/ui/en/empty.png), [daily schedule](docs/ui/en/today.png), [medicines](docs/ui/en/medicines.png), [entry form](docs/ui/en/form.png), [history](docs/ui/en/history.png) and [settings](docs/ui/en/settings.png). The app starts in English. Settings also offers Marathi and Hindi. An explicit language selection survives updates.

## Medicine dates and quantities

**Date added** records the phone's local date when you save a medicine. You can choose a separate **Start date** for the schedule.

On the Medicines tab, tap [Restock](docs/ui/en/restock.png), enter the amount received and tap **Done**. The app adds it to **Qty** and records the date. Tap **Last restock** to see each addition, including multiple entries on the same day. To correct the total without recording a refill, use **⋮ → Edit Qty**.

Backups made with 1.0.2 include restock history. Older backups and installations retain their saved quantities and original medicine dates. They have no past restock entries.

## Build status

Dependencies and Drift code were generated with Flutter 3.35.7 and Dart 3.9.2 on Windows. All 17 automated tests passed, including 8 widget tests. The Android and iOS projects were generated. [Aushadh Mitra 1.0.2 for Android](Aushadh-Mitra-1.0.2-test.apk) is a universal test APK for Android 7.0 and later. The release-mode APK uses the local debug signing key. Its signature and ZIP alignment were verified. Physical device testing, notification delivery and the iOS build remain unverified.

## Setup

Install Flutter with Dart 3.6 or newer, Python 3 and the Android development tools. Building for iPhone also requires macOS, Xcode and appropriate Apple signing for device distribution.

From this directory run

```sh
flutter doctor
python3 tool/bootstrap.py
flutter analyze
flutter test
flutter run
```

On Windows use `python` if `python3` is unavailable. The bootstrap script creates Android and iOS folders using the installed Flutter template, adds notification configuration, runs dependency resolution and generates Drift code. It stops if it encounters an unsupported native template. Review the generated changes before committing them.

For subsequent builds, run `flutter pub get` and `dart run build_runner build --delete-conflicting-outputs` when database definitions change. Commit the generated platform folders, generated Dart code and pubspec.lock after a successful build.

## Build

```sh
flutter build apk --release --target-platform android-arm,android-arm64,android-x64
flutter build appbundle --release
flutter build ios --release
```

The Android APK is written to `build/app/outputs/flutter-apk/app-release.apk`. The iOS command requires macOS and Xcode. Configure production signing before distribution.

## Reminder behavior

Open Settings and enable notifications. On Android, allow exact alarms if the device offers the permission. The app attempts inexact scheduling when exact scheduling fails. Send a test notification and verify delivery on the actual device.

The app schedules up to 48 upcoming notifications across all patients, looking ahead 14 days per schedule from today or its future start date. It renews the schedule when opened, resumed or changed. **Open the app before the displayed last scheduled time.** If it stays closed beyond that time, reminders can stop. Background replenishment is not implemented. iOS and Android device settings can delay or suppress notifications. Test screen-off behavior and permission changes on real devices.

## Privacy and backups

Data stays in the app's local SQLite database. The database itself is not encrypted by this source. Backup files use AES-256-GCM with a password-derived key using PBKDF2-HMAC-SHA256. Keep the password safe. There is no password recovery. [Backup settings](docs/ui/en/settings.png) let you choose Google Drive or local storage for each file.

### Google Drive

- Sign in to the Drive app. On Android, select Drive from the [system file picker's locations](https://developer.android.com/guide/topics/providers/document-provider). On iPhone, [enable Drive under Files → Browse → Locations](https://support.apple.com/en-us/102238).
- In Settings → Backup → Save backup, [enter a password twice](docs/ui/en/backup.png) and tap Choose location. Select your Drive account and folder, then save the dated `.ambackup` file. Check that it appears in Drive before switching phones.
- In Settings → Backup → Restore backup, choose the file in Drive. Review its name, enter the original password and confirm. Restoring replaces the local records for all patients. The app refreshes the reminder schedule after restoring.

Backups are manual. Drive handles the cloud transfer, so saving a file in the picker does not confirm that its upload has finished. The app accepts encrypted files up to 20 MiB, including files made with 1.0.0. The automated tests simulate the file picker. A live Google Drive round trip still needs verification on a phone.

This Flutter backup format is separate from the earlier Kotlin prototype's plaintext JSON. No migration of installed Kotlin app data is implemented. Export and verify data before switching apps.

## Current limitations

- Schedule changes require archiving and adding a replacement using the verified remaining stock.
- The main screens and Flutter date and time pickers support Marathi, Hindi and English. Some notifications and device dialogs may still appear in English.
- App-level biometric lock and database encryption are not implemented.
- Notification scheduling is best effort. Review the QA checklist before use with patients.
- This app records prescribed instructions and reported intake. It does not determine medical doses.

See the 12 specifications in `docs/` for scope and release gates.
