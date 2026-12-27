# Deployment

## Prerequisites

Flutter and Dart, Python 3, Android SDK and platform tools. iOS builds require macOS, Xcode and signing configuration for distribution.

## Setup

```sh
flutter doctor
python3 tool/bootstrap.py
flutter analyze
flutter test
```

The bootstrap script generates native shells from the installed Flutter template, configures local notifications and generates Drift code. Review generated native settings. The first dependency install requires internet access.

## Builds

```sh
flutter build apk --debug
flutter build appbundle --release
flutter build ios --release
```

Configure Android signing and Apple provisioning before production distribution. Keep signing secrets outside source control. Verify upgrades and local data preservation on test devices.

## Release checklist

- Resolve dependency and compiler errors.
- Complete physical-device reminder and backup tests.
- Review privacy disclosures and notification permissions.
- Verify app identifiers and signing.
- Prepare a migration plan for any existing Kotlin installations.

The [Android test APK](../Aushadh-Mitra-1.0.2-test.apk) uses the local debug key. Android build tools verified its signature and ZIP alignment. Test on a physical phone before relying on reminders. No IPA has been built.
