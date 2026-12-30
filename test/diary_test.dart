import 'dart:convert';

import 'package:aushadh_mitra/data/database.dart';
import 'package:aushadh_mitra/data/repository.dart';
import 'package:aushadh_mitra/main.dart';
import 'package:aushadh_mitra/ui/dose_alarm.dart';
import 'package:aushadh_mitra/services/backup.dart';
import 'package:aushadh_mitra/services/controller.dart';
import 'package:aushadh_mitra/services/reminders.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class TestReminders extends ReminderService {
  @override
  Future<void> clear() async {}
  @override
  Future<void> refresh(Repository repo) async {
    scheduledKeys.clear();
    for (final p in await plansWithSnoozes(repo)) {
      scheduledKeys.add(p['key'] as String);
    }
  }
}

Future<Repository> launch(WidgetTester tester,
    {String? language,
    bool seenTour = true,
    Size size = const Size(390, 844),
    double scale = 1}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = size;
  tester.platformDispatcher.textScaleFactorTestValue = scale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  SharedPreferences.setMockInitialValues({
    if (language != null) 'language': language,
    if (seenTour) 'seenGuideTour': true,
    'askedNotificationPermission': true,
  });
  final prefs = await SharedPreferences.getInstance();
  final db = AppDatabase.forTesting(NativeDatabase.memory());
  addTearDown(db.close);
  await tester.pumpWidget(ProviderScope(overrides: [
    dbProvider.overrideWithValue(db),
    prefsProvider.overrideWithValue(prefs),
    reminderProvider.overrideWithValue(TestReminders()),
  ], child: const AushadhApp()));
  await tester.pumpAndSettle();
  return Repository(db);
}

