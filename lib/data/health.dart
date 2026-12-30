import 'repository.dart';
import 'schedule.dart';

const sugarUnits = ['mg/dL', 'mmol/L'];
const sugarTypes = [
  'Fasting',
  'Before Meal',
  'After Meal',
  'Random',
  'Bedtime',
];

const double _glucoseFactor = 18.0182;

double mgDlToMmolL(double mgDl) => mgDl / _glucoseFactor;
double mmolLToMgDl(double mmolL) => mmolL * _glucoseFactor;

double glucoseInUnit(Data row, String targetUnit) {
  final value = (row['glucose'] as num).toDouble();
  final sourceUnit = row['glucose_unit'] as String? ?? 'mg/dL';
  if (sourceUnit == targetUnit) return value;
  return targetUnit == 'mmol/L' ? mgDlToMmolL(value) : mmolLToMgDl(value);
}

String formatGlucose(double value, String unit) =>
    unit == 'mmol/L' ? value.toStringAsFixed(1) : value.round().toString();

enum HealthPeriod { daily, weekly, monthly, quarterly, yearly, custom }

extension HealthPeriodLabel on HealthPeriod {
  String get label => switch (this) {
        HealthPeriod.daily => 'Daily',
        HealthPeriod.weekly => 'Weekly',
        HealthPeriod.monthly => 'Monthly',
        HealthPeriod.quarterly => 'Quarterly',
        HealthPeriod.yearly => 'Yearly',
        HealthPeriod.custom => 'Custom',
      };
}

/// Returns inclusive local `(start, end)` calendar days for the given period.
(DateTime, DateTime) periodBounds(
  HealthPeriod period, {
  required DateTime anchor,
  DateTime? customStart,
  DateTime? customEnd,
}) {
  final day = localDay(anchor);
  return switch (period) {
    HealthPeriod.daily => (day, day),
    HealthPeriod.weekly => (
        DateTime(day.year, day.month, day.day - 6),
        day,
      ),
    HealthPeriod.monthly => (
        DateTime(day.year, day.month, 1),
        DateTime(day.year, day.month + 1, 0),
      ),
    HealthPeriod.quarterly => () {
        final qStartMonth = ((day.month - 1) ~/ 3) * 3 + 1;
        return (
          DateTime(day.year, qStartMonth, 1),
          DateTime(day.year, qStartMonth + 3, 0),
        );
      }(),
    HealthPeriod.yearly => (
        DateTime(day.year, 1, 1),
        DateTime(day.year, 12, 31),
      ),
    HealthPeriod.custom => () {
        final s = localDay(customStart ?? day);
        final e = localDay(customEnd ?? s);
        return dayDistance(s, e) < 0 ? (e, s) : (s, e);
      }(),
  };
}

DateTime shiftAnchor(HealthPeriod period, DateTime anchor, int delta) {
  final day = localDay(anchor);
  return switch (period) {
    HealthPeriod.daily => DateTime(day.year, day.month, day.day + delta),
    HealthPeriod.weekly => DateTime(day.year, day.month, day.day + delta * 7),
    HealthPeriod.monthly => DateTime(day.year, day.month + delta, 1),
    HealthPeriod.quarterly => DateTime(day.year, day.month + delta * 3, 1),
    HealthPeriod.yearly => DateTime(day.year + delta, 1, 1),
    HealthPeriod.custom => day,
  };
}

enum HealthTone { normal, elevated, high, low }

typedef HealthStatus = ({String label, HealthTone tone});
typedef ReferenceRange = ({String label, String range, HealthTone tone});

const List<ReferenceRange> bpStandardRanges = [
  (label: 'Low', range: '< 90 / < 60 mmHg', tone: HealthTone.low),
  (label: 'Normal', range: '< 120 / < 80 mmHg', tone: HealthTone.normal),
  (label: 'Elevated', range: '120-129 / < 80 mmHg', tone: HealthTone.elevated),
  (
    label: 'High (Stage 1)',
    range: '130-139 / 80-89 mmHg',
    tone: HealthTone.elevated,
  ),
  (label: 'High (Stage 2)', range: '>= 140 / >= 90 mmHg', tone: HealthTone.high),
  (label: 'High (Urgent)', range: '>= 180 / >= 120 mmHg', tone: HealthTone.high),
];

