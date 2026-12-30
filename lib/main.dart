import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'services/controller.dart';
import 'services/reminders.dart';
import 'ui/design.dart';
import 'ui/home.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();
  final reminders = ReminderService();
  try {
    await reminders.initialize(
        (NotificationResponse r) => notificationTarget.value = r.payload);
    final launch = await reminders.plugin.getNotificationAppLaunchDetails();
    if (launch?.didNotificationLaunchApp ?? false) {
      notificationTarget.value = launch?.notificationResponse?.payload;
    }
  } catch (_) {
    reminders.warning = 'Reminder initialization failed';
  }
  runApp(ProviderScope(overrides: [
    prefsProvider.overrideWithValue(prefs),
    reminderProvider.overrideWithValue(reminders),
  ], child: const AushadhApp()));
}

class AushadhApp extends ConsumerWidget {
  const AushadhApp({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final language = ref.watch(diaryProvider.select((state) => state.language));
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Aushadh Mitra',
      theme: diaryTheme(),
      darkTheme: diaryDarkTheme(),
      themeMode: ThemeMode.system,
      locale: Locale(language),
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      supportedLocales: const [Locale('en'), Locale('mr'), Locale('hi')],
      home: const DiaryHome(),
    );
  }
}
