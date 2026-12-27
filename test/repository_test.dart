import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aushadh_mitra/data/database.dart';
import 'package:aushadh_mitra/data/repository.dart';
import 'package:aushadh_mitra/data/schedule.dart';

void main() {
  late AppDatabase db;
  late Repository repo;
  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = Repository(db);
  });
  tearDown(() async => db.close());
  test('mark is idempotent and undo restores actual deduction', () async {
    final patient = (await repo.patients()).first['id'] as int;
    await repo.addMedicine(patient: patient, name: 'Example', dose: '1 unit',
      quantity: 1, unit: 'unit', stock: 0.5, low: 1, start: DateTime.now(),
      frequency: 'Daily', times: ['08:00']);
    final dose = (await repo.doses(patient, DateTime.now())).first;
    final key = dose['dose_key'] as String;
    await repo.mark(key, 'Taken');
    await repo.mark(key, 'Taken');
    expect((await repo.medicines()).first['stock'], 0);
    await repo.mark(key, 'Pending');
    expect((await repo.medicines()).first['stock'], 0.5);
  });
  test('invalid restore leaves current records intact', () async {
    final data = await repo.exportData();
    data['patients'] = [];
    await expectLater(repo.restoreData(data), throwsFormatException);
    expect(await repo.patients(), hasLength(1));
  });
  test('generation does not duplicate doses', () async {
    final patient = (await repo.patients()).first['id'] as int;
    await repo.addMedicine(patient: patient, name: 'Example', dose: '1 unit',
      quantity: 1, unit: 'unit', stock: 10, low: 2, start: DateTime.now(),
      frequency: 'Daily', times: ['08:00','12:00']);
    await repo.ensureToday();
    expect(await repo.doses(patient, DateTime.now()), hasLength(2));
    expect(dayKey(DateTime.now()), isNotEmpty);
  });
}
