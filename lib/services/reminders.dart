import 'dart:io';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;
import '../data/repository.dart';
import '../ui/strings.dart';

final notificationTarget = ValueNotifier<String?>(null);
const deviceChannel = MethodChannel('aushadh_mitra/device');

class ReminderService {
  final plugin = FlutterLocalNotificationsPlugin();
  bool ready = false;
  bool paused = false;
  bool permitted = false;
  bool exact = true;
  String language = 'en';
  int scheduled = 0;
  DateTime? until;
  String? warning;
  String? _alarmSoundUri;
  bool get enabled => ready && permitted && !paused;
  String t(String key) => translate(language, key);

  AndroidFlutterLocalNotificationsPlugin? get _android =>
      plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
  IOSFlutterLocalNotificationsPlugin? get _ios =>
      plugin.resolvePlatformSpecificImplementation<
          IOSFlutterLocalNotificationsPlugin>();

  Future<void> initialize(void Function(NotificationResponse) onTap) async {
    tzdata.initializeTimeZones();
    final name = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(name));
    await plugin.initialize(
        const InitializationSettings(
          android: AndroidInitializationSettings('ic_reminder'),
          iOS: DarwinInitializationSettings(
              requestAlertPermission: false,
              requestBadgePermission: false,
              requestSoundPermission: false),
        ),
        onDidReceiveNotificationResponse: onTap);
    if (Platform.isAndroid) {
      try {
        _alarmSoundUri = await deviceChannel.invokeMethod<String>('alarmSound');
      } catch (_) {
        _alarmSoundUri = null;
      }
      try {
        await _android?.createNotificationChannel(
          AndroidNotificationChannel(
            _channelId,
            'Medicine reminders',
            description:
                'Scheduled medicine reminders with device alarm and vibration',
            importance: Importance.max,
            playSound: true,
            sound: _alarmSoundUri == null
                ? null
                : UriAndroidNotificationSound(_alarmSoundUri!),
            audioAttributesUsage: AudioAttributesUsage.alarm,
            enableVibration: true,
            vibrationPattern: _vibrationPattern,
          ),
        );
      } catch (_) {
        // Fallback to the system default sound if an OEM rejects the URI.
        _alarmSoundUri = null;
        await _android?.createNotificationChannel(
          AndroidNotificationChannel(
            _channelId,
            'Medicine reminders',
            description:
                'Scheduled medicine reminders with device alarm and vibration',
            importance: Importance.max,
            playSound: true,
            audioAttributesUsage: AudioAttributesUsage.alarm,
            enableVibration: true,
            vibrationPattern: _vibrationPattern,
          ),
        );
      }
    }
    ready = true;
  }

  Future<void> requestPermissions() async {
    if (!ready) throw StateError('Reminder initialization failed');
    if (Platform.isAndroid) {
      await _android?.requestNotificationsPermission();
    } else if (Platform.isIOS) {
      await _ios?.requestPermissions(alert: true, sound: true, badge: false);
    }
  }

  Future<void> requestExact() async {
    if (enabled && Platform.isAndroid) {
      await _android?.requestExactAlarmsPermission();
    }
  }

  Future<bool> notificationsAllowed() async {
    if (Platform.isAndroid) {
      if (await _android?.areNotificationsEnabled() != true) return false;
      final channels = await _android?.getNotificationChannels();
      return !(channels?.any((c) =>
              c.id == _channelId &&
              c.importance == Importance.none) ??
          false);
    }
    if (Platform.isIOS) {
      return (await _ios?.checkPermissions())?.isEnabled ?? false;
    }
    return false;
  }

  // New channel ID ensures Android applies the device default alarm sound
  // and vibration even on phones that already had an earlier channel created.
  static const _channelId = 'medicine_reminders_default_alarm';
  static final _vibrationPattern =
      Int64List.fromList([0, 600, 300, 600, 300, 600]);

  NotificationDetails get details => NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Medicine reminders',
          channelDescription:
              'Scheduled medicine reminders with device alarm and vibration',
          importance: Importance.max,
          priority: Priority.max,
          playSound: true,
          sound: _alarmSoundUri == null
              ? null
              : UriAndroidNotificationSound(_alarmSoundUri!),
          audioAttributesUsage: AudioAttributesUsage.alarm,
          category: AndroidNotificationCategory.alarm,
          enableVibration: true,
          vibrationPattern: _vibrationPattern,
          visibility: NotificationVisibility.private,
        ),
        iOS: const DarwinNotificationDetails(
          presentAlert: true,
          presentSound: true,
          presentBanner: true,
          presentList: true,
          interruptionLevel: InterruptionLevel.timeSensitive,
        ),
      );

  void _reset() {
    scheduled = 0;
    until = null;
    warning = null;
  }

  void unavailable() {
    _reset();
    permitted = false;
    warning = 'Reminders unavailable';
  }

  Future<void> clear() async {
    await plugin.cancelAll();
    _reset();
  }

  Future<void> refresh(Repository repo) async {
    if (!ready) {
      unavailable();
      return;
    }
    permitted = await notificationsAllowed();
    if (!enabled) {
      await clear();
      if (!paused) warning = 'Notifications are off on this device.';
      return;
    }
    exact = !Platform.isAndroid ||
        await _android?.canScheduleExactNotifications() == true;
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone));
    final plans = await repo.upcoming();
    await plugin.cancelAllPendingNotifications();
    _reset();
    for (var i = 0; i < plans.length; i++) {
      final p = plans[i];
      final due = DateTime.fromMillisecondsSinceEpoch(p['due'] as int);
      if (!due.isAfter(DateTime.now())) continue;
      try {
        // The OS may show the entire message even on a locked phone.
        Future<void> schedule(AndroidScheduleMode mode) => plugin.zonedSchedule(
              1000 + i,
              'Aushadh Mitra',
              t('Open your diary to review your schedule.'),
              tz.TZDateTime.from(due, tz.local),
              details,
              androidScheduleMode: mode,
              payload: p['key'] as String,
            );
        if (exact) {
          try {
            await schedule(AndroidScheduleMode.exactAllowWhileIdle);
          } catch (_) {
            if (!Platform.isAndroid) rethrow;
            exact = false;
            await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
          }
        } else {
          await schedule(AndroidScheduleMode.inexactAllowWhileIdle);
        }
        scheduled++;
        until = due;
      } catch (_) {
        warning = 'Some reminders could not be scheduled';
      }
    }
    if (!exact && scheduled > 0) {
      warning ??= 'Some reminders use approximate timing';
    }
  }

  Future<void> test() async {
    if (!enabled || !await notificationsAllowed()) {
      throw StateError('Notifications unavailable');
    }
    await plugin.show(999, 'Aushadh Mitra', t('Test notification'), details);
  }
}
