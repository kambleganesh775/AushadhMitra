import 'package:flutter_test/flutter_test.dart';
import 'package:aushadh_mitra/data/schedule.dart';

void main() {
  final start = DateTime(2026, 1, 1);
  bool on(int offset, String frequency, {DateTime? end, DateTime? created}) => occurs(
    day: DateTime(2026, 1, 1 + offset), start: start, created: created ?? start,
    end: end, frequency: frequency);
  test('daily respects inclusive end and creation date', () {
    expect(on(-1, 'Daily'), isFalse);
    expect(on(2, 'Daily', end: DateTime(2026, 1, 3)), isTrue);
    expect(on(3, 'Daily', end: DateTime(2026, 1, 3)), isFalse);
    expect(on(0, 'Daily', created: DateTime(2026, 1, 2)), isFalse);
  });
  test('alternate and weekly rules use start date', () {
    expect(on(1, 'Alternate days'), isFalse);
    expect(on(2, 'Alternate days'), isTrue);
    expect(on(7, 'Weekly'), isTrue);
    expect(on(8, 'Weekly'), isFalse);
    expect(on(0, 'Unknown'), isFalse);
  });
  test('date key and time', () {
    expect(dayKey(DateTime(2026, 1, 3)), '2026-01-03');
    expect(doseDateTime(start, '08:30').hour, 8);
    expect(doseDateTime(start, '08:30').minute, 30);
  });
}