List<ReferenceRange> sugarStandardRanges(String unit, {required bool fasting}) {
  if (unit == 'mmol/L') {
    return fasting
        ? const [
            (label: 'Low', range: '< 3.9 mmol/L', tone: HealthTone.low),
            (label: 'Normal', range: '3.9-5.5 mmol/L', tone: HealthTone.normal),
            (label: 'Elevated', range: '5.6-6.9 mmol/L', tone: HealthTone.elevated),
            (label: 'High', range: '>= 7.0 mmol/L', tone: HealthTone.high),
          ]
        : const [
            (label: 'Low', range: '< 3.9 mmol/L', tone: HealthTone.low),
            (label: 'Normal', range: '3.9-7.7 mmol/L', tone: HealthTone.normal),
            (label: 'Elevated', range: '7.8-11.0 mmol/L', tone: HealthTone.elevated),
            (label: 'High', range: '>= 11.1 mmol/L', tone: HealthTone.high),
          ];
  }
  return fasting
      ? const [
          (label: 'Low', range: '< 70 mg/dL', tone: HealthTone.low),
          (label: 'Normal', range: '70-99 mg/dL', tone: HealthTone.normal),
          (label: 'Elevated', range: '100-125 mg/dL', tone: HealthTone.elevated),
          (label: 'High', range: '>= 126 mg/dL', tone: HealthTone.high),
        ]
      : const [
          (label: 'Low', range: '< 70 mg/dL', tone: HealthTone.low),
          (label: 'Normal', range: '70-139 mg/dL', tone: HealthTone.normal),
          (label: 'Elevated', range: '140-199 mg/dL', tone: HealthTone.elevated),
          (label: 'High', range: '>= 200 mg/dL', tone: HealthTone.high),
        ];
}

HealthStatus bpStatus(int systolic, int diastolic) {
  if (systolic < 90 || diastolic < 60) {
    return (label: 'Low', tone: HealthTone.low);
  }
  if (systolic >= 180 || diastolic >= 120) {
    return (label: 'High (Urgent)', tone: HealthTone.high);
  }
  if (systolic >= 140 || diastolic >= 90) {
    return (label: 'High (Stage 2)', tone: HealthTone.high);
  }
  if (systolic >= 130 || diastolic >= 80) {
    return (label: 'High (Stage 1)', tone: HealthTone.elevated);
  }
  if (systolic >= 120 && diastolic < 80) {
    return (label: 'Elevated', tone: HealthTone.elevated);
  }
  return (label: 'Normal', tone: HealthTone.normal);
}

HealthStatus sugarStatus(double mgDl, String type) {
  if (mgDl < 70) return (label: 'Low', tone: HealthTone.low);
  final afterMeal = type == 'After Meal';
  if (afterMeal) {
    if (mgDl >= 200) return (label: 'High', tone: HealthTone.high);
    if (mgDl >= 140) return (label: 'Elevated', tone: HealthTone.elevated);
    return (label: 'Normal', tone: HealthTone.normal);
  }
  if (type == 'Fasting') {
    if (mgDl >= 126) return (label: 'High', tone: HealthTone.high);
    if (mgDl >= 100) return (label: 'Elevated', tone: HealthTone.elevated);
    return (label: 'Normal', tone: HealthTone.normal);
  }
  if (mgDl >= 200) return (label: 'High', tone: HealthTone.high);
  if (mgDl >= 140) return (label: 'Elevated', tone: HealthTone.elevated);
  return (label: 'Normal', tone: HealthTone.normal);
}

class BpStats {
  const BpStats({
    required this.count,
    required this.latest,
    required this.avgSys,
    required this.avgDia,
    required this.minSys,
    required this.maxSys,
    required this.minDia,
    required this.maxDia,
    this.avgPulse,
  });

  final int count;
  final Data latest;
  final double avgSys;
  final double avgDia;
  final int minSys;
  final int maxSys;
  final int minDia;
  final int maxDia;
  final double? avgPulse;

  static BpStats? compute(List<Data> records) {
    final bp = records.where((r) => r['kind'] == 'bp').toList()
      ..sort((a, b) =>
          (b['recorded_at'] as int).compareTo(a['recorded_at'] as int));
    if (bp.isEmpty) return null;
    var sumSys = 0, sumDia = 0, sumPulse = 0, pulseCount = 0;
    var minSys = bp.first['systolic'] as int;
    var maxSys = minSys;
    var minDia = bp.first['diastolic'] as int;
    var maxDia = minDia;
    for (final r in bp) {
      final s = r['systolic'] as int;
      final d = r['diastolic'] as int;
      sumSys += s;
      sumDia += d;
      if (s < minSys) minSys = s;
      if (s > maxSys) maxSys = s;
      if (d < minDia) minDia = d;
      if (d > maxDia) maxDia = d;
      final p = r['pulse'] as int?;
      if (p != null) {
        sumPulse += p;
        pulseCount++;
      }
    }
    return BpStats(
      count: bp.length,
      latest: bp.first,
      avgSys: sumSys / bp.length,
      avgDia: sumDia / bp.length,
      minSys: minSys,
      maxSys: maxSys,
      minDia: minDia,
      maxDia: maxDia,
      avgPulse: pulseCount == 0 ? null : sumPulse / pulseCount,
    );
  }
}

class SugarStats {
  const SugarStats({
    required this.count,
    required this.latest,
    required this.latestValue,
    required this.avg,
    required this.min,
    required this.max,
    required this.unit,
  });

  final int count;
  final Data latest;
  final double latestValue;
  final double avg;
  final double min;
  final double max;
  final String unit;

