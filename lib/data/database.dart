import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

part 'database.g.dart';

class Patients extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
}

class Medicines extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get patient => integer().references(Patients, #id)();
  TextColumn get name => text()();
  TextColumn get dose => text()();
  RealColumn get quantity => real()();
  TextColumn get unit => text()();
  RealColumn get stock => real()();
  RealColumn get low => real()();
  TextColumn get start => text()();
  TextColumn get end => text().nullable()();
  TextColumn get frequency => text()();
  TextColumn get times => text()();
  TextColumn get instructions => text()();
  TextColumn get created => text()();
  IntColumn get archivedAt => integer().nullable()();
  TextColumn get generatedUntil => text().nullable()();
}

class Doses extends Table {
  TextColumn get doseKey => text()();
  IntColumn get medicine => integer().references(Medicines, #id)();
  IntColumn get patient => integer().references(Patients, #id)();
  TextColumn get name => text()();
  TextColumn get label => text()();
  RealColumn get quantity => real()();
  TextColumn get unit => text()();
  IntColumn get due => integer()();
  TextColumn get day => text()();
  TextColumn get time => text()();
  TextColumn get status => text().withDefault(const Constant('Pending'))();
  IntColumn get takenAt => integer().nullable()();
  RealColumn get deducted => real().withDefault(const Constant(0.0))();
  @override
  Set<Column> get primaryKey => {doseKey};
}

@TableIndex(name: 'restock_medicine', columns: {#medicine, #id})
class Restocks extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get medicine => integer().references(Medicines, #id)();
  TextColumn get day => text()();
  RealColumn get amount => real()();
}

@DriftDatabase(tables: [Patients, Medicines, Doses, Restocks])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'aushadh_mitra'));
  AppDatabase.forTesting(super.executor);
  @override
  int get schemaVersion => 2;
  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
      await customStatement('CREATE INDEX dose_day ON doses(patient, day, due)');
      await customStatement("INSERT INTO patients(name) VALUES ('My profile')");
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.createTable(restocks);
        await m.createIndex(restockMedicine);
      }
    },
    beforeOpen: (_) async {
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
