import 'package:aushadh_mitra/services/reminders.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:flutter_local_notifications/flutter_local_notifications.dart';

class _AlarmPlatform extends AndroidFlutterLocalNotificationsPlugin {
  bool allowed = false;

  @override
  Future<bool> canScheduleExactNotifications() async => allowed;
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final platform = _AlarmPlatform();
  FlutterLocalNotificationsPlatform.instance = platform;
  final messenger =
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
  tearDown(() => messenger.setMockMethodCallHandler(deviceChannel, null));

  test('Full-screen denial keeps normal alerts and a recheck restores alarms',
      () async {
    final service = ReminderService();
    platform.allowed = false;
    messenger.setMockMethodCallHandler(deviceChannel, (call) async {
      expect(call.method, 'fullScreenAllowed');
      return platform.allowed;
    });
    await service.checkAlarmAccess();
    expect(service.details(alarm: true).android!.fullScreenIntent, isFalse);
    expect(service.details(alarm: true).android!.playSound, isTrue);
    expect(service.exact, isFalse);
    platform.allowed = true;
    await service.checkAlarmAccess();
    expect(service.exact, isTrue);
    expect(service.details(alarm: true).android!.fullScreenIntent, isTrue);
    expect(service.details().android!.fullScreenIntent, isFalse);
  });

  test('Failure to check special access does not block notifications',
      () async {
    final service = ReminderService()
      ..ready = true
      ..permitted = true;
    messenger.setMockMethodCallHandler(deviceChannel, (call) async {
      throw PlatformException(code: 'unavailable');
    });
    await service.checkAlarmAccess();
    expect(service.enabled, isTrue);
    expect(service.fullScreenAllowed, isFalse);
    expect(service.details(alarm: true).android!.playSound, isTrue);
  });

  test('Only blocked medicine channels request channel-specific settings',
      () async {
    final calls = <MethodCall>[];
    messenger.setMockMethodCallHandler(deviceChannel, (call) async {
      calls.add(call);
      return null;
    });
    final service = ReminderService();
    await service.openNotificationSettings();
    service.channelBlocked = true;
    await service.openNotificationSettings();
    expect(
        calls.map((call) => call.method), ['notifications', 'notifications']);
    expect(calls.first.arguments, isNull);
    expect(calls.last.arguments, service.details().android!.channelId);
  });
}