  static SugarStats? compute(List<Data> records, String displayUnit) {
    final sugar = records.where((r) => r['kind'] == 'sugar').toList()
      ..sort((a, b) =>
          (b['recorded_at'] as int).compareTo(a['recorded_at'] as int));
    if (sugar.isEmpty) return null;
    final values = sugar.map((r) => glucoseInUnit(r, displayUnit)).toList();
    var sum = 0.0, minV = values.first, maxV = values.first;
    for (final v in values) {
      sum += v;
      if (v < minV) minV = v;
      if (v > maxV) maxV = v;
    }
    return SugarStats(
      count: sugar.length,
      latest: sugar.first,
      latestValue: values.first,
      avg: sum / values.length,
      min: minV,
      max: maxV,
      unit: displayUnit,
    );
  }
}

class ChartPoint {
  const ChartPoint({
    required this.label,
    required this.primary,
    this.secondary,
    required this.detail,
  });

  final String label;
  final double primary;
  final double? secondary;
  final String detail;
}

String _shortMonth(int month) => const [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ][month - 1];

String _bucketKey(DateTime dt, HealthPeriod period) => switch (period) {
      HealthPeriod.daily =>
        '${dt.hour.toString().padLeft(2, '0')}:${dt.minute.toString().padLeft(2, '0')}',
      HealthPeriod.weekly => '${dt.day} ${_shortMonth(dt.month)}',
      HealthPeriod.monthly => '${dt.day}',
      HealthPeriod.quarterly => _shortMonth(dt.month),
      HealthPeriod.yearly => _shortMonth(dt.month),
      HealthPeriod.custom => '${dt.day}/${dt.month}',
    };

List<ChartPoint> buildBpChart(List<Data> records, HealthPeriod period) {
  final bp = records.where((r) => r['kind'] == 'bp').toList()
    ..sort((a, b) =>
        (a['recorded_at'] as int).compareTo(b['recorded_at'] as int));
  if (bp.isEmpty) return const [];
  if (period == HealthPeriod.daily) {
    return [
      for (final r in bp)
        () {
          final dt =
              DateTime.fromMillisecondsSinceEpoch(r['recorded_at'] as int);
          final sys = r['systolic'] as int;
          final dia = r['diastolic'] as int;
          final label = _bucketKey(dt, period);
          return ChartPoint(
            label: label,
            primary: sys.toDouble(),
            secondary: dia.toDouble(),
            detail: '$label · $sys/$dia mmHg',
          );
        }(),
    ];
  }
  final groups = <String, List<Data>>{};
  for (final r in bp) {
    final dt = DateTime.fromMillisecondsSinceEpoch(r['recorded_at'] as int);
    groups.putIfAbsent(_bucketKey(dt, period), () => []).add(r);
  }
  return [
    for (final e in groups.entries)
      () {
        final avgSys = e.value
                .map((r) => (r['systolic'] as int).toDouble())
                .reduce((a, b) => a + b) /
            e.value.length;
        final avgDia = e.value
                .map((r) => (r['diastolic'] as int).toDouble())
                .reduce((a, b) => a + b) /
            e.value.length;
        return ChartPoint(
          label: e.key,
          primary: avgSys,
          secondary: avgDia,
          detail:
              '${e.key} · ${avgSys.round()}/${avgDia.round()} mmHg (${e.value.length})',
        );
      }(),
  ];
}

List<ChartPoint> buildSugarChart(
  List<Data> records,
  HealthPeriod period,
  String displayUnit,
) {
  final sugar = records.where((r) => r['kind'] == 'sugar').toList()
    ..sort((a, b) =>
        (a['recorded_at'] as int).compareTo(b['recorded_at'] as int));
  if (sugar.isEmpty) return const [];
  if (period == HealthPeriod.daily) {
    return [
      for (final r in sugar)
        () {
          final dt =
              DateTime.fromMillisecondsSinceEpoch(r['recorded_at'] as int);
          final value = glucoseInUnit(r, displayUnit);
          final label = _bucketKey(dt, period);
          return ChartPoint(
            label: label,
            primary: value,
            detail:
                '$label · ${formatGlucose(value, displayUnit)} $displayUnit',
          );
        }(),
    ];
  }
  final groups = <String, List<double>>{};
  for (final r in sugar) {
    final dt = DateTime.fromMillisecondsSinceEpoch(r['recorded_at'] as int);
    groups
        .putIfAbsent(_bucketKey(dt, period), () => [])
        .add(glucoseInUnit(r, displayUnit));
  }
  return [
    for (final e in groups.entries)
      () {
        final avg = e.value.reduce((a, b) => a + b) / e.value.length;
        return ChartPoint(
          label: e.key,
          primary: avg,
          detail:
              '${e.key} · ${formatGlucose(avg, displayUnit)} $displayUnit (${e.value.length})',
        );
      }(),
  ];
}
