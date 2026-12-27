import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:aushadh_mitra/data/database.dart';
import 'package:aushadh_mitra/data/repository.dart';
import 'package:aushadh_mitra/services/backup.dart';

void main() {
  late AppDatabase db;
  late Repository repo;
  late BackupService backup;
  setUp(() {
    db = AppDatabase.forTesting(NativeDatabase.memory());
    repo = Repository(db);
    backup = BackupService(repo);
  });
  tearDown(() async => db.close());
  test('encrypted backup restores and rejects an incorrect password', () async {
    await repo.addPatient('Example');
    await repo.addMedicine(
        patient: 1,
        name: 'Test',
        dose: 'Example',
        quantity: 1,
        unit: 'unit',
        stock: 3,
        low: 1,
        start: DateTime.now(),
        frequency: 'Daily',
        times: ['08:00']);
    final id = (await repo.medicines()).single['id'] as int;
    await repo.stock(id, 7, replace: false);
    final original = await repo.restocksFor(id);
    final bytes = await backup.export('test-password-123');
    await repo.addPatient('Another');
    await repo.stock(id, 2, replace: false);
    await expectLater(
        backup.restore(bytes, 'wrong-password'), throwsA(anything));
    expect(await repo.patients(), hasLength(3));
    await backup.restore(bytes, 'test-password-123');
    expect(await repo.patients(), hasLength(2));
    expect(await repo.restocksFor(id), original);
    expect((await repo.medicines()).single['stock'], 10);
  });
}
