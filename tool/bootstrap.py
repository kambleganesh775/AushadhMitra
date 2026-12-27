"""Generate native Flutter shells and apply notification settings. Requires Flutter on PATH."""
from pathlib import Path
import shutil
import subprocess
import tempfile
import plistlib

root = Path(__file__).resolve().parents[1]
flutter = shutil.which("flutter")
dart = shutil.which("dart")
if not flutter or not dart:
    raise SystemExit("Add the Flutter SDK bin directory to PATH before running bootstrap.")
android, ios = root / "android", root / "ios"
if android.exists() != ios.exists():
    raise SystemExit("Only one platform folder exists. Inspect it before retrying.")
if not android.exists():
    with tempfile.TemporaryDirectory() as tmp:
        template = Path(tmp) / "aushadh_mitra"
        subprocess.run([flutter, "create", "--no-pub", "--platforms=android,ios", "--org",
                        "org.aushadh", "--project-name", "aushadh_mitra", str(template)], check=True)
        shutil.copytree(template / "android", android)
        shutil.copytree(template / "ios", ios)
        if not (root / ".metadata").exists():
            shutil.copy2(template / ".metadata", root / ".metadata")

manifest = android / "app/src/main/AndroidManifest.xml"
s = manifest.read_text()
if 'android.permission.SCHEDULE_EXACT_ALARM' not in s:
    permissions = """
    <uses-permission android:name="android.permission.POST_NOTIFICATIONS"/>
    <uses-permission android:name="android.permission.SCHEDULE_EXACT_ALARM"/>
    <uses-permission android:name="android.permission.RECEIVE_BOOT_COMPLETED"/>
"""
    receivers = """
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationReceiver"/>
        <receiver android:exported="false" android:name="com.dexterous.flutterlocalnotifications.ScheduledNotificationBootReceiver">
            <intent-filter>
                <action android:name="android.intent.action.BOOT_COMPLETED"/>
                <action android:name="android.intent.action.MY_PACKAGE_REPLACED"/>
            </intent-filter>
        </receiver>
"""
    s = s.replace("<application", permissions + "    <application", 1)
    s = s.replace("</application>", receivers + "    </application>", 1)
    s = s.replace('android:label="aushadh_mitra"', 'android:label="Aushadh Mitra"')
    s = s.replace("<application", '<application android:allowBackup="false"', 1)
    manifest.write_text(s)

gradle = android / "app/build.gradle.kts"
if not gradle.exists():
    raise SystemExit("Expected Kotlin Gradle template. Apply plugin setup manually for this Flutter version.")
s = gradle.read_text()
if "isCoreLibraryDesugaringEnabled" not in s:
    if "compileOptions {" not in s:
        raise SystemExit("Gradle template needs manual desugaring configuration.")
    s = s.replace("compileOptions {", "compileOptions {\n        isCoreLibraryDesugaringEnabled = true", 1)
    s = s.replace("compileSdk = flutter.compileSdkVersion", "compileSdk = maxOf(flutter.compileSdkVersion, 35)")
    s += '\n\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
    gradle.write_text(s)

keep = android / "app/src/main/res/raw/keep.xml"
keep.parent.mkdir(parents=True, exist_ok=True)
keep.write_text('<resources xmlns:tools="http://schemas.android.com/tools" tools:keep="@mipmap/ic_launcher,@drawable/ic_reminder"/>\n')

delegate = ios / "Runner/AppDelegate.swift"
s = delegate.read_text()
if "UNUserNotificationCenter.current().delegate" not in s:
    needle = "return super.application(application, didFinishLaunchingWithOptions: launchOptions)"
    if needle not in s:
        raise SystemExit("iOS template changed. Add UNUserNotificationCenter delegate setup manually.")
    s = "import UserNotifications\n" + s
    s = s.replace(needle, "UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate\n    " + needle)
    delegate.write_text(s)
plist = ios / "Runner/Info.plist"
with plist.open("rb") as f:
    info = plistlib.load(f)
info["CFBundleDisplayName"] = "Aushadh Mitra"
with plist.open("wb") as f:
    plistlib.dump(info, f, sort_keys=False)

subprocess.run([flutter, "pub", "get"], cwd=root, check=True)
subprocess.run([dart, "run", "build_runner", "build", "--delete-conflicting-outputs"], cwd=root, check=True)
print("Native shells and Drift code generated. Run flutter analyze and flutter test.")
