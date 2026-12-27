DateTime localDay(DateTime d) => DateTime(d.year, d.month, d.day);
String dayKey(DateTime d) =>
    '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

// UTC dates avoid 23- and 25-hour daylight-saving days.
int dayDistance(DateTime a, DateTime b) =>
    DateTime.utc(b.year, b.month, b.day)
        .difference(DateTime.utc(a.year, a.month, a.day)).inDays;

bool occurs({
  required DateTime day,
  required DateTime start,
  required DateTime created,
  DateTime? end,
  required String frequency,
}) {
  final n = dayDistance(start, day);
  if (n < 0 || dayDistance(created, day) < 0 ||
      (end != null && dayDistance(day, end) < 0)) {
    return false;
  }
  return switch (frequency) {
    'Daily' => true,
    'Alternate days' => n % 2 == 0,
    'Weekly' => n % 7 == 0,
    _ => false,
  };
}

DateTime doseDateTime(DateTime day, String time) {
  final parts = time.split(':').map(int.parse).toList();
  return DateTime(day.year, day.month, day.day, parts[0], parts[1]);
}