Future<void> choose(WidgetTester tester, String label) async {
  final target = find.text(label).first;
  await tester.ensureVisible(target);
  await tester.pumpAndSettle();
  await tester.tap(target);
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
      'Long alarm text stays reachable in dark mode with reduced motion',
      (tester) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    addTearDown(tester.view.reset);
    await tester.pumpWidget(ProviderScope(
        child: MaterialApp(
      theme: ThemeData.dark(),
      home: MediaQuery(
        data: const MediaQueryData(
            disableAnimations: true, textScaler: TextScaler.linear(1.8)),
        child: DoseAlarm(dose: const {
          'patient_name': 'Long sample patient name',
          'name': 'Example medicine with a long name',
          'time': '23:45',
          'day': '2026-12-30',
          'label': 'Sample dose',
          'instructions': 'This example has multiple lines of instructions.',
        }),
      ),
    )));
    await tester.pumpAndSettle();
    for (final label in [
      'Silence alarm',
      'Medicine taken',
      'Remind me in 10 minutes',
      'Stop alarm'
    ]) {
      final target = find.text(label);
      await tester.ensureVisible(target);
      await tester.pumpAndSettle();
      expect(target.hitTestable(), findsOneWidget);
    }
  });

  testWidgets('Alarm dismiss, snooze and taken preserve the correct dose',
      (tester) async {
    final repo = await launch(tester,
        language: 'mr', size: const Size(320, 640), scale: 1.3);
    await repo.addMedicine(
        patient: 1,
        name: 'Example',
        dose: '1 tablet',
        quantity: 1,
        unit: 'no',
        stock: 5,
        low: 1,
        start: DateTime.now(),
        frequency: 'Daily',
        times: ['00:00'],
        instructions: 'With food');
    final key =
        (await repo.doses(1, DateTime.now())).single['dose_key'] as String;
    Future<void> open() async {
      notificationTarget.value = key;
      await tester.pumpAndSettle();
    }

    await open();
    expect(find.text('With food'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.alarm_rounded).first);
    await tester.pumpAndSettle();
    expect(find.text('आवाज बंद केला'), findsOneWidget);
    expect(await repo.pendingAlarm(key), hasLength(1));
    final stop = find.text('अलार्म बंद करा');
    await tester.ensureVisible(stop);
    await tester.pumpAndSettle();
    await tester.tap(stop);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.text('अलार्म बंद केला'), findsOneWidget);
    await tester.pumpAndSettle();
    expect(await repo.pendingAlarm(key), hasLength(1));
    expect((await repo.medicines()).single['stock'], 5);

    await open();
    await choose(tester, '१० मिनिटांनी आठवण करा');
    final service = ReminderService();
    final plans = await service.plansWithSnoozes(repo);
    final due = plans.singleWhere((p) => p['key'] == key)['due'] as int;
    expect(
        DateTime.fromMillisecondsSinceEpoch(due)
            .difference(DateTime.now())
            .inSeconds,
        inInclusiveRange(590, 600));
    expect(await repo.pendingAlarm(key), hasLength(1));
    await open();
    await choose(tester, 'औषध घेतले');
    expect((await repo.medicines()).single['stock'], 4);
    expect(await repo.pendingAlarm(key), isEmpty);
    expect((await service.plansWithSnoozes(repo)).any((p) => p['key'] == key),
        isFalse);
    await open();
    expect(find.text('अलार्म बंद करा'), findsNothing);
  });

  const documents = MethodChannel('aushadh_mitra/backup_files');
  void mockDocuments(Future<dynamic> Function(MethodCall) handler) {
    final messenger =
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(documents, handler);
    addTearDown(() => messenger.setMockMethodCallHandler(documents, null));
  }

  testWidgets(
      'Interactive coach-mark tour steps through tabs and skips cleanly',
      (tester) async {
    await launch(tester, seenTour: false);
    expect(find.text('Patient Profile'), findsOneWidget);
    expect(find.text('1 / 6'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
    await choose(tester, 'Next');
    expect(find.text('2 / 6'), findsOneWidget);
    await choose(tester, 'Next');
    expect(find.text('Medicines & Stock'), findsOneWidget);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      1,
    );
    await choose(tester, 'Skip');
    expect(find.text('Medicines & Stock'), findsNothing);
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getBool('seenGuideTour'), isTrue);
  });

  testWidgets('English is the default until a language is explicitly selected',
      (tester) async {
    await launch(tester);
    expect(find.text('Today'), findsOneWidget);
    await choose(tester, 'Settings');
    expect(find.text('Save backup'), findsOneWidget);
    await choose(tester, 'मराठी');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('language'), 'mr');
    expect(find.text('बॅकअप जतन करा'), findsOneWidget);
  });

  testWidgets(
      'Save encrypted data and restore the selected document only after confirmation',
      (tester) async {
    final repo = await launch(tester);
    await repo.addPatient('Saved profile');
    const password = 'a-test-password';
    Uint8List? encrypted;
    String? fileName;
    mockDocuments((call) async {
      expect(call.arguments['limit'], BackupService.maxFileBytes);
      if (call.method == 'save') {
        encrypted = call.arguments['bytes'] as Uint8List;
        fileName = call.arguments['name'] as String;
        return true;
      }
      expect(call.method, 'open');
      return {'name': fileName, 'bytes': encrypted};
    });
    await choose(tester, 'Settings');
    await choose(tester, 'Save backup');
    await tester.enterText(find.byType(TextFormField).first, password);
    await tester.enterText(find.byType(TextFormField).last, 'mismatch');
    await choose(tester, 'Choose location');
    expect(find.text('Passwords do not match'), findsOneWidget);
    expect(encrypted, isNull);
    await tester.enterText(find.byType(TextFormField).last, password);
    await choose(tester, 'Choose location');
    expect(find.text('Backup saved to the selected location.'), findsOneWidget);
    expect(fileName, startsWith('Aushadh-Mitra-'));
    expect(fileName, endsWith('.ambackup'));
    final data = utf8.decode(encrypted!);
    expect(data, contains('aushadh-encrypted-v1'));
    expect(data, isNot(contains('Saved profile')));
    expect(data, isNot(contains(password)));

    await repo.addPatient('Later profile');
    await choose(tester, 'Restore backup');
    expect(find.text(fileName!), findsOneWidget);
    expect(find.text('Restore replaces all records.'), findsOneWidget);
    await choose(tester, 'Cancel');
    expect(await repo.patients(), hasLength(3));

    await choose(tester, 'Restore backup');
    await tester.enterText(find.byType(TextFormField), password);
    await tester.tap(find.widgetWithText(FilledButton, 'Restore backup'));
    await tester.pumpAndSettle();
    expect(find.text('Backup restored.'), findsOneWidget);
    expect((await repo.patients()).map((p) => p['name']),
        ['My profile', 'Saved profile']);
  });

  testWidgets(
      'Picker cancellation or an oversized cloud file preserves records',
      (tester) async {
    final repo = await launch(tester);
    var cancelled = true;
    mockDocuments((call) async {
      if (cancelled) return null;
      throw PlatformException(code: 'too_large');
    });
    await choose(tester, 'Settings');
    await choose(tester, 'Restore backup');
    expect(find.byType(AlertDialog), findsNothing);
    expect(find.byType(SnackBar), findsNothing);
    cancelled = false;
    await choose(tester, 'Restore backup');
    expect(find.text('Backup files must be 20 MB or smaller.'), findsOneWidget);
    expect(await repo.patients(), hasLength(1));
  });

  testWidgets('Create a medicine, confirm a dose and undo it in history',
      (tester) async {
    final repo = await launch(tester);
    expect(find.text('No medicines yet'), findsOneWidget);
    await choose(tester, 'Add medicine');
    await choose(tester, 'Save');
    expect(find.text('Required'), findsNWidgets(2));
    await tester.enterText(find.byType(TextFormField).at(0), 'Example');
    await tester.enterText(find.byType(TextFormField).at(1), 'Instructions');
    await tester.enterText(find.byType(TextFormField).at(2), 'My note');
    await choose(tester, 'Save');
    expect(find.text('Example'), findsOneWidget);
    expect(find.text('My note'), findsOneWidget);
    await choose(tester, 'Taken');
    expect(find.text('Mark taken?'), findsOneWidget);
    await choose(tester, 'Confirm');
    expect(find.text('1 / 1  Taken'), findsOneWidget);
    expect((await repo.medicines()).single['stock'], 29);
    await choose(tester, 'History');
    await choose(tester, 'Undo');
    await choose(tester, 'Confirm');
    expect((await repo.medicines()).single['stock'], 30);
    await choose(tester, 'Skip');
    await choose(tester, 'Confirm');
    expect(find.text('Skipped'), findsOneWidget);
    await choose(tester, 'Medicines');
    expect(find.textContaining('30 no'), findsOneWidget);
    expect(find.textContaining('["'), findsNothing);
  });

  testWidgets('Date added, restock history and Qty corrections stay separate',
      (tester) async {
    final repo = await launch(tester);
    await choose(tester, 'Add medicine');
    final local = MaterialLocalizations.of(tester.element(find.byType(Form)));
    final today = local.formatShortDate(DateTime.now());
    expect(find.text('Date added · $today'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Example');
    await tester.enterText(find.byType(TextFormField).at(1), 'Instructions');
    await choose(tester, 'Save');
    await choose(tester, 'Medicines');
    expect(find.text('Date added · $today'), findsOneWidget);
    expect(find.text('Qty · 30 no'), findsOneWidget);
    expect(find.text('Last restock'), findsNothing);
    for (final amount in ['10', '2.5']) {
      await choose(tester, 'Restock');
      expect(find.text('Restock date · $today'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), amount);
      await choose(tester, 'Done');
    }
    expect(find.text('Qty · 42.5 no'), findsOneWidget);
    expect(find.text('$today · +2.5 no'), findsOneWidget);
    await tester.tap(find.byType(PopupMenuButton<String>));
    await tester.pumpAndSettle();
    await choose(tester, 'Edit Qty');
    await tester.enterText(find.byType(TextFormField), '7');
    await choose(tester, 'Done');
    expect(find.text('Qty · 7 no'), findsOneWidget);
    final id = (await repo.medicines()).single['id'] as int;
    expect(await repo.restocksFor(id), hasLength(2));
    await choose(tester, 'Last restock');
    expect(find.text('Restock history'), findsOneWidget);
    expect(find.text(today), findsNWidgets(2));
    expect(find.text('+10 no'), findsOneWidget);
    expect(find.text('+2.5 no'), findsOneWidget);
  });

  testWidgets('Tablet and capsule use no, syrup uses ml', (tester) async {
    final repo = await launch(tester);
    await choose(tester, 'Add medicine');
    await tester.enterText(find.byType(TextFormField).at(0), 'Vitamin C');
    await tester.enterText(find.byType(TextFormField).at(1), '1 capsule daily');
    await tester.scrollUntilVisible(find.text('Capsule'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Capsule'));
    await tester.pumpAndSettle();
    await choose(tester, 'Save');

    await choose(tester, 'Add medicine');
    await tester.enterText(find.byType(TextFormField).at(0), 'Cough Syrup');
    await tester.enterText(
        find.byType(TextFormField).at(1), '5 ml twice daily');
    await tester.scrollUntilVisible(find.text('Syrup'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Syrup'));
    await tester.pumpAndSettle();
    await choose(tester, 'Save');

    final meds = await repo.medicines();
    expect(meds.map((m) => m['unit']), ['no', 'ml']);
    expect(meds[1]['quantity'], 5);
    expect(meds[1]['stock'], 100);
    await choose(tester, 'Medicines');
    expect(find.text('Qty · 30 no'), findsOneWidget);
    expect(find.text('Qty · 100 ml'), findsOneWidget);
  });

  testWidgets('Switch language and patient, then navigate empty history',
      (tester) async {
    final repo = await launch(tester, language: 'mr');
    expect(find.text('औषध जोडा'), findsOneWidget);
    await choose(tester, 'सेटिंग्ज');
    await choose(tester, 'हिंदी');
    expect(find.text('भाषा'), findsOneWidget);
    await choose(tester, 'English');
    await choose(tester, 'Today');
    await repo.addPatient('Second profile');
    await choose(tester, 'My profile');
    await choose(tester, 'Second profile');
    expect(find.text('Second profile'), findsOneWidget);
    await choose(tester, 'History');
    await tester.tap(find.byTooltip('Previous'));
    await tester.pumpAndSettle();
    expect(find.text('No doses for this day'), findsOneWidget);
    await tester.tap(find.byTooltip('Next'));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });

  testWidgets('Record stock in Devanagari and verify the low stock warning',
      (tester) async {
    final repo = await launch(tester, language: 'mr');
    await choose(tester, 'औषध जोडा');
    await tester.enterText(find.byType(TextFormField).at(0), 'नमुना');
    await tester.enterText(find.byType(TextFormField).at(1), 'सूचना');
    await tester.enterText(find.byType(TextFormField).at(3), '०.५');
    await tester.enterText(find.byType(TextFormField).at(4), '३');
    await choose(tester, 'जतन करा');
    await choose(tester, 'औषधे');
    expect(find.text('कमी साठा'), findsOneWidget);
    expect((await repo.medicines()).single['quantity'], 0.5);
    await choose(tester, 'साठा वाढवा');
    await tester.enterText(find.byType(TextFormField), '१०');
    await choose(tester, 'पूर्ण');
    expect((await repo.medicines()).single['stock'], 13);
    expect(find.text('कमी साठा'), findsNothing);
    expect(find.textContaining('१३ no'), findsOneWidget);
  });

  testWidgets('Guide and scan controls stay reachable with large text',
      (tester) async {
    await launch(tester,
        seenTour: false, size: const Size(320, 568), scale: 1.6);
    await choose(tester, 'Next');
    await choose(tester, 'Skip');
    await tester.scrollUntilVisible(find.text('Add medicine'), 180,
        scrollable: find.byType(Scrollable).first);
    await choose(tester, 'Add medicine');
    final scan = find.byTooltip('Scan medicine');
    await tester.ensureVisible(scan);
    await tester.pumpAndSettle();
    await tester.tap(scan);
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.text('Choose from gallery'));
    await tester.pumpAndSettle();
    expect(find.text('Choose from gallery').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('Health dashboard and PDF actions fit a narrow screen',
      (tester) async {
    final repo = await launch(tester, size: const Size(320, 568), scale: 1.6);
    await repo.saveBpRecord(
        patient: 1, systolic: 123, diastolic: 82, recordedAt: DateTime.now());
    await repo.saveSugarRecord(
        patient: 1,
        glucose: 98.5,
        unit: 'mg/dL',
        type: 'Fasting',
        recordedAt: DateTime.now());
    await choose(tester, 'Health');
    await choose(tester, 'PDF');
    final save = find.text('Save PDF to device');
    await tester.ensureVisible(save);
    await tester.pumpAndSettle();
    expect(save.hitTestable(), findsOneWidget);
  });

  testWidgets(
      'Oversized course duration cannot crash or save a lifetime course',
      (tester) async {
    final repo = await launch(tester);
    await choose(tester, 'Add medicine');
    await tester.enterText(find.byType(TextFormField).first, 'Sample');
    await tester.enterText(find.byType(TextFormField).at(1), 'One');
    await choose(tester, 'Course days');
    final days = find.byWidgetPredicate(
        (w) => w is TextField && w.decoration?.labelText == 'Course days');
    await tester.enterText(days, '999999999999999');
    await tester.pumpAndSettle();
    await choose(tester, 'Save');
    expect(await repo.medicines(), isEmpty);
    expect(find.text('Enter a valid value'), findsOneWidget);
    await tester.enterText(days, '५');
    await choose(tester, 'Save');
    final row = (await repo.medicines()).single;
    expect(
        DateTime.parse(row['end'] as String)
            .difference(DateTime.parse(row['start'] as String))
            .inDays,
        4);
  });

  testWidgets('Narrow screen with large Marathi text', (tester) async {
    await launch(tester,
        language: 'mr', size: const Size(320, 640), scale: 1.6);
    await tester.scrollUntilVisible(find.text('औषध जोडा'), 180,
        scrollable: find.byType(Scrollable).first);
    await choose(tester, 'औषध जोडा');
    await tester.ensureVisible(find.byType(TextFormField).last);
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}
