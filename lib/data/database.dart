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

@TableIndex(name: 'health_patient_recorded', columns: {#patient, #recordedAt})
class HealthRecords extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get patient => integer().references(Patients, #id)();
  TextColumn get kind => text()(); // 'bp' or 'sugar'
  IntColumn get recordedAt => integer()();
  TextColumn get day => text()();
  IntColumn get systolic => integer().nullable()();
  IntColumn get diastolic => integer().nullable()();
  IntColumn get pulse => integer().nullable()();
  RealColumn get glucose => real().nullable()();
  TextColumn get glucoseUnit => text().nullable()();
  TextColumn get glucoseType => text().nullable()();
  TextColumn get notes => text().withDefault(const Constant(''))();
}

@DriftDatabase(tables: [Patients, Medicines, Doses, Restocks, HealthRecords])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(driftDatabase(name: 'aushadh_mitra'));
  AppDatabase.forTesting(super.executor);
  @override
  int get schemaVersion => 3;
  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          await customStatement(
              'CREATE INDEX dose_day ON doses(patient, day, due)');
          await customStatement(
              "INSERT INTO patients(name) VALUES ('My profile')");
        },
        onUpgrade: (m, from, to) async {
          if (from < 2) {
            await m.createTable(restocks);
            await m.createIndex(restockMedicine);
          }
          if (from < 3) {
            await m.createTable(healthRecords);
            await m.createIndex(healthPatientRecorded);
          }
        },
        beforeOpen: (_) async {
          await customStatement('PRAGMA foreign_keys = ON');
        },
      );
}
