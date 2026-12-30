import UserNotifications
import Flutter
import UIKit

@main
@objc class AppDelegate: FlutterAppDelegate {
  override func application(
    _ application: UIApplication,
    didFinishLaunchingWithOptions launchOptions: [UIApplication.LaunchOptionsKey: Any]?
  ) -> Bool {
    GeneratedPluginRegistrant.register(with: self)
    if let controller = window?.rootViewController as? FlutterViewController {
      FlutterMethodChannel(name: "aushadh_mitra/device", binaryMessenger: controller.binaryMessenger)
        .setMethodCallHandler { call, result in
          guard call.method == "notifications" || call.method == "appSettings" else {
            result(FlutterMethodNotImplemented)
            return
          }
          guard let url = URL(string: UIApplication.openSettingsURLString) else {
            result(FlutterError(code: "unavailable", message: nil, details: nil))
            return
          }
          UIApplication.shared.open(url, options: [:]) { opened in
            if opened { result(nil) }
            else { result(FlutterError(code: "unavailable", message: nil, details: nil)) }
          }
        }
    }
    UNUserNotificationCenter.current().delegate = self as? UNUserNotificationCenterDelegate
    return super.application(application, didFinishLaunchingWithOptions: launchOptions)
  }
}
