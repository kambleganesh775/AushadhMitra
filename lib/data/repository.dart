import 'dart:convert';
import 'package:drift/drift.dart';
import 'database.dart';
import 'health.dart';
import 'schedule.dart';

typedef Data = Map<String, dynamic>;

class Repository {
  final AppDatabase db;
  Repository(this.db);

  List<Variable> _vars(List<Object> args) => args.map((v) {
    if (v is int) return Variable<int>(v);
    if (v is double) return Variable<double>(v);
    return Variable<String>(v as String);
  }).toList();

  Future<List<Data>> query(String sql, [List<Object> args = const []]) async =>
      (await db.customSelect(sql, variables: _vars(args)).get())
          .map((r) => r.data).toList();

  Future<List<Data>> patients() => query('SELECT * FROM patients ORDER BY id');
  Future<List<Data>> medicines([int? patient]) => patient == null
      ? query('SELECT * FROM medicines ORDER BY id')
      : query('SELECT * FROM medicines WHERE patient=? ORDER BY id', [patient]);

  Future<List<Data>> inventory(int patient) => query('''
    SELECT m.*, r.day AS restock_day, r.amount AS restock_amount
    FROM medicines AS m
    LEFT JOIN restocks AS r ON r.id = (
      SELECT id FROM restocks WHERE medicine = m.id ORDER BY id DESC LIMIT 1
    )
    WHERE m.patient = ? ORDER BY m.id
  ''', [patient]);

  Future<List<Data>> restocksFor(int medicine) => query(
    'SELECT * FROM restocks WHERE medicine=? ORDER BY id DESC', [medicine]);

  Future<void> addPatient(String name) async {
    if (name.trim().isEmpty) throw ArgumentError('Name required');
    await db.customStatement('INSERT INTO patients(name) VALUES (?)', [name.trim()]);
  }

