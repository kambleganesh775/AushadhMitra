import 'dart:convert';

import 'package:aushadh_mitra/data/database.dart';
import 'package:aushadh_mitra/data/health.dart';
import 'package:aushadh_mitra/data/repository.dart';
import 'package:aushadh_mitra/services/health_pdf.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('BP & Blood Sugar CRUD, validation, stats, unit conversion & isolation',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = Repository(db);
    await repo.addPatient('Second');

    final t1 = DateTime(2026, 12, 27, 8, 30);
    final t2 = DateTime(2026, 12, 28, 9, 0);

    // Invalid readings rejected
    await expectLater(
      repo.saveBpRecord(
        patient: 1,
        systolic: 80,
        diastolic: 90,
        recordedAt: t1,
      ),
      throwsArgumentError,
    );
    await expectLater(
      repo.saveSugarRecord(
        patient: 1,
        glucose: 5,
        unit: 'mg/dL',
        type: 'Fasting',
        recordedAt: t1,
      ),
      throwsArgumentError,
    );

    // Save multiple BP & sugar readings
    await repo.saveBpRecord(
      patient: 1,
      systolic: 120,
      diastolic: 80,
      pulse: 72,
      recordedAt: t1,
      notes: 'Morning',
    );
    await repo.saveBpRecord(
      patient: 1,
      systolic: 130,
      diastolic: 86,
      recordedAt: t2,
    );
    await repo.saveSugarRecord(
      patient: 1,
      glucose: 100,
      unit: 'mg/dL',
      type: 'Fasting',
      recordedAt: t1,
    );
    await repo.saveSugarRecord(
      patient: 1,
      glucose: 7.0,
      unit: 'mmol/L',
      type: 'After Meal',
      recordedAt: t2,
      notes: 'Post lunch',
    );

    // Patient isolation
    expect(await repo.healthRecordsFor(2), isEmpty);
    final records = await repo.healthRecordsFor(1);
    expect(records, hasLength(4));

    // Stats
    final bp = BpStats.compute(records)!;
    expect(bp.count, 2);
    expect(bp.avgSys, 125);
    expect(bp.avgDia, 83);
    expect(bp.minSys, 120);
    expect(bp.maxSys, 130);
    expect(bp.avgPulse, 72);

    final sugarMg = SugarStats.compute(records, 'mg/dL')!;
    expect(sugarMg.count, 2);
    expect(sugarMg.min, closeTo(100, 0.1));
    expect(sugarMg.max, closeTo(126.1, 0.2));

    // Unit conversion round-trip
    expect(mmolLToMgDl(mgDlToMmolL(110)), closeTo(110, 0.01));

    // Charts
    expect(buildBpChart(records, HealthPeriod.weekly), hasLength(2));
    expect(
        buildSugarChart(records, HealthPeriod.weekly, 'mmol/L'), hasLength(2));

    // Edit
    final firstBp = records.firstWhere((r) => r['kind'] == 'bp');
    await repo.saveBpRecord(
      id: firstBp['id'] as int,
      patient: 1,
      systolic: 118,
      diastolic: 76,
      pulse: 68,
      recordedAt: t2,
      notes: 'Updated',
    );
    final updated = await repo.healthRecordsFor(1);
    expect(
        updated.firstWhere((r) => r['id'] == firstBp['id'])['systolic'], 118);

    // PDF generation
    final pdfBytes = await buildHealthReportPdf(
      patientName: 'My profile',
      period: HealthPeriod.weekly,
      start: DateTime(2026, 12, 22),
      end: DateTime(2026, 12, 28),
      records: updated,
      sugarUnit: 'mg/dL',
    );
    expect(ascii.decode(pdfBytes.take(5).toList()), '%PDF-');

    // Backup export/restore v3 preserves health records
    final backup = await repo.exportData();
    expect(backup['version'], 3);
    expect(backup['health_records'], hasLength(4));
    await repo.deleteHealthRecord(firstBp['id'] as int, 1);
    expect(await repo.healthRecordsFor(1), hasLength(3));
    await repo.restoreData(backup);
    expect(await repo.healthRecordsFor(1), hasLength(4));
  });

  test('Report embeds Marathi names and notes', () async {
    final day = DateTime(2026, 12, 27);
    final bytes = await buildHealthReportPdf(
        patientName: 'नमुना',
        period: HealthPeriod.daily,
        start: day,
        end: day,
        sugarUnit: 'mg/dL',
        records: [
          {
            'kind': 'bp',
            'systolic': 120,
            'diastolic': 80,
            'pulse': null,
            'recorded_at': day.millisecondsSinceEpoch,
            'notes': 'सकाळची नोंद'
          }
        ]);
    expect(latin1.decode(bytes), contains('/Image'));
  });

  test('Period bounds cover daily, weekly, monthly, quarterly, yearly & custom',
      () {
    final anchor = DateTime(2026, 5, 15);
    expect(periodBounds(HealthPeriod.daily, anchor: anchor),
        (DateTime(2026, 5, 15), DateTime(2026, 5, 15)));
    expect(periodBounds(HealthPeriod.weekly, anchor: anchor),
        (DateTime(2026, 5, 9), DateTime(2026, 5, 15)));
    expect(periodBounds(HealthPeriod.monthly, anchor: anchor),
        (DateTime(2026, 5, 1), DateTime(2026, 5, 31)));
    expect(periodBounds(HealthPeriod.quarterly, anchor: anchor),
        (DateTime(2026, 4, 1), DateTime(2026, 6, 30)));
    expect(periodBounds(HealthPeriod.yearly, anchor: anchor),
        (DateTime(2026, 1, 1), DateTime(2026, 12, 31)));
    expect(
      periodBounds(
        HealthPeriod.custom,
        anchor: anchor,
        customStart: DateTime(2026, 5, 20),
        customEnd: DateTime(2026, 5, 10),
      ),
      (DateTime(2026, 5, 10), DateTime(2026, 5, 20)),
    );
  });
}
