import 'dart:async';
import 'package:aushadh_mitra/data/database.dart';
import 'package:aushadh_mitra/data/repository.dart';
import 'package:aushadh_mitra/services/controller.dart';
import 'package:aushadh_mitra/services/reminders.dart';
import 'package:aushadh_mitra/ui/health_form.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _SlowScheduler extends ReminderService {
  final started = Completer<void>();
  final finish = Completer<void>();
  @override
  Future<void> refresh(Repository repo) async {
    started.complete();
    await finish.future;
  }
}

void main() {
  late AppDatabase db;
  late Repository repo;
  final day = DateTime.now();
  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = Repository(db);
  });
  tearDown(() => db.close());

  Future<void> medicine() => repo.addMedicine(
      patient: 1,
      name: 'Test',
      dose: 'One',
      quantity: 1,
      unit: 'no',
      stock: 5,
      low: 1,
      start: day,
      frequency: 'Daily',
      times: ['00:00']);

  test('Saving an open form cannot reverse a dose recorded from an alarm',
      () async {
    await medicine();
    final row = (await repo.doses(1, day)).single;
    await repo.mark(row['dose_key'] as String, 'Taken');
    Future<void> edit(double stock) => repo.updateMedicine(
        id: row['medicine'] as int,
        name: 'Updated',
        dose: 'One',
        quantity: 1,
        unit: 'no',
        stock: stock,
        originalStock: 5,
        low: 1,
        start: day,
        frequency: 'Daily',
        times: ['00:00']);
    await edit(5);
    expect((await repo.medicines()).single['stock'], 4);
    expect((await repo.doses(1, day)).single['status'], 'Taken');
    await expectLater(edit(8), throwsStateError);
    expect((await repo.medicines()).single['stock'], 4);
  });

  test('Reject inconsistent backup rows without changing the diary', () async {
    await medicine();
    await repo.addPatient('Second');
    final original = await repo.exportData();
    for (final change in [
      {'patient': 2},
      {'dose_key': 'bad'},
      {'day': '2026-02-30'},
      {'deducted': 1.0},
      {'due': 9000000000000000},
    ]) {
      final data = await repo.exportData();
      data['doses'][0].addAll(change);
      await expectLater(repo.restoreData(data), throwsFormatException);
      expect(await repo.exportData(), original);
    }
    final dup = await repo.exportData();
    dup['medicines'][0]['times'] = '["08:00","08:00"]';
    await expectLater(repo.restoreData(dup), throwsFormatException);
    await repo.restoreData(original);
    expect(await repo.exportData(), original);
  });

  test('One-sided date ranges work and health edits respect patient and kind',
      () async {
    await repo.addPatient('Second');
    for (final date in [DateTime(2026, 1, 1), DateTime(2026, 1, 2)]) {
      await repo.saveBpRecord(
          patient: 1, systolic: 120, diastolic: 80, recordedAt: date);
    }
    expect(await repo.healthRecordsFor(1, start: DateTime(2026, 1, 2)),
        hasLength(1));
    expect(await repo.healthRecordsFor(1, end: DateTime(2026, 1, 1)),
        hasLength(1));
    final id = (await repo.healthRecordsFor(1)).first['id'] as int;
    await expectLater(
        repo.saveSugarRecord(
            id: id,
            patient: 1,
            glucose: 100,
            unit: 'mg/dL',
            type: 'Fasting',
            recordedAt: day),
        throwsStateError);
    await expectLater(
        repo.saveBpRecord(
            id: id, patient: 2, systolic: 110, diastolic: 70, recordedAt: day),
        throwsStateError);
    expect((await repo.healthRecordsFor(1)).first['systolic'], 120);
    await repo.saveBpRecord(
        id: id, patient: 1, systolic: 110, diastolic: 70, recordedAt: day);
    expect((await repo.healthRecordsFor(1)).first['systolic'], 110);
  });

  test('Slow notification scheduling cannot revert a profile switch', () async {
    await repo.addPatient('Second');
    SharedPreferences.setMockInitialValues({});
    final scheduler = _SlowScheduler();
    final diary =
        DiaryController(repo, scheduler, await SharedPreferences.getInstance());
    addTearDown(diary.dispose);
    final refreshing = diary.refresh();
    await scheduler.started.future;
    await diary.select(2);
    scheduler.finish.complete();
    await refreshing;
    expect(diary.state.patient, 2);
  });

  testWidgets('Editing a glucose note preserves the original decimal reading',
      (tester) async {
    await repo.saveSugarRecord(
        patient: 1,
        glucose: 5.67,
        unit: 'mmol/L',
        type: 'Fasting',
        recordedAt: day);
    final row = (await repo.healthRecordsFor(1)).single;
    await tester.pumpWidget(ProviderScope(
        overrides: [repoProvider.overrideWithValue(repo)],
        child: MaterialApp(
            home: Builder(
                builder: (context) => TextButton(
                    onPressed: () => Navigator.of(context).push(
                        MaterialPageRoute(
                            builder: (_) => HealthRecordForm(
                                patient: 1,
                                patientName: 'Test',
                                existing: row))),
                    child: const Text('Edit'))))));
    await tester.tap(find.text('Edit'));
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).last, 'Updated');
    await tester.tap(find.text('Save'));
    await tester.pumpAndSettle();
    final saved = (await repo.healthRecordsFor(1)).single;
    expect(saved['glucose'], 5.67);
    expect(saved['notes'], 'Updated');
  });
}
