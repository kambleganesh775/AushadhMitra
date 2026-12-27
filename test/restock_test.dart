import 'package:aushadh_mitra/data/database.dart';
import 'package:aushadh_mitra/data/repository.dart';
import 'package:aushadh_mitra/data/schedule.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('Upgrade preserves version 1 records without inventing restocks',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory(setup: (sqlite) {
      sqlite.execute('''
-- Aushadh Mitra Flutter reference SQLite schema version 1

PRAGMA foreign_keys = ON;

BEGIN;

CREATE TABLE patients (id INTEGER PRIMARY KEY AUTOINCREMENT, name TEXT NOT NULL);

CREATE TABLE medicines (
            id INTEGER PRIMARY KEY AUTOINCREMENT, patient INTEGER NOT NULL,
            name TEXT NOT NULL, dose TEXT NOT NULL, quantity REAL NOT NULL,
            unit TEXT NOT NULL, stock REAL NOT NULL, low REAL NOT NULL,
            start TEXT NOT NULL, end TEXT, frequency TEXT NOT NULL, times TEXT NOT NULL,
            instructions TEXT NOT NULL, created TEXT NOT NULL, archived_at INTEGER, generated_until TEXT,
            FOREIGN KEY(patient) REFERENCES patients(id));

CREATE TABLE doses (
            dose_key TEXT PRIMARY KEY, medicine INTEGER NOT NULL, patient INTEGER NOT NULL,
            name TEXT NOT NULL, label TEXT NOT NULL, quantity REAL NOT NULL, unit TEXT NOT NULL,
            due INTEGER NOT NULL, day TEXT NOT NULL, time TEXT NOT NULL,
            status TEXT NOT NULL DEFAULT 'Pending', taken_at INTEGER, deducted REAL NOT NULL DEFAULT 0,
            FOREIGN KEY(medicine) REFERENCES medicines(id), FOREIGN KEY(patient) REFERENCES patients(id));

CREATE INDEX dose_day ON doses(patient, day, due);

INSERT INTO patients(name) VALUES ('My profile');

PRAGMA user_version = 1;

COMMIT;
INSERT INTO medicines(patient,name,dose,quantity,unit,stock,low,start,frequency,times,instructions,created)
  VALUES(1,'Original','1',1,'unit',8,2,'2025-01-02','Daily','["08:00"]','','2025-01-01');
''');
    }));
    addTearDown(db.close);
    final repo = Repository(db);
    final original = (await repo.inventory(1)).single;
    expect(original['created'], '2025-01-01');
    expect(original['restock_day'], isNull);
    await repo.stock(original['id'] as int, 4, replace: false);
    final updated = (await repo.inventory(1)).single;
    expect(updated['stock'], 12);
    expect(updated['created'], '2025-01-01');
    expect(updated['restock_day'], dayKey(DateTime.now()));
  });

  test('New medicine and refills use local date, independent of start date',
      () async {
    final db = AppDatabase.forTesting(NativeDatabase.memory());
    addTearDown(db.close);
    final repo = Repository(db);
    final now = DateTime.now();
    final later = DateTime(now.year, now.month, now.day + 3);
    await repo.addMedicine(
        patient: 1,
        name: 'Future',
        dose: '1 unit',
        quantity: 1,
        unit: 'unit',
        stock: 10,
        low: 2,
        start: later,
        frequency: 'Daily',
        times: ['08:00']);
    final medicine = (await repo.medicines()).single;
    expect(medicine['created'], dayKey(now));
    expect(medicine['start'], dayKey(later));
    final id = medicine['id'] as int;
    final oldBackup = await repo.exportData();
    oldBackup['version'] = 1;
    oldBackup.remove('restocks');

    await repo.stock(id, 2, replace: false);
    await repo.stock(id, 0, replace: true);
    await repo.stock(id, 3.5, replace: false);
    final rows = await repo.restocksFor(id);
    expect(rows.map((r) => r['amount']), [3.5, 2]);
    expect(rows.map((r) => r['day']), everyElement(dayKey(now)));
    expect((await repo.inventory(1)).single['stock'], 3.5);
    await expectLater(repo.stock(id, 0, replace: false), throwsArgumentError);
    await expectLater(repo.stock(id, -1, replace: false), throwsArgumentError);
    expect(await repo.restocksFor(id), rows);
    final broken = await repo.exportData();
    broken['restocks'][0]['day'] = '2025-02-31';
    await expectLater(repo.restoreData(broken), throwsFormatException);
    expect(await repo.restocksFor(id), rows);
    await repo.restoreData(oldBackup);
    expect(await repo.restocksFor(id), isEmpty);
    expect((await repo.medicines()).single['stock'], 10);
  });
}
