import 'dart:io';
import 'package:shared_preferences/shared_preferences.dart';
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
  bool fullScreenAllowed = true;
  bool channelBlocked = false;

  Future<void> openNotificationSettings() async {
    await deviceChannel.invokeMethod<void>(
        'notifications', channelBlocked ? _channelId : null);
  }

  Future<void> checkAlarmAccess() async {
    // Optional capabilities must never prevent standard notification delivery.
    try {
      exact = await _android?.canScheduleExactNotifications() == true;
    } on PlatformException {
      exact = false;
    } on MissingPluginException {
      exact = false;
    }
    try {
      fullScreenAllowed =
          await deviceChannel.invokeMethod<bool>('fullScreenAllowed') ?? false;
    } on PlatformException {
      fullScreenAllowed = false;
    } on MissingPluginException {
      fullScreenAllowed = false;
    }
  }

  final scheduledKeys = <String>{};
  static const _prefix = 'snooze:';

  Future<void> requestFullScreen() async {
    await _android?.requestFullScreenIntentPermission();
  }

  // Keep the same notification ID as the upcoming list shifts on resume.
  int alarmId(String key) => 1000 + (key.hashCode & 0x3fffffff);

  Future<void> stop(String key) async {
    if (ready) await plugin.cancel(alarmId(key));
    final prefs = await SharedPreferences.getInstance();
    if (prefs.containsKey('$_prefix$key')) await prefs.remove('$_prefix$key');
  }

  Future<void> saveSnooze(String key) async {
    final prefs = await SharedPreferences.getInstance();
    final due = DateTime.now().add(const Duration(minutes: 10));
    if (!await prefs.setInt('$_prefix$key', due.millisecondsSinceEpoch)) {
      throw StateError('Cannot save reminder');
    }
  }

  Future<List<Data>> plansWithSnoozes(Repository repo) async {
    final prefs = await SharedPreferences.getInstance();
    final plans = await repo.upcoming();
    final now = DateTime.now().millisecondsSinceEpoch;
    for (final name in prefs.getKeys().where((k) => k.startsWith(_prefix))) {
      final key = name.substring(_prefix.length);
      final due = prefs.getInt(name) ?? 0;
      if (due <= now || (await repo.pendingAlarm(key)).isEmpty) {
        await prefs.remove(name);
        continue;
      }
      plans.removeWhere((p) => p['key'] == key);
      plans.add({'key': key, 'due': due});
    }
    plans.sort((a, b) => (a['due'] as int).compareTo(b['due'] as int));
    return plans.take(48).toList();
  }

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
      channelBlocked = false;
      if (await _android?.areNotificationsEnabled() != true) return false;
      try {
        final channels = await _android?.getNotificationChannels();
        channelBlocked = channels?.any(
                (c) => c.id == _channelId && c.importance == Importance.none) ??
            false;
      } on PlatformException {
        // Some devices cannot enumerate channels. Keep the app-level result.
      }
      return !channelBlocked;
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

  NotificationDetails details({bool alarm = false}) => NotificationDetails(
        android: AndroidNotificationDetails(
          _channelId,
          'Medicine reminders',
          channelDescription:
              'Scheduled medicine reminders with device alarm and vibration',
          importance: Importance.max,
          priority: Priority.max,
          fullScreenIntent: alarm && fullScreenAllowed,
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
    scheduledKeys.clear();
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
    final prefs = await SharedPreferences.getInstance();
    for (final name in prefs.getKeys().where((k) => k.startsWith(_prefix))) {
      await prefs.remove(name);
    }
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
      if (paused) {
        await clear();
      } else {
        // Keep future snoozes if system permission is temporarily revoked.
        await plugin.cancelAll();
        _reset();
        warning = channelBlocked
            ? 'Medicine notifications are blocked.'
            : 'Notifications are off on this device.';
      }
      return;
    }
    if (Platform.isAndroid) await checkAlarmAccess();
    final zone = await FlutterTimezone.getLocalTimezone();
    tz.setLocalLocation(tz.getLocation(zone));
    final plans = await plansWithSnoozes(repo);
    await plugin.cancelAllPendingNotifications();
    _reset();
    for (var i = 0; i < plans.length; i++) {
      final p = plans[i];
      final due = DateTime.fromMillisecondsSinceEpoch(p['due'] as int);
      if (!due.isAfter(DateTime.now())) continue;
      try {
        // The OS may show the entire message even on a locked phone.
        Future<void> schedule(AndroidScheduleMode mode) => plugin.zonedSchedule(
              alarmId(p['key'] as String),
              'Aushadh Mitra',
              t('Open your diary to review your schedule.'),
              tz.TZDateTime.from(due, tz.local),
              details(alarm: true),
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
        scheduledKeys.add(p['key'] as String);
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
    await plugin.show(999, 'Aushadh Mitra', t('Test notification'), details());
  }
}