  Future<void> addMedicine({
    required int patient, required String name, required String dose,
    required double quantity, required String unit, required double stock,
    required double low, required DateTime start, DateTime? end,
    required String frequency, required List<String> times, String instructions = '',
  }) async {
    if (name.trim().isEmpty || dose.trim().isEmpty || unit.trim().isEmpty ||
        !quantity.isFinite || quantity <= 0 || !stock.isFinite || stock < 0 ||
        !low.isFinite || low < 0 || (end != null && dayDistance(start, end) < 0) ||
        !['Daily', 'Alternate days', 'Weekly'].contains(frequency) ||
        times.isEmpty || times.length > 24 || times.toSet().length != times.length ||
        times.any((t) => !RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$').hasMatch(t))) {
      throw ArgumentError('Invalid medicine');
    }
    final sorted = [...times]..sort();
    await db.customStatement(
      'INSERT INTO medicines(patient,name,dose,quantity,unit,stock,low,start,end,frequency,times,instructions,created) VALUES (?,?,?,?,?,?,?,?,?,?,?,?,?)',
      [patient, name.trim(), dose.trim(), quantity, unit.trim(), stock, low,
        dayKey(start), end == null ? null : dayKey(end), frequency, jsonEncode(sorted),
        instructions.trim(), dayKey(DateTime.now())],
    );
    await ensureToday();
  }

  Future<void> updateMedicine({
    required int id,
    double? originalStock,
    required String name,
    required String dose,
    required double quantity,
    required String unit,
    required double stock,
    required double low,
    required DateTime start,
    DateTime? end,
    required String frequency,
    required List<String> times,
    String instructions = '',
  }) async {
    if (name.trim().isEmpty || dose.trim().isEmpty || unit.trim().isEmpty ||
        !quantity.isFinite || quantity <= 0 || !stock.isFinite || stock < 0 ||
        !low.isFinite || low < 0 || (end != null && dayDistance(start, end) < 0) ||
        !['Daily', 'Alternate days', 'Weekly'].contains(frequency) ||
        times.isEmpty || times.length > 24 || times.toSet().length != times.length ||
        times.any((t) => !RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$').hasMatch(t))) {
      throw ArgumentError('Invalid medicine');
    }
    final sorted = [...times]..sort();
    final today = localDay(DateTime.now());
    final yesterday = DateTime(today.year, today.month, today.day - 1);
    await db.transaction(() async {
      // An alarm can change stock while the edit form is open.
      final current = await query(
        'SELECT stock FROM medicines WHERE id=? AND archived_at IS NULL', [id]);
      if (current.isEmpty) throw StateError('Medicine is no longer active');
      final available = (current.single['stock'] as num).toDouble();
      if (originalStock != null && stock != originalStock && available != originalStock) {
        throw StateError('Stock changed during editing');
      }
      await db.customStatement(
        'UPDATE medicines SET name=?,dose=?,quantity=?,unit=?,stock=?,low=?,start=?,end=?,frequency=?,times=?,instructions=?,generated_until=? WHERE id=? AND archived_at IS NULL',
        [
          name.trim(),
          dose.trim(),
          quantity,
          unit.trim(),
          stock == originalStock ? available : stock,
          low,
          dayKey(start),
          end == null ? null : dayKey(end),
          frequency,
          jsonEncode(sorted),
          instructions.trim(),
          dayKey(yesterday),
          id,
        ],
      );
      // Replace all pending doses from today onward while preserving Taken/Skipped history.
      await db.customStatement(
        "DELETE FROM doses WHERE medicine=? AND status='Pending' AND day>=?",
        [id, dayKey(today)],
      );
    });
    await ensureToday();
  }

  Future<void> ensureToday() async {
    final today = localDay(DateTime.now());
    await db.transaction(() async {
      for (final m in await medicines()) {
        final start = DateTime.parse(m['start'] as String);
        final created = DateTime.parse(m['created'] as String);
        final end = m['end'] == null ? null : DateTime.parse(m['end'] as String);
        var day = dayDistance(start, created) > 0 ? created : start;
        final watermark = m['generated_until'] as String?;
        if (watermark != null) {
          final w = DateTime.parse(watermark);
          final next = DateTime(w.year, w.month, w.day + 1);
          if (dayDistance(day, next) > 0) day = next;
        }
        while (dayDistance(day, today) >= 0 &&
            (end == null || dayDistance(day, end) >= 0)) {
          if (occurs(day: day, start: start, created: created, end: end,
              frequency: m['frequency'] as String)) {
            for (final time in (jsonDecode(m['times'] as String) as List).cast<String>()) {
              final due = doseDateTime(day, time).millisecondsSinceEpoch;
              if (m['archived_at'] != null && due >= (m['archived_at'] as int)) continue;
              await db.customStatement(
                'INSERT OR IGNORE INTO doses(dose_key,medicine,patient,name,label,quantity,unit,due,day,time) VALUES (?,?,?,?,?,?,?,?,?,?)',
                ['${m['id']}|${dayKey(day)}|$time', m['id'], m['patient'], m['name'],
                  m['dose'], m['quantity'], m['unit'], due, dayKey(day), time],
              );
            }
          }
          await db.customStatement('UPDATE medicines SET generated_until=? WHERE id=?', [dayKey(day), m['id']]);
          day = DateTime(day.year, day.month, day.day + 1);
        }
      }
    });
  }

  Future<List<Data>> doses(int patient, DateTime day) => query(
    'SELECT * FROM doses WHERE patient=? AND day=? ORDER BY due', [patient, dayKey(day)]);

  Future<List<Data>> pendingAlarm(String key) => query('''
    SELECT d.*, m.instructions, p.name AS patient_name FROM doses d
    JOIN medicines m ON m.id=d.medicine JOIN patients p ON p.id=d.patient
    WHERE d.dose_key=? AND d.status='Pending' AND m.archived_at IS NULL
    AND d.due<=?
  ''', [key, DateTime.now().millisecondsSinceEpoch]);

  Future<void> mark(String key, String status) async {
    if (!['Pending', 'Taken', 'Skipped'].contains(status)) throw ArgumentError('Invalid status');
    await db.transaction(() async {
      final rows = await query('SELECT * FROM doses WHERE dose_key=?', [key]);
      if (rows.isEmpty) return;
      final d = rows.first;
      if (d['status'] == status) return;
      if (d['status'] != 'Pending' && status != 'Pending') {
        throw StateError('Undo the previous record first');
      }
      if ((d['deducted'] as num) > 0) {
        await db.customStatement('UPDATE medicines SET stock=stock+? WHERE id=?',
            [d['deducted'], d['medicine']]);
      }
      double deducted = 0;
      if (status == 'Taken') {
        final m = (await query('SELECT stock FROM medicines WHERE id=?', [d['medicine'] as int])).first;
        final stock = (m['stock'] as num).toDouble();
        final qty = (d['quantity'] as num).toDouble();
        deducted = stock < qty ? stock : qty;
        if (deducted < 0) deducted = 0;
        await db.customStatement('UPDATE medicines SET stock=stock-? WHERE id=?', [deducted, d['medicine']]);
      }
      await db.customStatement('UPDATE doses SET status=?,taken_at=?,deducted=? WHERE dose_key=?',
        [status, status == 'Taken' ? DateTime.now().millisecondsSinceEpoch : null, deducted, key]);
    });
  }

  Future<void> stock(int id, double value, {required bool replace}) async {
    if (!value.isFinite || value < 0 || (!replace && value == 0)) throw ArgumentError('Invalid stock');
    await db.transaction(() async {
      final changed = await db.customUpdate(
        replace
            ? 'UPDATE medicines SET stock=? WHERE id=? AND archived_at IS NULL'
            : 'UPDATE medicines SET stock=stock+? WHERE id=? AND archived_at IS NULL AND stock<=?',
        variables: _vars([value, id, if (!replace) double.maxFinite - value]),
      );
      if (changed != 1) throw StateError('Cannot update medicine quantity');
      // Editing the total is a correction, not a delivery.
      if (!replace) {
        await db.customStatement(
          'INSERT INTO restocks(medicine,day,amount) VALUES (?,?,?)',
          [id, dayKey(DateTime.now()), value],
        );
      }
    });
  }

  Future<void> clearDiary() => db.transaction(() async {
    for (final table in ['health_records', 'restocks', 'doses', 'medicines', 'patients']) {
      await db.customStatement('DELETE FROM $table');
    }
    // Keep medicine IDs monotonic so old notification payloads cannot be reused.
    await db.customStatement("INSERT INTO patients(id,name) VALUES (1,'My profile')");
  });

  Future<void> archive(int id) async {
    await ensureToday();
    final now = DateTime.now().millisecondsSinceEpoch;
    await db.transaction(() async {
      await db.customStatement('UPDATE medicines SET archived_at=? WHERE id=? AND archived_at IS NULL', [now, id]);
      await db.customStatement("DELETE FROM doses WHERE medicine=? AND status='Pending' AND due>=?", [id, now]);
    });
  }

  Future<void> deleteMedicine(int id) => db.transaction(() async {
    await db.customStatement('DELETE FROM restocks WHERE medicine=?', [id]);
    await db.customStatement('DELETE FROM doses WHERE medicine=?', [id]);
    await db.customStatement('DELETE FROM medicines WHERE id=?', [id]);
  });

  // ---- Health Tracking (Blood Pressure & Blood Sugar) ----

  Future<List<Data>> healthRecordsFor(
    int patient, {
    DateTime? start,
    DateTime? end,
  }) {
    final filters = [
      'patient=?',
      if (start != null) 'day>=?',
      if (end != null) 'day<=?',
    ];
    return query(
      'SELECT * FROM health_records WHERE ${filters.join(" AND ")} ORDER BY recorded_at DESC, id DESC',
      [patient, if (start != null) dayKey(start), if (end != null) dayKey(end)],
    );
  }

  void _validateBp(int systolic, int diastolic, int? pulse) {
    if (systolic < 40 || systolic > 300 || diastolic < 20 || diastolic > 200 ||
        diastolic >= systolic) {
      throw ArgumentError('Invalid blood pressure reading');
    }
    if (pulse != null && (pulse < 25 || pulse > 250)) {
      throw ArgumentError('Invalid pulse rate');
    }
  }

  void _validateSugar(double glucose, String unit, String type) {
    if (!sugarUnits.contains(unit) || !sugarTypes.contains(type) ||
        !glucose.isFinite || glucose <= 0) {
      throw ArgumentError('Invalid blood sugar reading');
    }
    final mgDl = unit == 'mmol/L' ? mmolLToMgDl(glucose) : glucose;
    if (mgDl < 20 || mgDl > 800) {
      throw ArgumentError('Blood sugar reading out of range');
    }
  }

  Future<void> saveBpRecord({
    int? id,
    required int patient,
    required int systolic,
    required int diastolic,
    int? pulse,
    required DateTime recordedAt,
    String notes = '',
  }) async {
    _validateBp(systolic, diastolic, pulse);
    final ts = recordedAt.millisecondsSinceEpoch;
    final day = dayKey(recordedAt);
    final trimmed = notes.trim();
    if (id == null) {
      await db.customStatement(
        'INSERT INTO health_records(patient,kind,recorded_at,day,systolic,diastolic,pulse,notes) VALUES (?,?,?,?,?,?,?,?)',
        [patient, 'bp', ts, day, systolic, diastolic, pulse, trimmed],
      );
    } else {
      final changed = await db.customUpdate(
        "UPDATE health_records SET recorded_at=?,day=?,systolic=?,diastolic=?,pulse=?,notes=? WHERE id=? AND patient=? AND kind='bp'",
        variables: [
          ..._vars([ts, day, systolic, diastolic]),
          Variable<int>(pulse),
          ..._vars([trimmed, id, patient]),
        ],
      );
      if (changed != 1) throw StateError('Blood pressure record not found');
    }
  }

  Future<void> saveSugarRecord({
    int? id,
    required int patient,
    required double glucose,
    required String unit,
    required String type,
    required DateTime recordedAt,
    String notes = '',
  }) async {
    _validateSugar(glucose, unit, type);
    final ts = recordedAt.millisecondsSinceEpoch;
    final day = dayKey(recordedAt);
    final trimmed = notes.trim();
    if (id == null) {
      await db.customUpdate(
        'INSERT INTO health_records(patient,kind,recorded_at,day,glucose,glucose_unit,glucose_type,notes) VALUES (?,?,?,?,?,?,?,?)',
        variables: [
          Variable<int>(patient),
          const Variable<String>('sugar'),
          Variable<int>(ts),
          Variable<String>(day),
          Variable<double>(glucose),
          Variable<String>(unit),
          Variable<String>(type),
          Variable<String>(trimmed),
        ],
      );
    } else {
      final changed = await db.customUpdate(
        "UPDATE health_records SET recorded_at=?,day=?,glucose=?,glucose_unit=?,glucose_type=?,notes=? WHERE id=? AND patient=? AND kind='sugar'",
        variables: [
          Variable<int>(ts),
          Variable<String>(day),
          Variable<double>(glucose),
          Variable<String>(unit),
          Variable<String>(type),
          Variable<String>(trimmed),
          Variable<int>(id),
          Variable<int>(patient),
        ],
      );
      if (changed != 1) throw StateError('Blood sugar record not found');
    }
  }

  Future<void> deleteHealthRecord(int id, int patient) => db.customUpdate(
        'DELETE FROM health_records WHERE id=? AND patient=?',
        variables: [Variable<int>(id), Variable<int>(patient)],
      );

  // Future notification candidates are calculated without writing future intake records.
  Future<List<Data>> upcoming({int days = 14, int limit = 48}) async {
    final now = DateTime.now();
    final candidates = <Data>[];
    for (final m in await medicines()) {
      if (m['archived_at'] != null) continue;
      final start = DateTime.parse(m['start'] as String);
      final created = DateTime.parse(m['created'] as String);
      final end = m['end'] == null ? null : DateTime.parse(m['end'] as String);
      final times = (jsonDecode(m['times'] as String) as List).cast<String>();
      final today = localDay(now);
      final base = dayDistance(today, start) > 0 ? localDay(start) : today;
      for (var i = 0; i < days; i++) {
        final day = DateTime(base.year, base.month, base.day + i);
        if (!occurs(day: day, start: start, created: created, end: end,
            frequency: m['frequency'] as String)) {
          continue;
        }
        for (final t in times) {
          final due = doseDateTime(day, t);
          if (!due.isAfter(now)) continue;
          final key = '${m['id']}|${dayKey(day)}|$t';
          final existing = await query('SELECT status FROM doses WHERE dose_key=?', [key]);
          if (existing.isNotEmpty && existing.first['status'] != 'Pending') continue;
          candidates.add({'key': key, 'name': m['name'],
            'label': m['dose'], 'due': due.millisecondsSinceEpoch});
        }
      }
    }
    candidates.sort((a, b) => (a['due'] as int).compareTo(b['due'] as int));
    return candidates.take(limit).toList();
  }

  static const columns = <String, List<String>>{
    'patients': ['id', 'name'],
    'medicines': ['id','patient','name','dose','quantity','unit','stock','low','start','end',
      'frequency','times','instructions','created','archived_at','generated_until'],
    'restocks': ['id', 'medicine', 'day', 'amount'],
    'doses': ['dose_key','medicine','patient','name','label','quantity','unit','due','day',
      'time','status','taken_at','deducted'],
    'health_records': ['id','patient','kind','recorded_at','day','systolic','diastolic',
      'pulse','glucose','glucose_unit','glucose_type','notes'],
  };

  Future<Map<String, dynamic>> exportData() async => db.transaction(() async {
    final result = <String, dynamic>{'version': 3};
    for (final table in columns.keys) {
      result[table] = await query('SELECT * FROM $table');
    }
    return result;
  });

  Future<void> restoreData(Map<String, dynamic> data) async {
    if (data['version'] == 1) {
      // Older backups have quantities but no record of individual refills or health records.
      data = {...data, 'restocks': const [], 'health_records': const []};
    } else if (data['version'] == 2) {
      data = {...data, 'health_records': const []};
    } else if (data['version'] != 3) {
      throw FormatException('Unsupported backup');
    }
    DateTime readDay(Object? value) {
      final date = value is String ? DateTime.tryParse(value) : null;
      if (date == null || dayKey(date) != value) {
        throw const FormatException('Invalid calendar date');
      }
      return date;
    }

    bool validTimestamp(Object? value) =>
        value is int && value >= -8640000000000000 && value <= 8640000000000000;

    final owners = <int, int>{};
    for (final entry in columns.entries) {
      final rows = data[entry.key];
      if (rows is! List || rows.length > 100000) throw FormatException('Invalid table');
      for (final raw in rows) {
        if (raw is! Map || entry.value.any((c) => !raw.containsKey(c))) {
          throw FormatException('Invalid row');
        }
        if (entry.key == 'patients' &&
            (raw['id'] is! int || raw['id'] <= 0 || raw['name'] is! String ||
             (raw['name'] as String).trim().isEmpty)) {
          throw FormatException('Invalid patient');
        }
        if (entry.key == 'medicines') {
          if (raw['id'] is! int || raw['patient'] is! int ||
              raw['quantity'] is! num || raw['stock'] is! num || raw['low'] is! num ||
              !(raw['quantity'] as num).isFinite || !(raw['stock'] as num).isFinite ||
              !(raw['low'] as num).isFinite) {
            throw FormatException('Invalid medicine values');
          }
          final start = readDay(raw['start']);
          final created = readDay(raw['created']);
          if (raw['id'] <= 0 ||
              (raw['archived_at'] != null && !validTimestamp(raw['archived_at']))) {
            throw const FormatException('Invalid medicine identity or archive date');
          }
          owners[raw['id'] as int] = raw['patient'] as int;
          // Allow 1 day tolerance so a backup created in an ahead timezone can restore cleanly.
          if (start.year < 1970 || created.year < 1970 ||
              created.isAfter(DateTime.now().add(const Duration(days: 1))) ||
              raw['name'] is! String || raw['dose'] is! String || raw['unit'] is! String ||
              raw['instructions'] is! String) {
            throw FormatException('Invalid medicine fields');
          }
          if (raw['end'] != null && dayDistance(start, readDay(raw['end'])) < 0) {
            throw FormatException('Invalid end date');
          }
          if (raw['generated_until'] != null) readDay(raw['generated_until']);
          if (!['Daily','Alternate days','Weekly'].contains(raw['frequency']) ||
              (raw['quantity'] as num) <= 0 || (raw['stock'] as num) < 0 ||
              (raw['low'] as num) < 0) {
            throw FormatException('Invalid medicine');
          }
          final times = jsonDecode(raw['times'] as String);
          if (times is! List || times.isEmpty || times.length > 24 || times.toSet().length != times.length ||
              times.any((t) => t is! String || !RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$').hasMatch(t))) {
            throw FormatException('Invalid times');
          }
        }
        if (entry.key == 'restocks') {
          final amount = raw['amount'];
          final day = raw['day'];
          final date = day is String ? DateTime.tryParse(day) : null;
          if (raw['id'] is! int || raw['id'] <= 0 || raw['medicine'] is! int ||
              amount is! num || !amount.isFinite || amount <= 0 ||
              date == null || dayKey(date) != day) {
            throw FormatException('Invalid restock');
          }
        }
        if (entry.key == 'doses') {
          if (!['Pending','Taken','Skipped'].contains(raw['status']) ||
              raw['dose_key'] is! String || raw['medicine'] is! int || raw['patient'] is! int ||
              raw['name'] is! String || raw['label'] is! String || raw['unit'] is! String ||
              raw['due'] is! int || raw['quantity'] is! num || raw['deducted'] is! num ||
              !(raw['quantity'] as num).isFinite || (raw['quantity'] as num) <= 0 ||
              !(raw['deducted'] as num).isFinite || (raw['deducted'] as num) < 0 ||
              (raw['deducted'] as num) > (raw['quantity'] as num) ||
              (raw['taken_at'] != null && raw['taken_at'] is! int) ||
              raw['day'] is! String || raw['time'] is! String ||
              !RegExp(r'^([01][0-9]|2[0-3]):[0-5][0-9]$').hasMatch(raw['time'] as String)) {
            throw FormatException('Invalid dose');
          }
          readDay(raw['day']);
          if (owners[raw['medicine']] != raw['patient'] ||
              raw['dose_key'] != "${raw['medicine']}|${raw['day']}|${raw['time']}" ||
              !validTimestamp(raw['due']) ||
              (raw['taken_at'] != null && !validTimestamp(raw['taken_at'])) ||
              (raw['status'] != 'Taken' && (raw['deducted'] != 0 || raw['taken_at'] != null))) {
            throw const FormatException('Inconsistent dose record');
          }
        }
        if (entry.key == 'health_records') {
          if (raw['id'] is! int || raw['id'] <= 0 || raw['patient'] is! int ||
              !['bp', 'sugar'].contains(raw['kind']) ||
              !validTimestamp(raw['recorded_at']) || raw['day'] is! String ||
              raw['notes'] is! String) {
            throw FormatException('Invalid health record');
          }
          readDay(raw['day']);
          if (raw['kind'] == 'bp') {
            if (raw['systolic'] is! int || raw['diastolic'] is! int ||
                (raw['pulse'] != null && raw['pulse'] is! int)) {
              throw FormatException('Invalid BP record');
            }
            _validateBp(raw['systolic'] as int, raw['diastolic'] as int,
                raw['pulse'] as int?);
          } else {
            if (raw['glucose'] is! num || raw['glucose_unit'] is! String ||
                raw['glucose_type'] is! String) {
              throw FormatException('Invalid sugar record');
            }
            _validateSugar((raw['glucose'] as num).toDouble(),
                raw['glucose_unit'] as String, raw['glucose_type'] as String);
          }
        }
      }
    }
    if ((data['patients'] as List).isEmpty) throw FormatException('No patients');
    await db.transaction(() async {
      for (final table in ['health_records','restocks','doses','medicines','patients']) {
        await db.customStatement('DELETE FROM $table');
      }
      for (final entry in columns.entries) {
        final names = entry.value;
        for (final row in data[entry.key] as List) {
          await db.customStatement(
            'INSERT INTO ${entry.key}(${names.join(',')}) VALUES (${List.filled(names.length, '?').join(',')})',
            [for (final name in names) row[name]],
          );
        }
      }
    });
  }
}
