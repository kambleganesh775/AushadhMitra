// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $PatientsTable extends Patients with TableInfo<$PatientsTable, Patient> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $PatientsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, name];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'patients';
  @override
  VerificationContext validateIntegrity(Insertable<Patient> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Patient map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Patient(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
    );
  }

  @override
  $PatientsTable createAlias(String alias) {
    return $PatientsTable(attachedDatabase, alias);
  }
}

class Patient extends DataClass implements Insertable<Patient> {
  final int id;
  final String name;
  const Patient({required this.id, required this.name});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['name'] = Variable<String>(name);
    return map;
  }

  PatientsCompanion toCompanion(bool nullToAbsent) {
    return PatientsCompanion(
      id: Value(id),
      name: Value(name),
    );
  }

  factory Patient.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Patient(
      id: serializer.fromJson<int>(json['id']),
      name: serializer.fromJson<String>(json['name']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'name': serializer.toJson<String>(name),
    };
  }

  Patient copyWith({int? id, String? name}) => Patient(
        id: id ?? this.id,
        name: name ?? this.name,
      );
  Patient copyWithCompanion(PatientsCompanion data) {
    return Patient(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Patient(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Patient && other.id == this.id && other.name == this.name);
}

class PatientsCompanion extends UpdateCompanion<Patient> {
  final Value<int> id;
  final Value<String> name;
  const PatientsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
  });
  PatientsCompanion.insert({
    this.id = const Value.absent(),
    required String name,
  }) : name = Value(name);
  static Insertable<Patient> custom({
    Expression<int>? id,
    Expression<String>? name,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
    });
  }

  PatientsCompanion copyWith({Value<int>? id, Value<String>? name}) {
    return PatientsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('PatientsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name')
          ..write(')'))
        .toString();
  }
}

class $MedicinesTable extends Medicines
    with TableInfo<$MedicinesTable, Medicine> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MedicinesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _patientMeta =
      const VerificationMeta('patient');
  @override
  late final GeneratedColumn<int> patient = GeneratedColumn<int>(
      'patient', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES patients (id)'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _doseMeta = const VerificationMeta('dose');
  @override
  late final GeneratedColumn<String> dose = GeneratedColumn<String>(
      'dose', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
      'quantity', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
      'unit', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _stockMeta = const VerificationMeta('stock');
  @override
  late final GeneratedColumn<double> stock = GeneratedColumn<double>(
      'stock', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _lowMeta = const VerificationMeta('low');
  @override
  late final GeneratedColumn<double> low = GeneratedColumn<double>(
      'low', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _startMeta = const VerificationMeta('start');
  @override
  late final GeneratedColumn<String> start = GeneratedColumn<String>(
      'start', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _endMeta = const VerificationMeta('end');
  @override
  late final GeneratedColumn<String> end = GeneratedColumn<String>(
      'end', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _frequencyMeta =
      const VerificationMeta('frequency');
  @override
  late final GeneratedColumn<String> frequency = GeneratedColumn<String>(
      'frequency', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _timesMeta = const VerificationMeta('times');
  @override
  late final GeneratedColumn<String> times = GeneratedColumn<String>(
      'times', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _instructionsMeta =
      const VerificationMeta('instructions');
  @override
  late final GeneratedColumn<String> instructions = GeneratedColumn<String>(
      'instructions', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _createdMeta =
      const VerificationMeta('created');
  @override
  late final GeneratedColumn<String> created = GeneratedColumn<String>(
      'created', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _archivedAtMeta =
      const VerificationMeta('archivedAt');
  @override
  late final GeneratedColumn<int> archivedAt = GeneratedColumn<int>(
      'archived_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _generatedUntilMeta =
      const VerificationMeta('generatedUntil');
  @override
  late final GeneratedColumn<String> generatedUntil = GeneratedColumn<String>(
      'generated_until', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  @override
  List<GeneratedColumn> get $columns => [
        id,
        patient,
        name,
        dose,
        quantity,
        unit,
        stock,
        low,
        start,
        end,
        frequency,
        times,
        instructions,
        created,
        archivedAt,
        generatedUntil
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'medicines';
  @override
  VerificationContext validateIntegrity(Insertable<Medicine> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('patient')) {
      context.handle(_patientMeta,
          patient.isAcceptableOrUnknown(data['patient']!, _patientMeta));
    } else if (isInserting) {
      context.missing(_patientMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('dose')) {
      context.handle(
          _doseMeta, dose.isAcceptableOrUnknown(data['dose']!, _doseMeta));
    } else if (isInserting) {
      context.missing(_doseMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
          _unitMeta, unit.isAcceptableOrUnknown(data['unit']!, _unitMeta));
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('stock')) {
      context.handle(
          _stockMeta, stock.isAcceptableOrUnknown(data['stock']!, _stockMeta));
    } else if (isInserting) {
      context.missing(_stockMeta);
    }
    if (data.containsKey('low')) {
      context.handle(
          _lowMeta, low.isAcceptableOrUnknown(data['low']!, _lowMeta));
    } else if (isInserting) {
      context.missing(_lowMeta);
    }
    if (data.containsKey('start')) {
      context.handle(
          _startMeta, start.isAcceptableOrUnknown(data['start']!, _startMeta));
    } else if (isInserting) {
      context.missing(_startMeta);
    }
    if (data.containsKey('end')) {
      context.handle(
          _endMeta, end.isAcceptableOrUnknown(data['end']!, _endMeta));
    }
    if (data.containsKey('frequency')) {
      context.handle(_frequencyMeta,
          frequency.isAcceptableOrUnknown(data['frequency']!, _frequencyMeta));
    } else if (isInserting) {
      context.missing(_frequencyMeta);
    }
    if (data.containsKey('times')) {
      context.handle(
          _timesMeta, times.isAcceptableOrUnknown(data['times']!, _timesMeta));
    } else if (isInserting) {
      context.missing(_timesMeta);
    }
    if (data.containsKey('instructions')) {
      context.handle(
          _instructionsMeta,
          instructions.isAcceptableOrUnknown(
              data['instructions']!, _instructionsMeta));
    } else if (isInserting) {
      context.missing(_instructionsMeta);
    }
    if (data.containsKey('created')) {
      context.handle(_createdMeta,
          created.isAcceptableOrUnknown(data['created']!, _createdMeta));
    } else if (isInserting) {
      context.missing(_createdMeta);
    }
    if (data.containsKey('archived_at')) {
      context.handle(
          _archivedAtMeta,
          archivedAt.isAcceptableOrUnknown(
              data['archived_at']!, _archivedAtMeta));
    }
    if (data.containsKey('generated_until')) {
      context.handle(
          _generatedUntilMeta,
          generatedUntil.isAcceptableOrUnknown(
              data['generated_until']!, _generatedUntilMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Medicine map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Medicine(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      patient: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}patient'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      dose: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}dose'])!,
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantity'])!,
      unit: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unit'])!,
      stock: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}stock'])!,
      low: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}low'])!,
      start: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}start'])!,
      end: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}end']),
      frequency: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}frequency'])!,
      times: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}times'])!,
      instructions: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}instructions'])!,
      created: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}created'])!,
      archivedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}archived_at']),
      generatedUntil: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}generated_until']),
    );
  }

  @override
  $MedicinesTable createAlias(String alias) {
    return $MedicinesTable(attachedDatabase, alias);
  }
}

class Medicine extends DataClass implements Insertable<Medicine> {
  final int id;
  final int patient;
  final String name;
  final String dose;
  final double quantity;
  final String unit;
  final double stock;
  final double low;
  final String start;
  final String? end;
  final String frequency;
  final String times;
  final String instructions;
  final String created;
  final int? archivedAt;
  final String? generatedUntil;
  const Medicine(
      {required this.id,
      required this.patient,
      required this.name,
      required this.dose,
      required this.quantity,
      required this.unit,
      required this.stock,
      required this.low,
      required this.start,
      this.end,
      required this.frequency,
      required this.times,
      required this.instructions,
      required this.created,
      this.archivedAt,
      this.generatedUntil});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['patient'] = Variable<int>(patient);
    map['name'] = Variable<String>(name);
    map['dose'] = Variable<String>(dose);
    map['quantity'] = Variable<double>(quantity);
    map['unit'] = Variable<String>(unit);
    map['stock'] = Variable<double>(stock);
    map['low'] = Variable<double>(low);
    map['start'] = Variable<String>(start);
    if (!nullToAbsent || end != null) {
      map['end'] = Variable<String>(end);
    }
    map['frequency'] = Variable<String>(frequency);
    map['times'] = Variable<String>(times);
    map['instructions'] = Variable<String>(instructions);
    map['created'] = Variable<String>(created);
    if (!nullToAbsent || archivedAt != null) {
      map['archived_at'] = Variable<int>(archivedAt);
    }
    if (!nullToAbsent || generatedUntil != null) {
      map['generated_until'] = Variable<String>(generatedUntil);
    }
    return map;
  }

  MedicinesCompanion toCompanion(bool nullToAbsent) {
    return MedicinesCompanion(
      id: Value(id),
      patient: Value(patient),
      name: Value(name),
      dose: Value(dose),
      quantity: Value(quantity),
      unit: Value(unit),
      stock: Value(stock),
      low: Value(low),
      start: Value(start),
      end: end == null && nullToAbsent ? const Value.absent() : Value(end),
      frequency: Value(frequency),
      times: Value(times),
      instructions: Value(instructions),
      created: Value(created),
      archivedAt: archivedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(archivedAt),
      generatedUntil: generatedUntil == null && nullToAbsent
          ? const Value.absent()
          : Value(generatedUntil),
    );
  }

  factory Medicine.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Medicine(
      id: serializer.fromJson<int>(json['id']),
      patient: serializer.fromJson<int>(json['patient']),
      name: serializer.fromJson<String>(json['name']),
      dose: serializer.fromJson<String>(json['dose']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unit: serializer.fromJson<String>(json['unit']),
      stock: serializer.fromJson<double>(json['stock']),
      low: serializer.fromJson<double>(json['low']),
      start: serializer.fromJson<String>(json['start']),
      end: serializer.fromJson<String?>(json['end']),
      frequency: serializer.fromJson<String>(json['frequency']),
      times: serializer.fromJson<String>(json['times']),
      instructions: serializer.fromJson<String>(json['instructions']),
      created: serializer.fromJson<String>(json['created']),
      archivedAt: serializer.fromJson<int?>(json['archivedAt']),
      generatedUntil: serializer.fromJson<String?>(json['generatedUntil']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'patient': serializer.toJson<int>(patient),
      'name': serializer.toJson<String>(name),
      'dose': serializer.toJson<String>(dose),
      'quantity': serializer.toJson<double>(quantity),
      'unit': serializer.toJson<String>(unit),
      'stock': serializer.toJson<double>(stock),
      'low': serializer.toJson<double>(low),
      'start': serializer.toJson<String>(start),
      'end': serializer.toJson<String?>(end),
      'frequency': serializer.toJson<String>(frequency),
      'times': serializer.toJson<String>(times),
      'instructions': serializer.toJson<String>(instructions),
      'created': serializer.toJson<String>(created),
      'archivedAt': serializer.toJson<int?>(archivedAt),
      'generatedUntil': serializer.toJson<String?>(generatedUntil),
    };
  }

  Medicine copyWith(
          {int? id,
          int? patient,
          String? name,
          String? dose,
          double? quantity,
          String? unit,
          double? stock,
          double? low,
          String? start,
          Value<String?> end = const Value.absent(),
          String? frequency,
          String? times,
          String? instructions,
          String? created,
          Value<int?> archivedAt = const Value.absent(),
          Value<String?> generatedUntil = const Value.absent()}) =>
      Medicine(
        id: id ?? this.id,
        patient: patient ?? this.patient,
        name: name ?? this.name,
        dose: dose ?? this.dose,
        quantity: quantity ?? this.quantity,
        unit: unit ?? this.unit,
        stock: stock ?? this.stock,
        low: low ?? this.low,
        start: start ?? this.start,
        end: end.present ? end.value : this.end,
        frequency: frequency ?? this.frequency,
        times: times ?? this.times,
        instructions: instructions ?? this.instructions,
        created: created ?? this.created,
        archivedAt: archivedAt.present ? archivedAt.value : this.archivedAt,
        generatedUntil:
            generatedUntil.present ? generatedUntil.value : this.generatedUntil,
      );
  Medicine copyWithCompanion(MedicinesCompanion data) {
    return Medicine(
      id: data.id.present ? data.id.value : this.id,
      patient: data.patient.present ? data.patient.value : this.patient,
      name: data.name.present ? data.name.value : this.name,
      dose: data.dose.present ? data.dose.value : this.dose,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unit: data.unit.present ? data.unit.value : this.unit,
      stock: data.stock.present ? data.stock.value : this.stock,
      low: data.low.present ? data.low.value : this.low,
      start: data.start.present ? data.start.value : this.start,
      end: data.end.present ? data.end.value : this.end,
      frequency: data.frequency.present ? data.frequency.value : this.frequency,
      times: data.times.present ? data.times.value : this.times,
      instructions: data.instructions.present
          ? data.instructions.value
          : this.instructions,
      created: data.created.present ? data.created.value : this.created,
      archivedAt:
          data.archivedAt.present ? data.archivedAt.value : this.archivedAt,
      generatedUntil: data.generatedUntil.present
          ? data.generatedUntil.value
          : this.generatedUntil,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Medicine(')
          ..write('id: $id, ')
          ..write('patient: $patient, ')
          ..write('name: $name, ')
          ..write('dose: $dose, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('stock: $stock, ')
          ..write('low: $low, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('frequency: $frequency, ')
          ..write('times: $times, ')
          ..write('instructions: $instructions, ')
          ..write('created: $created, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('generatedUntil: $generatedUntil')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
      id,
      patient,
      name,
      dose,
      quantity,
      unit,
      stock,
      low,
      start,
      end,
      frequency,
      times,
      instructions,
      created,
      archivedAt,
      generatedUntil);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Medicine &&
          other.id == this.id &&
          other.patient == this.patient &&
          other.name == this.name &&
          other.dose == this.dose &&
          other.quantity == this.quantity &&
          other.unit == this.unit &&
          other.stock == this.stock &&
          other.low == this.low &&
          other.start == this.start &&
          other.end == this.end &&
          other.frequency == this.frequency &&
          other.times == this.times &&
          other.instructions == this.instructions &&
          other.created == this.created &&
          other.archivedAt == this.archivedAt &&
          other.generatedUntil == this.generatedUntil);
}

class MedicinesCompanion extends UpdateCompanion<Medicine> {
  final Value<int> id;
  final Value<int> patient;
  final Value<String> name;
  final Value<String> dose;
  final Value<double> quantity;
  final Value<String> unit;
  final Value<double> stock;
  final Value<double> low;
  final Value<String> start;
  final Value<String?> end;
  final Value<String> frequency;
  final Value<String> times;
  final Value<String> instructions;
  final Value<String> created;
  final Value<int?> archivedAt;
  final Value<String?> generatedUntil;
  const MedicinesCompanion({
    this.id = const Value.absent(),
    this.patient = const Value.absent(),
    this.name = const Value.absent(),
    this.dose = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unit = const Value.absent(),
    this.stock = const Value.absent(),
    this.low = const Value.absent(),
    this.start = const Value.absent(),
    this.end = const Value.absent(),
    this.frequency = const Value.absent(),
    this.times = const Value.absent(),
    this.instructions = const Value.absent(),
    this.created = const Value.absent(),
    this.archivedAt = const Value.absent(),
    this.generatedUntil = const Value.absent(),
  });
  MedicinesCompanion.insert({
    this.id = const Value.absent(),
    required int patient,
    required String name,
    required String dose,
    required double quantity,
    required String unit,
    required double stock,
    required double low,
    required String start,
    this.end = const Value.absent(),
    required String frequency,
    required String times,
    required String instructions,
    required String created,
    this.archivedAt = const Value.absent(),
    this.generatedUntil = const Value.absent(),
  })  : patient = Value(patient),
        name = Value(name),
        dose = Value(dose),
        quantity = Value(quantity),
        unit = Value(unit),
        stock = Value(stock),
        low = Value(low),
        start = Value(start),
        frequency = Value(frequency),
        times = Value(times),
        instructions = Value(instructions),
        created = Value(created);
  static Insertable<Medicine> custom({
    Expression<int>? id,
    Expression<int>? patient,
    Expression<String>? name,
    Expression<String>? dose,
    Expression<double>? quantity,
    Expression<String>? unit,
    Expression<double>? stock,
    Expression<double>? low,
    Expression<String>? start,
    Expression<String>? end,
    Expression<String>? frequency,
    Expression<String>? times,
    Expression<String>? instructions,
    Expression<String>? created,
    Expression<int>? archivedAt,
    Expression<String>? generatedUntil,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (patient != null) 'patient': patient,
      if (name != null) 'name': name,
      if (dose != null) 'dose': dose,
      if (quantity != null) 'quantity': quantity,
      if (unit != null) 'unit': unit,
      if (stock != null) 'stock': stock,
      if (low != null) 'low': low,
      if (start != null) 'start': start,
      if (end != null) 'end': end,
      if (frequency != null) 'frequency': frequency,
      if (times != null) 'times': times,
      if (instructions != null) 'instructions': instructions,
      if (created != null) 'created': created,
      if (archivedAt != null) 'archived_at': archivedAt,
      if (generatedUntil != null) 'generated_until': generatedUntil,
    });
  }

  MedicinesCompanion copyWith(
      {Value<int>? id,
      Value<int>? patient,
      Value<String>? name,
      Value<String>? dose,
      Value<double>? quantity,
      Value<String>? unit,
      Value<double>? stock,
      Value<double>? low,
      Value<String>? start,
      Value<String?>? end,
      Value<String>? frequency,
      Value<String>? times,
      Value<String>? instructions,
      Value<String>? created,
      Value<int?>? archivedAt,
      Value<String?>? generatedUntil}) {
    return MedicinesCompanion(
      id: id ?? this.id,
      patient: patient ?? this.patient,
      name: name ?? this.name,
      dose: dose ?? this.dose,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      stock: stock ?? this.stock,
      low: low ?? this.low,
      start: start ?? this.start,
      end: end ?? this.end,
      frequency: frequency ?? this.frequency,
      times: times ?? this.times,
      instructions: instructions ?? this.instructions,
      created: created ?? this.created,
      archivedAt: archivedAt ?? this.archivedAt,
      generatedUntil: generatedUntil ?? this.generatedUntil,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (patient.present) {
      map['patient'] = Variable<int>(patient.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (dose.present) {
      map['dose'] = Variable<String>(dose.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (stock.present) {
      map['stock'] = Variable<double>(stock.value);
    }
    if (low.present) {
      map['low'] = Variable<double>(low.value);
    }
    if (start.present) {
      map['start'] = Variable<String>(start.value);
    }
    if (end.present) {
      map['end'] = Variable<String>(end.value);
    }
    if (frequency.present) {
      map['frequency'] = Variable<String>(frequency.value);
    }
    if (times.present) {
      map['times'] = Variable<String>(times.value);
    }
    if (instructions.present) {
      map['instructions'] = Variable<String>(instructions.value);
    }
    if (created.present) {
      map['created'] = Variable<String>(created.value);
    }
    if (archivedAt.present) {
      map['archived_at'] = Variable<int>(archivedAt.value);
    }
    if (generatedUntil.present) {
      map['generated_until'] = Variable<String>(generatedUntil.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MedicinesCompanion(')
          ..write('id: $id, ')
          ..write('patient: $patient, ')
          ..write('name: $name, ')
          ..write('dose: $dose, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('stock: $stock, ')
          ..write('low: $low, ')
          ..write('start: $start, ')
          ..write('end: $end, ')
          ..write('frequency: $frequency, ')
          ..write('times: $times, ')
          ..write('instructions: $instructions, ')
          ..write('created: $created, ')
          ..write('archivedAt: $archivedAt, ')
          ..write('generatedUntil: $generatedUntil')
          ..write(')'))
        .toString();
  }
}

class $DosesTable extends Doses with TableInfo<$DosesTable, Dose> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $DosesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _doseKeyMeta =
      const VerificationMeta('doseKey');
  @override
  late final GeneratedColumn<String> doseKey = GeneratedColumn<String>(
      'dose_key', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _medicineMeta =
      const VerificationMeta('medicine');
  @override
  late final GeneratedColumn<int> medicine = GeneratedColumn<int>(
      'medicine', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES medicines (id)'));
  static const VerificationMeta _patientMeta =
      const VerificationMeta('patient');
  @override
  late final GeneratedColumn<int> patient = GeneratedColumn<int>(
      'patient', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES patients (id)'));
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
      'name', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _labelMeta = const VerificationMeta('label');
  @override
  late final GeneratedColumn<String> label = GeneratedColumn<String>(
      'label', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _quantityMeta =
      const VerificationMeta('quantity');
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
      'quantity', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  static const VerificationMeta _unitMeta = const VerificationMeta('unit');
  @override
  late final GeneratedColumn<String> unit = GeneratedColumn<String>(
      'unit', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _dueMeta = const VerificationMeta('due');
  @override
  late final GeneratedColumn<int> due = GeneratedColumn<int>(
      'due', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
      'day', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _timeMeta = const VerificationMeta('time');
  @override
  late final GeneratedColumn<String> time = GeneratedColumn<String>(
      'time', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
      'status', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant('Pending'));
  static const VerificationMeta _takenAtMeta =
      const VerificationMeta('takenAt');
  @override
  late final GeneratedColumn<int> takenAt = GeneratedColumn<int>(
      'taken_at', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _deductedMeta =
      const VerificationMeta('deducted');
  @override
  late final GeneratedColumn<double> deducted = GeneratedColumn<double>(
      'deducted', aliasedName, false,
      type: DriftSqlType.double,
      requiredDuringInsert: false,
      defaultValue: const Constant(0.0));
  @override
  List<GeneratedColumn> get $columns => [
        doseKey,
        medicine,
        patient,
        name,
        label,
        quantity,
        unit,
        due,
        day,
        time,
        status,
        takenAt,
        deducted
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'doses';
  @override
  VerificationContext validateIntegrity(Insertable<Dose> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('dose_key')) {
      context.handle(_doseKeyMeta,
          doseKey.isAcceptableOrUnknown(data['dose_key']!, _doseKeyMeta));
    } else if (isInserting) {
      context.missing(_doseKeyMeta);
    }
    if (data.containsKey('medicine')) {
      context.handle(_medicineMeta,
          medicine.isAcceptableOrUnknown(data['medicine']!, _medicineMeta));
    } else if (isInserting) {
      context.missing(_medicineMeta);
    }
    if (data.containsKey('patient')) {
      context.handle(_patientMeta,
          patient.isAcceptableOrUnknown(data['patient']!, _patientMeta));
    } else if (isInserting) {
      context.missing(_patientMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
          _nameMeta, name.isAcceptableOrUnknown(data['name']!, _nameMeta));
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('label')) {
      context.handle(
          _labelMeta, label.isAcceptableOrUnknown(data['label']!, _labelMeta));
    } else if (isInserting) {
      context.missing(_labelMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(_quantityMeta,
          quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta));
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('unit')) {
      context.handle(
          _unitMeta, unit.isAcceptableOrUnknown(data['unit']!, _unitMeta));
    } else if (isInserting) {
      context.missing(_unitMeta);
    }
    if (data.containsKey('due')) {
      context.handle(
          _dueMeta, due.isAcceptableOrUnknown(data['due']!, _dueMeta));
    } else if (isInserting) {
      context.missing(_dueMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
          _dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('time')) {
      context.handle(
          _timeMeta, time.isAcceptableOrUnknown(data['time']!, _timeMeta));
    } else if (isInserting) {
      context.missing(_timeMeta);
    }
    if (data.containsKey('status')) {
      context.handle(_statusMeta,
          status.isAcceptableOrUnknown(data['status']!, _statusMeta));
    }
    if (data.containsKey('taken_at')) {
      context.handle(_takenAtMeta,
          takenAt.isAcceptableOrUnknown(data['taken_at']!, _takenAtMeta));
    }
    if (data.containsKey('deducted')) {
      context.handle(_deductedMeta,
          deducted.isAcceptableOrUnknown(data['deducted']!, _deductedMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {doseKey};
  @override
  Dose map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Dose(
      doseKey: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}dose_key'])!,
      medicine: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}medicine'])!,
      patient: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}patient'])!,
      name: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}name'])!,
      label: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}label'])!,
      quantity: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}quantity'])!,
      unit: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}unit'])!,
      due: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}due'])!,
      day: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      time: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}time'])!,
      status: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}status'])!,
      takenAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}taken_at']),
      deducted: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}deducted'])!,
    );
  }

  @override
  $DosesTable createAlias(String alias) {
    return $DosesTable(attachedDatabase, alias);
  }
}

class Dose extends DataClass implements Insertable<Dose> {
  final String doseKey;
  final int medicine;
  final int patient;
  final String name;
  final String label;
  final double quantity;
  final String unit;
  final int due;
  final String day;
  final String time;
  final String status;
  final int? takenAt;
  final double deducted;
  const Dose(
      {required this.doseKey,
      required this.medicine,
      required this.patient,
      required this.name,
      required this.label,
      required this.quantity,
      required this.unit,
      required this.due,
      required this.day,
      required this.time,
      required this.status,
      this.takenAt,
      required this.deducted});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['dose_key'] = Variable<String>(doseKey);
    map['medicine'] = Variable<int>(medicine);
    map['patient'] = Variable<int>(patient);
    map['name'] = Variable<String>(name);
    map['label'] = Variable<String>(label);
    map['quantity'] = Variable<double>(quantity);
    map['unit'] = Variable<String>(unit);
    map['due'] = Variable<int>(due);
    map['day'] = Variable<String>(day);
    map['time'] = Variable<String>(time);
    map['status'] = Variable<String>(status);
    if (!nullToAbsent || takenAt != null) {
      map['taken_at'] = Variable<int>(takenAt);
    }
    map['deducted'] = Variable<double>(deducted);
    return map;
  }

  DosesCompanion toCompanion(bool nullToAbsent) {
    return DosesCompanion(
      doseKey: Value(doseKey),
      medicine: Value(medicine),
      patient: Value(patient),
      name: Value(name),
      label: Value(label),
      quantity: Value(quantity),
      unit: Value(unit),
      due: Value(due),
      day: Value(day),
      time: Value(time),
      status: Value(status),
      takenAt: takenAt == null && nullToAbsent
          ? const Value.absent()
          : Value(takenAt),
      deducted: Value(deducted),
    );
  }

  factory Dose.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Dose(
      doseKey: serializer.fromJson<String>(json['doseKey']),
      medicine: serializer.fromJson<int>(json['medicine']),
      patient: serializer.fromJson<int>(json['patient']),
      name: serializer.fromJson<String>(json['name']),
      label: serializer.fromJson<String>(json['label']),
      quantity: serializer.fromJson<double>(json['quantity']),
      unit: serializer.fromJson<String>(json['unit']),
      due: serializer.fromJson<int>(json['due']),
      day: serializer.fromJson<String>(json['day']),
      time: serializer.fromJson<String>(json['time']),
      status: serializer.fromJson<String>(json['status']),
      takenAt: serializer.fromJson<int?>(json['takenAt']),
      deducted: serializer.fromJson<double>(json['deducted']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'doseKey': serializer.toJson<String>(doseKey),
      'medicine': serializer.toJson<int>(medicine),
      'patient': serializer.toJson<int>(patient),
      'name': serializer.toJson<String>(name),
      'label': serializer.toJson<String>(label),
      'quantity': serializer.toJson<double>(quantity),
      'unit': serializer.toJson<String>(unit),
      'due': serializer.toJson<int>(due),
      'day': serializer.toJson<String>(day),
      'time': serializer.toJson<String>(time),
      'status': serializer.toJson<String>(status),
      'takenAt': serializer.toJson<int?>(takenAt),
      'deducted': serializer.toJson<double>(deducted),
    };
  }

  Dose copyWith(
          {String? doseKey,
          int? medicine,
          int? patient,
          String? name,
          String? label,
          double? quantity,
          String? unit,
          int? due,
          String? day,
          String? time,
          String? status,
          Value<int?> takenAt = const Value.absent(),
          double? deducted}) =>
      Dose(
        doseKey: doseKey ?? this.doseKey,
        medicine: medicine ?? this.medicine,
        patient: patient ?? this.patient,
        name: name ?? this.name,
        label: label ?? this.label,
        quantity: quantity ?? this.quantity,
        unit: unit ?? this.unit,
        due: due ?? this.due,
        day: day ?? this.day,
        time: time ?? this.time,
        status: status ?? this.status,
        takenAt: takenAt.present ? takenAt.value : this.takenAt,
        deducted: deducted ?? this.deducted,
      );
  Dose copyWithCompanion(DosesCompanion data) {
    return Dose(
      doseKey: data.doseKey.present ? data.doseKey.value : this.doseKey,
      medicine: data.medicine.present ? data.medicine.value : this.medicine,
      patient: data.patient.present ? data.patient.value : this.patient,
      name: data.name.present ? data.name.value : this.name,
      label: data.label.present ? data.label.value : this.label,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      unit: data.unit.present ? data.unit.value : this.unit,
      due: data.due.present ? data.due.value : this.due,
      day: data.day.present ? data.day.value : this.day,
      time: data.time.present ? data.time.value : this.time,
      status: data.status.present ? data.status.value : this.status,
      takenAt: data.takenAt.present ? data.takenAt.value : this.takenAt,
      deducted: data.deducted.present ? data.deducted.value : this.deducted,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Dose(')
          ..write('doseKey: $doseKey, ')
          ..write('medicine: $medicine, ')
          ..write('patient: $patient, ')
          ..write('name: $name, ')
          ..write('label: $label, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('due: $due, ')
          ..write('day: $day, ')
          ..write('time: $time, ')
          ..write('status: $status, ')
          ..write('takenAt: $takenAt, ')
          ..write('deducted: $deducted')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(doseKey, medicine, patient, name, label,
      quantity, unit, due, day, time, status, takenAt, deducted);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Dose &&
          other.doseKey == this.doseKey &&
          other.medicine == this.medicine &&
          other.patient == this.patient &&
          other.name == this.name &&
          other.label == this.label &&
          other.quantity == this.quantity &&
          other.unit == this.unit &&
          other.due == this.due &&
          other.day == this.day &&
          other.time == this.time &&
          other.status == this.status &&
          other.takenAt == this.takenAt &&
          other.deducted == this.deducted);
}

class DosesCompanion extends UpdateCompanion<Dose> {
  final Value<String> doseKey;
  final Value<int> medicine;
  final Value<int> patient;
  final Value<String> name;
  final Value<String> label;
  final Value<double> quantity;
  final Value<String> unit;
  final Value<int> due;
  final Value<String> day;
  final Value<String> time;
  final Value<String> status;
  final Value<int?> takenAt;
  final Value<double> deducted;
  final Value<int> rowid;
  const DosesCompanion({
    this.doseKey = const Value.absent(),
    this.medicine = const Value.absent(),
    this.patient = const Value.absent(),
    this.name = const Value.absent(),
    this.label = const Value.absent(),
    this.quantity = const Value.absent(),
    this.unit = const Value.absent(),
    this.due = const Value.absent(),
    this.day = const Value.absent(),
    this.time = const Value.absent(),
    this.status = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.deducted = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  DosesCompanion.insert({
    required String doseKey,
    required int medicine,
    required int patient,
    required String name,
    required String label,
    required double quantity,
    required String unit,
    required int due,
    required String day,
    required String time,
    this.status = const Value.absent(),
    this.takenAt = const Value.absent(),
    this.deducted = const Value.absent(),
    this.rowid = const Value.absent(),
  })  : doseKey = Value(doseKey),
        medicine = Value(medicine),
        patient = Value(patient),
        name = Value(name),
        label = Value(label),
        quantity = Value(quantity),
        unit = Value(unit),
        due = Value(due),
        day = Value(day),
        time = Value(time);
  static Insertable<Dose> custom({
    Expression<String>? doseKey,
    Expression<int>? medicine,
    Expression<int>? patient,
    Expression<String>? name,
    Expression<String>? label,
    Expression<double>? quantity,
    Expression<String>? unit,
    Expression<int>? due,
    Expression<String>? day,
    Expression<String>? time,
    Expression<String>? status,
    Expression<int>? takenAt,
    Expression<double>? deducted,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (doseKey != null) 'dose_key': doseKey,
      if (medicine != null) 'medicine': medicine,
      if (patient != null) 'patient': patient,
      if (name != null) 'name': name,
      if (label != null) 'label': label,
      if (quantity != null) 'quantity': quantity,
      if (unit != null) 'unit': unit,
      if (due != null) 'due': due,
      if (day != null) 'day': day,
      if (time != null) 'time': time,
      if (status != null) 'status': status,
      if (takenAt != null) 'taken_at': takenAt,
      if (deducted != null) 'deducted': deducted,
      if (rowid != null) 'rowid': rowid,
    });
  }

  DosesCompanion copyWith(
      {Value<String>? doseKey,
      Value<int>? medicine,
      Value<int>? patient,
      Value<String>? name,
      Value<String>? label,
      Value<double>? quantity,
      Value<String>? unit,
      Value<int>? due,
      Value<String>? day,
      Value<String>? time,
      Value<String>? status,
      Value<int?>? takenAt,
      Value<double>? deducted,
      Value<int>? rowid}) {
    return DosesCompanion(
      doseKey: doseKey ?? this.doseKey,
      medicine: medicine ?? this.medicine,
      patient: patient ?? this.patient,
      name: name ?? this.name,
      label: label ?? this.label,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      due: due ?? this.due,
      day: day ?? this.day,
      time: time ?? this.time,
      status: status ?? this.status,
      takenAt: takenAt ?? this.takenAt,
      deducted: deducted ?? this.deducted,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (doseKey.present) {
      map['dose_key'] = Variable<String>(doseKey.value);
    }
    if (medicine.present) {
      map['medicine'] = Variable<int>(medicine.value);
    }
    if (patient.present) {
      map['patient'] = Variable<int>(patient.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (label.present) {
      map['label'] = Variable<String>(label.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (unit.present) {
      map['unit'] = Variable<String>(unit.value);
    }
    if (due.present) {
      map['due'] = Variable<int>(due.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (time.present) {
      map['time'] = Variable<String>(time.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (takenAt.present) {
      map['taken_at'] = Variable<int>(takenAt.value);
    }
    if (deducted.present) {
      map['deducted'] = Variable<double>(deducted.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('DosesCompanion(')
          ..write('doseKey: $doseKey, ')
          ..write('medicine: $medicine, ')
          ..write('patient: $patient, ')
          ..write('name: $name, ')
          ..write('label: $label, ')
          ..write('quantity: $quantity, ')
          ..write('unit: $unit, ')
          ..write('due: $due, ')
          ..write('day: $day, ')
          ..write('time: $time, ')
          ..write('status: $status, ')
          ..write('takenAt: $takenAt, ')
          ..write('deducted: $deducted, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $RestocksTable extends Restocks with TableInfo<$RestocksTable, Restock> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $RestocksTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _medicineMeta =
      const VerificationMeta('medicine');
  @override
  late final GeneratedColumn<int> medicine = GeneratedColumn<int>(
      'medicine', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES medicines (id)'));
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
      'day', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
      'amount', aliasedName, false,
      type: DriftSqlType.double, requiredDuringInsert: true);
  @override
  List<GeneratedColumn> get $columns => [id, medicine, day, amount];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'restocks';
  @override
  VerificationContext validateIntegrity(Insertable<Restock> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('medicine')) {
      context.handle(_medicineMeta,
          medicine.isAcceptableOrUnknown(data['medicine']!, _medicineMeta));
    } else if (isInserting) {
      context.missing(_medicineMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
          _dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(_amountMeta,
          amount.isAcceptableOrUnknown(data['amount']!, _amountMeta));
    } else if (isInserting) {
      context.missing(_amountMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Restock map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Restock(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      medicine: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}medicine'])!,
      day: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      amount: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}amount'])!,
    );
  }

  @override
  $RestocksTable createAlias(String alias) {
    return $RestocksTable(attachedDatabase, alias);
  }
}

class Restock extends DataClass implements Insertable<Restock> {
  final int id;
  final int medicine;
  final String day;
  final double amount;
  const Restock(
      {required this.id,
      required this.medicine,
      required this.day,
      required this.amount});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['medicine'] = Variable<int>(medicine);
    map['day'] = Variable<String>(day);
    map['amount'] = Variable<double>(amount);
    return map;
  }

  RestocksCompanion toCompanion(bool nullToAbsent) {
    return RestocksCompanion(
      id: Value(id),
      medicine: Value(medicine),
      day: Value(day),
      amount: Value(amount),
    );
  }

  factory Restock.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Restock(
      id: serializer.fromJson<int>(json['id']),
      medicine: serializer.fromJson<int>(json['medicine']),
      day: serializer.fromJson<String>(json['day']),
      amount: serializer.fromJson<double>(json['amount']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'medicine': serializer.toJson<int>(medicine),
      'day': serializer.toJson<String>(day),
      'amount': serializer.toJson<double>(amount),
    };
  }

  Restock copyWith({int? id, int? medicine, String? day, double? amount}) =>
      Restock(
        id: id ?? this.id,
        medicine: medicine ?? this.medicine,
        day: day ?? this.day,
        amount: amount ?? this.amount,
      );
  Restock copyWithCompanion(RestocksCompanion data) {
    return Restock(
      id: data.id.present ? data.id.value : this.id,
      medicine: data.medicine.present ? data.medicine.value : this.medicine,
      day: data.day.present ? data.day.value : this.day,
      amount: data.amount.present ? data.amount.value : this.amount,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Restock(')
          ..write('id: $id, ')
          ..write('medicine: $medicine, ')
          ..write('day: $day, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, medicine, day, amount);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Restock &&
          other.id == this.id &&
          other.medicine == this.medicine &&
          other.day == this.day &&
          other.amount == this.amount);
}

class RestocksCompanion extends UpdateCompanion<Restock> {
  final Value<int> id;
  final Value<int> medicine;
  final Value<String> day;
  final Value<double> amount;
  const RestocksCompanion({
    this.id = const Value.absent(),
    this.medicine = const Value.absent(),
    this.day = const Value.absent(),
    this.amount = const Value.absent(),
  });
  RestocksCompanion.insert({
    this.id = const Value.absent(),
    required int medicine,
    required String day,
    required double amount,
  })  : medicine = Value(medicine),
        day = Value(day),
        amount = Value(amount);
  static Insertable<Restock> custom({
    Expression<int>? id,
    Expression<int>? medicine,
    Expression<String>? day,
    Expression<double>? amount,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (medicine != null) 'medicine': medicine,
      if (day != null) 'day': day,
      if (amount != null) 'amount': amount,
    });
  }

  RestocksCompanion copyWith(
      {Value<int>? id,
      Value<int>? medicine,
      Value<String>? day,
      Value<double>? amount}) {
    return RestocksCompanion(
      id: id ?? this.id,
      medicine: medicine ?? this.medicine,
      day: day ?? this.day,
      amount: amount ?? this.amount,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (medicine.present) {
      map['medicine'] = Variable<int>(medicine.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('RestocksCompanion(')
          ..write('id: $id, ')
          ..write('medicine: $medicine, ')
          ..write('day: $day, ')
          ..write('amount: $amount')
          ..write(')'))
        .toString();
  }
}

class $HealthRecordsTable extends HealthRecords
    with TableInfo<$HealthRecordsTable, HealthRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $HealthRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
      'id', aliasedName, false,
      hasAutoIncrement: true,
      type: DriftSqlType.int,
      requiredDuringInsert: false,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('PRIMARY KEY AUTOINCREMENT'));
  static const VerificationMeta _patientMeta =
      const VerificationMeta('patient');
  @override
  late final GeneratedColumn<int> patient = GeneratedColumn<int>(
      'patient', aliasedName, false,
      type: DriftSqlType.int,
      requiredDuringInsert: true,
      defaultConstraints:
          GeneratedColumn.constraintIsAlways('REFERENCES patients (id)'));
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
      'kind', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _recordedAtMeta =
      const VerificationMeta('recordedAt');
  @override
  late final GeneratedColumn<int> recordedAt = GeneratedColumn<int>(
      'recorded_at', aliasedName, false,
      type: DriftSqlType.int, requiredDuringInsert: true);
  static const VerificationMeta _dayMeta = const VerificationMeta('day');
  @override
  late final GeneratedColumn<String> day = GeneratedColumn<String>(
      'day', aliasedName, false,
      type: DriftSqlType.string, requiredDuringInsert: true);
  static const VerificationMeta _systolicMeta =
      const VerificationMeta('systolic');
  @override
  late final GeneratedColumn<int> systolic = GeneratedColumn<int>(
      'systolic', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _diastolicMeta =
      const VerificationMeta('diastolic');
  @override
  late final GeneratedColumn<int> diastolic = GeneratedColumn<int>(
      'diastolic', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _pulseMeta = const VerificationMeta('pulse');
  @override
  late final GeneratedColumn<int> pulse = GeneratedColumn<int>(
      'pulse', aliasedName, true,
      type: DriftSqlType.int, requiredDuringInsert: false);
  static const VerificationMeta _glucoseMeta =
      const VerificationMeta('glucose');
  @override
  late final GeneratedColumn<double> glucose = GeneratedColumn<double>(
      'glucose', aliasedName, true,
      type: DriftSqlType.double, requiredDuringInsert: false);
  static const VerificationMeta _glucoseUnitMeta =
      const VerificationMeta('glucoseUnit');
  @override
  late final GeneratedColumn<String> glucoseUnit = GeneratedColumn<String>(
      'glucose_unit', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _glucoseTypeMeta =
      const VerificationMeta('glucoseType');
  @override
  late final GeneratedColumn<String> glucoseType = GeneratedColumn<String>(
      'glucose_type', aliasedName, true,
      type: DriftSqlType.string, requiredDuringInsert: false);
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
      'notes', aliasedName, false,
      type: DriftSqlType.string,
      requiredDuringInsert: false,
      defaultValue: const Constant(''));
  @override
  List<GeneratedColumn> get $columns => [
        id,
        patient,
        kind,
        recordedAt,
        day,
        systolic,
        diastolic,
        pulse,
        glucose,
        glucoseUnit,
        glucoseType,
        notes
      ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'health_records';
  @override
  VerificationContext validateIntegrity(Insertable<HealthRecord> instance,
      {bool isInserting = false}) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('patient')) {
      context.handle(_patientMeta,
          patient.isAcceptableOrUnknown(data['patient']!, _patientMeta));
    } else if (isInserting) {
      context.missing(_patientMeta);
    }
    if (data.containsKey('kind')) {
      context.handle(
          _kindMeta, kind.isAcceptableOrUnknown(data['kind']!, _kindMeta));
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('recorded_at')) {
      context.handle(
          _recordedAtMeta,
          recordedAt.isAcceptableOrUnknown(
              data['recorded_at']!, _recordedAtMeta));
    } else if (isInserting) {
      context.missing(_recordedAtMeta);
    }
    if (data.containsKey('day')) {
      context.handle(
          _dayMeta, day.isAcceptableOrUnknown(data['day']!, _dayMeta));
    } else if (isInserting) {
      context.missing(_dayMeta);
    }
    if (data.containsKey('systolic')) {
      context.handle(_systolicMeta,
          systolic.isAcceptableOrUnknown(data['systolic']!, _systolicMeta));
    }
    if (data.containsKey('diastolic')) {
      context.handle(_diastolicMeta,
          diastolic.isAcceptableOrUnknown(data['diastolic']!, _diastolicMeta));
    }
    if (data.containsKey('pulse')) {
      context.handle(
          _pulseMeta, pulse.isAcceptableOrUnknown(data['pulse']!, _pulseMeta));
    }
    if (data.containsKey('glucose')) {
      context.handle(_glucoseMeta,
          glucose.isAcceptableOrUnknown(data['glucose']!, _glucoseMeta));
    }
    if (data.containsKey('glucose_unit')) {
      context.handle(
          _glucoseUnitMeta,
          glucoseUnit.isAcceptableOrUnknown(
              data['glucose_unit']!, _glucoseUnitMeta));
    }
    if (data.containsKey('glucose_type')) {
      context.handle(
          _glucoseTypeMeta,
          glucoseType.isAcceptableOrUnknown(
              data['glucose_type']!, _glucoseTypeMeta));
    }
    if (data.containsKey('notes')) {
      context.handle(
          _notesMeta, notes.isAcceptableOrUnknown(data['notes']!, _notesMeta));
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  HealthRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return HealthRecord(
      id: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}id'])!,
      patient: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}patient'])!,
      kind: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}kind'])!,
      recordedAt: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}recorded_at'])!,
      day: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}day'])!,
      systolic: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}systolic']),
      diastolic: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}diastolic']),
      pulse: attachedDatabase.typeMapping
          .read(DriftSqlType.int, data['${effectivePrefix}pulse']),
      glucose: attachedDatabase.typeMapping
          .read(DriftSqlType.double, data['${effectivePrefix}glucose']),
      glucoseUnit: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}glucose_unit']),
      glucoseType: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}glucose_type']),
      notes: attachedDatabase.typeMapping
          .read(DriftSqlType.string, data['${effectivePrefix}notes'])!,
    );
  }

  @override
  $HealthRecordsTable createAlias(String alias) {
    return $HealthRecordsTable(attachedDatabase, alias);
  }
}

class HealthRecord extends DataClass implements Insertable<HealthRecord> {
  final int id;
  final int patient;
  final String kind;
  final int recordedAt;
  final String day;
  final int? systolic;
  final int? diastolic;
  final int? pulse;
  final double? glucose;
  final String? glucoseUnit;
  final String? glucoseType;
  final String notes;
  const HealthRecord(
      {required this.id,
      required this.patient,
      required this.kind,
      required this.recordedAt,
      required this.day,
      this.systolic,
      this.diastolic,
      this.pulse,
      this.glucose,
      this.glucoseUnit,
      this.glucoseType,
      required this.notes});
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['patient'] = Variable<int>(patient);
    map['kind'] = Variable<String>(kind);
    map['recorded_at'] = Variable<int>(recordedAt);
    map['day'] = Variable<String>(day);
    if (!nullToAbsent || systolic != null) {
      map['systolic'] = Variable<int>(systolic);
    }
    if (!nullToAbsent || diastolic != null) {
      map['diastolic'] = Variable<int>(diastolic);
    }
    if (!nullToAbsent || pulse != null) {
      map['pulse'] = Variable<int>(pulse);
    }
    if (!nullToAbsent || glucose != null) {
      map['glucose'] = Variable<double>(glucose);
    }
    if (!nullToAbsent || glucoseUnit != null) {
      map['glucose_unit'] = Variable<String>(glucoseUnit);
    }
    if (!nullToAbsent || glucoseType != null) {
      map['glucose_type'] = Variable<String>(glucoseType);
    }
    map['notes'] = Variable<String>(notes);
    return map;
  }

  HealthRecordsCompanion toCompanion(bool nullToAbsent) {
    return HealthRecordsCompanion(
      id: Value(id),
      patient: Value(patient),
      kind: Value(kind),
      recordedAt: Value(recordedAt),
      day: Value(day),
      systolic: systolic == null && nullToAbsent
          ? const Value.absent()
          : Value(systolic),
      diastolic: diastolic == null && nullToAbsent
          ? const Value.absent()
          : Value(diastolic),
      pulse:
          pulse == null && nullToAbsent ? const Value.absent() : Value(pulse),
      glucose: glucose == null && nullToAbsent
          ? const Value.absent()
          : Value(glucose),
      glucoseUnit: glucoseUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(glucoseUnit),
      glucoseType: glucoseType == null && nullToAbsent
          ? const Value.absent()
          : Value(glucoseType),
      notes: Value(notes),
    );
  }

  factory HealthRecord.fromJson(Map<String, dynamic> json,
      {ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return HealthRecord(
      id: serializer.fromJson<int>(json['id']),
      patient: serializer.fromJson<int>(json['patient']),
      kind: serializer.fromJson<String>(json['kind']),
      recordedAt: serializer.fromJson<int>(json['recordedAt']),
      day: serializer.fromJson<String>(json['day']),
      systolic: serializer.fromJson<int?>(json['systolic']),
      diastolic: serializer.fromJson<int?>(json['diastolic']),
      pulse: serializer.fromJson<int?>(json['pulse']),
      glucose: serializer.fromJson<double?>(json['glucose']),
      glucoseUnit: serializer.fromJson<String?>(json['glucoseUnit']),
      glucoseType: serializer.fromJson<String?>(json['glucoseType']),
      notes: serializer.fromJson<String>(json['notes']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'patient': serializer.toJson<int>(patient),
      'kind': serializer.toJson<String>(kind),
      'recordedAt': serializer.toJson<int>(recordedAt),
      'day': serializer.toJson<String>(day),
      'systolic': serializer.toJson<int?>(systolic),
      'diastolic': serializer.toJson<int?>(diastolic),
      'pulse': serializer.toJson<int?>(pulse),
      'glucose': serializer.toJson<double?>(glucose),
      'glucoseUnit': serializer.toJson<String?>(glucoseUnit),
      'glucoseType': serializer.toJson<String?>(glucoseType),
      'notes': serializer.toJson<String>(notes),
    };
  }

  HealthRecord copyWith(
          {int? id,
          int? patient,
          String? kind,
          int? recordedAt,
          String? day,
          Value<int?> systolic = const Value.absent(),
          Value<int?> diastolic = const Value.absent(),
          Value<int?> pulse = const Value.absent(),
          Value<double?> glucose = const Value.absent(),
          Value<String?> glucoseUnit = const Value.absent(),
          Value<String?> glucoseType = const Value.absent(),
          String? notes}) =>
      HealthRecord(
        id: id ?? this.id,
        patient: patient ?? this.patient,
        kind: kind ?? this.kind,
        recordedAt: recordedAt ?? this.recordedAt,
        day: day ?? this.day,
        systolic: systolic.present ? systolic.value : this.systolic,
        diastolic: diastolic.present ? diastolic.value : this.diastolic,
        pulse: pulse.present ? pulse.value : this.pulse,
        glucose: glucose.present ? glucose.value : this.glucose,
        glucoseUnit: glucoseUnit.present ? glucoseUnit.value : this.glucoseUnit,
        glucoseType: glucoseType.present ? glucoseType.value : this.glucoseType,
        notes: notes ?? this.notes,
      );
  HealthRecord copyWithCompanion(HealthRecordsCompanion data) {
    return HealthRecord(
      id: data.id.present ? data.id.value : this.id,
      patient: data.patient.present ? data.patient.value : this.patient,
      kind: data.kind.present ? data.kind.value : this.kind,
      recordedAt:
          data.recordedAt.present ? data.recordedAt.value : this.recordedAt,
      day: data.day.present ? data.day.value : this.day,
      systolic: data.systolic.present ? data.systolic.value : this.systolic,
      diastolic: data.diastolic.present ? data.diastolic.value : this.diastolic,
      pulse: data.pulse.present ? data.pulse.value : this.pulse,
      glucose: data.glucose.present ? data.glucose.value : this.glucose,
      glucoseUnit:
          data.glucoseUnit.present ? data.glucoseUnit.value : this.glucoseUnit,
      glucoseType:
          data.glucoseType.present ? data.glucoseType.value : this.glucoseType,
      notes: data.notes.present ? data.notes.value : this.notes,
    );
  }

  @override
  String toString() {
    return (StringBuffer('HealthRecord(')
          ..write('id: $id, ')
          ..write('patient: $patient, ')
          ..write('kind: $kind, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('day: $day, ')
          ..write('systolic: $systolic, ')
          ..write('diastolic: $diastolic, ')
          ..write('pulse: $pulse, ')
          ..write('glucose: $glucose, ')
          ..write('glucoseUnit: $glucoseUnit, ')
          ..write('glucoseType: $glucoseType, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, patient, kind, recordedAt, day, systolic,
      diastolic, pulse, glucose, glucoseUnit, glucoseType, notes);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is HealthRecord &&
          other.id == this.id &&
          other.patient == this.patient &&
          other.kind == this.kind &&
          other.recordedAt == this.recordedAt &&
          other.day == this.day &&
          other.systolic == this.systolic &&
          other.diastolic == this.diastolic &&
          other.pulse == this.pulse &&
          other.glucose == this.glucose &&
          other.glucoseUnit == this.glucoseUnit &&
          other.glucoseType == this.glucoseType &&
          other.notes == this.notes);
}

class HealthRecordsCompanion extends UpdateCompanion<HealthRecord> {
  final Value<int> id;
  final Value<int> patient;
  final Value<String> kind;
  final Value<int> recordedAt;
  final Value<String> day;
  final Value<int?> systolic;
  final Value<int?> diastolic;
  final Value<int?> pulse;
  final Value<double?> glucose;
  final Value<String?> glucoseUnit;
  final Value<String?> glucoseType;
  final Value<String> notes;
  const HealthRecordsCompanion({
    this.id = const Value.absent(),
    this.patient = const Value.absent(),
    this.kind = const Value.absent(),
    this.recordedAt = const Value.absent(),
    this.day = const Value.absent(),
    this.systolic = const Value.absent(),
    this.diastolic = const Value.absent(),
    this.pulse = const Value.absent(),
    this.glucose = const Value.absent(),
    this.glucoseUnit = const Value.absent(),
    this.glucoseType = const Value.absent(),
    this.notes = const Value.absent(),
  });
  HealthRecordsCompanion.insert({
    this.id = const Value.absent(),
    required int patient,
    required String kind,
    required int recordedAt,
    required String day,
    this.systolic = const Value.absent(),
    this.diastolic = const Value.absent(),
    this.pulse = const Value.absent(),
    this.glucose = const Value.absent(),
    this.glucoseUnit = const Value.absent(),
    this.glucoseType = const Value.absent(),
    this.notes = const Value.absent(),
  })  : patient = Value(patient),
        kind = Value(kind),
        recordedAt = Value(recordedAt),
        day = Value(day);
  static Insertable<HealthRecord> custom({
    Expression<int>? id,
    Expression<int>? patient,
    Expression<String>? kind,
    Expression<int>? recordedAt,
    Expression<String>? day,
    Expression<int>? systolic,
    Expression<int>? diastolic,
    Expression<int>? pulse,
    Expression<double>? glucose,
    Expression<String>? glucoseUnit,
    Expression<String>? glucoseType,
    Expression<String>? notes,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (patient != null) 'patient': patient,
      if (kind != null) 'kind': kind,
      if (recordedAt != null) 'recorded_at': recordedAt,
      if (day != null) 'day': day,
      if (systolic != null) 'systolic': systolic,
      if (diastolic != null) 'diastolic': diastolic,
      if (pulse != null) 'pulse': pulse,
      if (glucose != null) 'glucose': glucose,
      if (glucoseUnit != null) 'glucose_unit': glucoseUnit,
      if (glucoseType != null) 'glucose_type': glucoseType,
      if (notes != null) 'notes': notes,
    });
  }

  HealthRecordsCompanion copyWith(
      {Value<int>? id,
      Value<int>? patient,
      Value<String>? kind,
      Value<int>? recordedAt,
      Value<String>? day,
      Value<int?>? systolic,
      Value<int?>? diastolic,
      Value<int?>? pulse,
      Value<double?>? glucose,
      Value<String?>? glucoseUnit,
      Value<String?>? glucoseType,
      Value<String>? notes}) {
    return HealthRecordsCompanion(
      id: id ?? this.id,
      patient: patient ?? this.patient,
      kind: kind ?? this.kind,
      recordedAt: recordedAt ?? this.recordedAt,
      day: day ?? this.day,
      systolic: systolic ?? this.systolic,
      diastolic: diastolic ?? this.diastolic,
      pulse: pulse ?? this.pulse,
      glucose: glucose ?? this.glucose,
      glucoseUnit: glucoseUnit ?? this.glucoseUnit,
      glucoseType: glucoseType ?? this.glucoseType,
      notes: notes ?? this.notes,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (patient.present) {
      map['patient'] = Variable<int>(patient.value);
    }
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (recordedAt.present) {
      map['recorded_at'] = Variable<int>(recordedAt.value);
    }
    if (day.present) {
      map['day'] = Variable<String>(day.value);
    }
    if (systolic.present) {
      map['systolic'] = Variable<int>(systolic.value);
    }
    if (diastolic.present) {
      map['diastolic'] = Variable<int>(diastolic.value);
    }
    if (pulse.present) {
      map['pulse'] = Variable<int>(pulse.value);
    }
    if (glucose.present) {
      map['glucose'] = Variable<double>(glucose.value);
    }
    if (glucoseUnit.present) {
      map['glucose_unit'] = Variable<String>(glucoseUnit.value);
    }
    if (glucoseType.present) {
      map['glucose_type'] = Variable<String>(glucoseType.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('HealthRecordsCompanion(')
          ..write('id: $id, ')
          ..write('patient: $patient, ')
          ..write('kind: $kind, ')
          ..write('recordedAt: $recordedAt, ')
          ..write('day: $day, ')
          ..write('systolic: $systolic, ')
          ..write('diastolic: $diastolic, ')
          ..write('pulse: $pulse, ')
          ..write('glucose: $glucose, ')
          ..write('glucoseUnit: $glucoseUnit, ')
          ..write('glucoseType: $glucoseType, ')
          ..write('notes: $notes')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $PatientsTable patients = $PatientsTable(this);
  late final $MedicinesTable medicines = $MedicinesTable(this);
  late final $DosesTable doses = $DosesTable(this);
  late final $RestocksTable restocks = $RestocksTable(this);
  late final $HealthRecordsTable healthRecords = $HealthRecordsTable(this);
  late final Index restockMedicine = Index('restock_medicine',
      'CREATE INDEX restock_medicine ON restocks (medicine, id)');
  late final Index healthPatientRecorded = Index('health_patient_recorded',
      'CREATE INDEX health_patient_recorded ON health_records (patient, recorded_at)');
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
        patients,
        medicines,
        doses,
        restocks,
        healthRecords,
        restockMedicine,
        healthPatientRecorded
      ];
}

typedef $$PatientsTableCreateCompanionBuilder = PatientsCompanion Function({
  Value<int> id,
  required String name,
});
typedef $$PatientsTableUpdateCompanionBuilder = PatientsCompanion Function({
  Value<int> id,
  Value<String> name,
});

final class $$PatientsTableReferences
    extends BaseReferences<_$AppDatabase, $PatientsTable, Patient> {
  $$PatientsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MedicinesTable, List<Medicine>>
      _medicinesRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.medicines,
              aliasName:
                  $_aliasNameGenerator(db.patients.id, db.medicines.patient));

  $$MedicinesTableProcessedTableManager get medicinesRefs {
    final manager = $$MedicinesTableTableManager($_db, $_db.medicines)
        .filter((f) => f.patient.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_medicinesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$DosesTable, List<Dose>> _dosesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.doses,
          aliasName: $_aliasNameGenerator(db.patients.id, db.doses.patient));

  $$DosesTableProcessedTableManager get dosesRefs {
    final manager = $$DosesTableTableManager($_db, $_db.doses)
        .filter((f) => f.patient.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_dosesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$HealthRecordsTable, List<HealthRecord>>
      _healthRecordsRefsTable(_$AppDatabase db) =>
          MultiTypedResultKey.fromTable(db.healthRecords,
              aliasName: $_aliasNameGenerator(
                  db.patients.id, db.healthRecords.patient));

  $$HealthRecordsTableProcessedTableManager get healthRecordsRefs {
    final manager = $$HealthRecordsTableTableManager($_db, $_db.healthRecords)
        .filter((f) => f.patient.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_healthRecordsRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$PatientsTableFilterComposer
    extends Composer<_$AppDatabase, $PatientsTable> {
  $$PatientsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  Expression<bool> medicinesRefs(
      Expression<bool> Function($$MedicinesTableFilterComposer f) f) {
    final $$MedicinesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.medicines,
        getReferencedColumn: (t) => t.patient,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicinesTableFilterComposer(
              $db: $db,
              $table: $db.medicines,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> dosesRefs(
      Expression<bool> Function($$DosesTableFilterComposer f) f) {
    final $$DosesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.doses,
        getReferencedColumn: (t) => t.patient,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DosesTableFilterComposer(
              $db: $db,
              $table: $db.doses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> healthRecordsRefs(
      Expression<bool> Function($$HealthRecordsTableFilterComposer f) f) {
    final $$HealthRecordsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.healthRecords,
        getReferencedColumn: (t) => t.patient,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$HealthRecordsTableFilterComposer(
              $db: $db,
              $table: $db.healthRecords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$PatientsTableOrderingComposer
    extends Composer<_$AppDatabase, $PatientsTable> {
  $$PatientsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));
}

class $$PatientsTableAnnotationComposer
    extends Composer<_$AppDatabase, $PatientsTable> {
  $$PatientsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> medicinesRefs<T extends Object>(
      Expression<T> Function($$MedicinesTableAnnotationComposer a) f) {
    final $$MedicinesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.medicines,
        getReferencedColumn: (t) => t.patient,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicinesTableAnnotationComposer(
              $db: $db,
              $table: $db.medicines,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> dosesRefs<T extends Object>(
      Expression<T> Function($$DosesTableAnnotationComposer a) f) {
    final $$DosesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.doses,
        getReferencedColumn: (t) => t.patient,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DosesTableAnnotationComposer(
              $db: $db,
              $table: $db.doses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> healthRecordsRefs<T extends Object>(
      Expression<T> Function($$HealthRecordsTableAnnotationComposer a) f) {
    final $$HealthRecordsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.healthRecords,
        getReferencedColumn: (t) => t.patient,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$HealthRecordsTableAnnotationComposer(
              $db: $db,
              $table: $db.healthRecords,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$PatientsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $PatientsTable,
    Patient,
    $$PatientsTableFilterComposer,
    $$PatientsTableOrderingComposer,
    $$PatientsTableAnnotationComposer,
    $$PatientsTableCreateCompanionBuilder,
    $$PatientsTableUpdateCompanionBuilder,
    (Patient, $$PatientsTableReferences),
    Patient,
    PrefetchHooks Function(
        {bool medicinesRefs, bool dosesRefs, bool healthRecordsRefs})> {
  $$PatientsTableTableManager(_$AppDatabase db, $PatientsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$PatientsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$PatientsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$PatientsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<String> name = const Value.absent(),
          }) =>
              PatientsCompanion(
            id: id,
            name: name,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required String name,
          }) =>
              PatientsCompanion.insert(
            id: id,
            name: name,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$PatientsTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: (
              {medicinesRefs = false,
              dosesRefs = false,
              healthRecordsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (medicinesRefs) db.medicines,
                if (dosesRefs) db.doses,
                if (healthRecordsRefs) db.healthRecords
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (medicinesRefs)
                    await $_getPrefetchedData<Patient, $PatientsTable,
                            Medicine>(
                        currentTable: table,
                        referencedTable:
                            $$PatientsTableReferences._medicinesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PatientsTableReferences(db, table, p0)
                                .medicinesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.patient == item.id),
                        typedResults: items),
                  if (dosesRefs)
                    await $_getPrefetchedData<Patient, $PatientsTable, Dose>(
                        currentTable: table,
                        referencedTable:
                            $$PatientsTableReferences._dosesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PatientsTableReferences(db, table, p0).dosesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.patient == item.id),
                        typedResults: items),
                  if (healthRecordsRefs)
                    await $_getPrefetchedData<Patient, $PatientsTable,
                            HealthRecord>(
                        currentTable: table,
                        referencedTable: $$PatientsTableReferences
                            ._healthRecordsRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$PatientsTableReferences(db, table, p0)
                                .healthRecordsRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.patient == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$PatientsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $PatientsTable,
    Patient,
    $$PatientsTableFilterComposer,
    $$PatientsTableOrderingComposer,
    $$PatientsTableAnnotationComposer,
    $$PatientsTableCreateCompanionBuilder,
    $$PatientsTableUpdateCompanionBuilder,
    (Patient, $$PatientsTableReferences),
    Patient,
    PrefetchHooks Function(
        {bool medicinesRefs, bool dosesRefs, bool healthRecordsRefs})>;
typedef $$MedicinesTableCreateCompanionBuilder = MedicinesCompanion Function({
  Value<int> id,
  required int patient,
  required String name,
  required String dose,
  required double quantity,
  required String unit,
  required double stock,
  required double low,
  required String start,
  Value<String?> end,
  required String frequency,
  required String times,
  required String instructions,
  required String created,
  Value<int?> archivedAt,
  Value<String?> generatedUntil,
});
typedef $$MedicinesTableUpdateCompanionBuilder = MedicinesCompanion Function({
  Value<int> id,
  Value<int> patient,
  Value<String> name,
  Value<String> dose,
  Value<double> quantity,
  Value<String> unit,
  Value<double> stock,
  Value<double> low,
  Value<String> start,
  Value<String?> end,
  Value<String> frequency,
  Value<String> times,
  Value<String> instructions,
  Value<String> created,
  Value<int?> archivedAt,
  Value<String?> generatedUntil,
});

final class $$MedicinesTableReferences
    extends BaseReferences<_$AppDatabase, $MedicinesTable, Medicine> {
  $$MedicinesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $PatientsTable _patientTable(_$AppDatabase db) => db.patients
      .createAlias($_aliasNameGenerator(db.medicines.patient, db.patients.id));

  $$PatientsTableProcessedTableManager get patient {
    final $_column = $_itemColumn<int>('patient')!;

    final manager = $$PatientsTableTableManager($_db, $_db.patients)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_patientTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static MultiTypedResultKey<$DosesTable, List<Dose>> _dosesRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.doses,
          aliasName: $_aliasNameGenerator(db.medicines.id, db.doses.medicine));

  $$DosesTableProcessedTableManager get dosesRefs {
    final manager = $$DosesTableTableManager($_db, $_db.doses)
        .filter((f) => f.medicine.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_dosesRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }

  static MultiTypedResultKey<$RestocksTable, List<Restock>> _restocksRefsTable(
          _$AppDatabase db) =>
      MultiTypedResultKey.fromTable(db.restocks,
          aliasName:
              $_aliasNameGenerator(db.medicines.id, db.restocks.medicine));

  $$RestocksTableProcessedTableManager get restocksRefs {
    final manager = $$RestocksTableTableManager($_db, $_db.restocks)
        .filter((f) => f.medicine.id.sqlEquals($_itemColumn<int>('id')!));

    final cache = $_typedResult.readTableOrNull(_restocksRefsTable($_db));
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: cache));
  }
}

class $$MedicinesTableFilterComposer
    extends Composer<_$AppDatabase, $MedicinesTable> {
  $$MedicinesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get dose => $composableBuilder(
      column: $table.dose, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unit => $composableBuilder(
      column: $table.unit, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get stock => $composableBuilder(
      column: $table.stock, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get low => $composableBuilder(
      column: $table.low, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get start => $composableBuilder(
      column: $table.start, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get end => $composableBuilder(
      column: $table.end, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get times => $composableBuilder(
      column: $table.times, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get instructions => $composableBuilder(
      column: $table.instructions, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get created => $composableBuilder(
      column: $table.created, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get archivedAt => $composableBuilder(
      column: $table.archivedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get generatedUntil => $composableBuilder(
      column: $table.generatedUntil,
      builder: (column) => ColumnFilters(column));

  $$PatientsTableFilterComposer get patient {
    final $$PatientsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.patient,
        referencedTable: $db.patients,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PatientsTableFilterComposer(
              $db: $db,
              $table: $db.patients,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<bool> dosesRefs(
      Expression<bool> Function($$DosesTableFilterComposer f) f) {
    final $$DosesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.doses,
        getReferencedColumn: (t) => t.medicine,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DosesTableFilterComposer(
              $db: $db,
              $table: $db.doses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<bool> restocksRefs(
      Expression<bool> Function($$RestocksTableFilterComposer f) f) {
    final $$RestocksTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.restocks,
        getReferencedColumn: (t) => t.medicine,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RestocksTableFilterComposer(
              $db: $db,
              $table: $db.restocks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MedicinesTableOrderingComposer
    extends Composer<_$AppDatabase, $MedicinesTable> {
  $$MedicinesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get dose => $composableBuilder(
      column: $table.dose, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unit => $composableBuilder(
      column: $table.unit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get stock => $composableBuilder(
      column: $table.stock, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get low => $composableBuilder(
      column: $table.low, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get start => $composableBuilder(
      column: $table.start, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get end => $composableBuilder(
      column: $table.end, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get frequency => $composableBuilder(
      column: $table.frequency, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get times => $composableBuilder(
      column: $table.times, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get instructions => $composableBuilder(
      column: $table.instructions,
      builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get created => $composableBuilder(
      column: $table.created, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get archivedAt => $composableBuilder(
      column: $table.archivedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get generatedUntil => $composableBuilder(
      column: $table.generatedUntil,
      builder: (column) => ColumnOrderings(column));

  $$PatientsTableOrderingComposer get patient {
    final $$PatientsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.patient,
        referencedTable: $db.patients,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PatientsTableOrderingComposer(
              $db: $db,
              $table: $db.patients,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$MedicinesTableAnnotationComposer
    extends Composer<_$AppDatabase, $MedicinesTable> {
  $$MedicinesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get dose =>
      $composableBuilder(column: $table.dose, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<double> get stock =>
      $composableBuilder(column: $table.stock, builder: (column) => column);

  GeneratedColumn<double> get low =>
      $composableBuilder(column: $table.low, builder: (column) => column);

  GeneratedColumn<String> get start =>
      $composableBuilder(column: $table.start, builder: (column) => column);

  GeneratedColumn<String> get end =>
      $composableBuilder(column: $table.end, builder: (column) => column);

  GeneratedColumn<String> get frequency =>
      $composableBuilder(column: $table.frequency, builder: (column) => column);

  GeneratedColumn<String> get times =>
      $composableBuilder(column: $table.times, builder: (column) => column);

  GeneratedColumn<String> get instructions => $composableBuilder(
      column: $table.instructions, builder: (column) => column);

  GeneratedColumn<String> get created =>
      $composableBuilder(column: $table.created, builder: (column) => column);

  GeneratedColumn<int> get archivedAt => $composableBuilder(
      column: $table.archivedAt, builder: (column) => column);

  GeneratedColumn<String> get generatedUntil => $composableBuilder(
      column: $table.generatedUntil, builder: (column) => column);

  $$PatientsTableAnnotationComposer get patient {
    final $$PatientsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.patient,
        referencedTable: $db.patients,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PatientsTableAnnotationComposer(
              $db: $db,
              $table: $db.patients,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  Expression<T> dosesRefs<T extends Object>(
      Expression<T> Function($$DosesTableAnnotationComposer a) f) {
    final $$DosesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.doses,
        getReferencedColumn: (t) => t.medicine,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$DosesTableAnnotationComposer(
              $db: $db,
              $table: $db.doses,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }

  Expression<T> restocksRefs<T extends Object>(
      Expression<T> Function($$RestocksTableAnnotationComposer a) f) {
    final $$RestocksTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.id,
        referencedTable: $db.restocks,
        getReferencedColumn: (t) => t.medicine,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$RestocksTableAnnotationComposer(
              $db: $db,
              $table: $db.restocks,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return f(composer);
  }
}

class $$MedicinesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $MedicinesTable,
    Medicine,
    $$MedicinesTableFilterComposer,
    $$MedicinesTableOrderingComposer,
    $$MedicinesTableAnnotationComposer,
    $$MedicinesTableCreateCompanionBuilder,
    $$MedicinesTableUpdateCompanionBuilder,
    (Medicine, $$MedicinesTableReferences),
    Medicine,
    PrefetchHooks Function({bool patient, bool dosesRefs, bool restocksRefs})> {
  $$MedicinesTableTableManager(_$AppDatabase db, $MedicinesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MedicinesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MedicinesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MedicinesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> patient = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> dose = const Value.absent(),
            Value<double> quantity = const Value.absent(),
            Value<String> unit = const Value.absent(),
            Value<double> stock = const Value.absent(),
            Value<double> low = const Value.absent(),
            Value<String> start = const Value.absent(),
            Value<String?> end = const Value.absent(),
            Value<String> frequency = const Value.absent(),
            Value<String> times = const Value.absent(),
            Value<String> instructions = const Value.absent(),
            Value<String> created = const Value.absent(),
            Value<int?> archivedAt = const Value.absent(),
            Value<String?> generatedUntil = const Value.absent(),
          }) =>
              MedicinesCompanion(
            id: id,
            patient: patient,
            name: name,
            dose: dose,
            quantity: quantity,
            unit: unit,
            stock: stock,
            low: low,
            start: start,
            end: end,
            frequency: frequency,
            times: times,
            instructions: instructions,
            created: created,
            archivedAt: archivedAt,
            generatedUntil: generatedUntil,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int patient,
            required String name,
            required String dose,
            required double quantity,
            required String unit,
            required double stock,
            required double low,
            required String start,
            Value<String?> end = const Value.absent(),
            required String frequency,
            required String times,
            required String instructions,
            required String created,
            Value<int?> archivedAt = const Value.absent(),
            Value<String?> generatedUntil = const Value.absent(),
          }) =>
              MedicinesCompanion.insert(
            id: id,
            patient: patient,
            name: name,
            dose: dose,
            quantity: quantity,
            unit: unit,
            stock: stock,
            low: low,
            start: start,
            end: end,
            frequency: frequency,
            times: times,
            instructions: instructions,
            created: created,
            archivedAt: archivedAt,
            generatedUntil: generatedUntil,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$MedicinesTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: (
              {patient = false, dosesRefs = false, restocksRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (dosesRefs) db.doses,
                if (restocksRefs) db.restocks
              ],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (patient) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.patient,
                    referencedTable:
                        $$MedicinesTableReferences._patientTable(db),
                    referencedColumn:
                        $$MedicinesTableReferences._patientTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [
                  if (dosesRefs)
                    await $_getPrefetchedData<Medicine, $MedicinesTable, Dose>(
                        currentTable: table,
                        referencedTable:
                            $$MedicinesTableReferences._dosesRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MedicinesTableReferences(db, table, p0).dosesRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.medicine == item.id),
                        typedResults: items),
                  if (restocksRefs)
                    await $_getPrefetchedData<Medicine, $MedicinesTable,
                            Restock>(
                        currentTable: table,
                        referencedTable:
                            $$MedicinesTableReferences._restocksRefsTable(db),
                        managerFromTypedResult: (p0) =>
                            $$MedicinesTableReferences(db, table, p0)
                                .restocksRefs,
                        referencedItemsForCurrentItem: (item,
                                referencedItems) =>
                            referencedItems.where((e) => e.medicine == item.id),
                        typedResults: items)
                ];
              },
            );
          },
        ));
}

typedef $$MedicinesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $MedicinesTable,
    Medicine,
    $$MedicinesTableFilterComposer,
    $$MedicinesTableOrderingComposer,
    $$MedicinesTableAnnotationComposer,
    $$MedicinesTableCreateCompanionBuilder,
    $$MedicinesTableUpdateCompanionBuilder,
    (Medicine, $$MedicinesTableReferences),
    Medicine,
    PrefetchHooks Function({bool patient, bool dosesRefs, bool restocksRefs})>;
typedef $$DosesTableCreateCompanionBuilder = DosesCompanion Function({
  required String doseKey,
  required int medicine,
  required int patient,
  required String name,
  required String label,
  required double quantity,
  required String unit,
  required int due,
  required String day,
  required String time,
  Value<String> status,
  Value<int?> takenAt,
  Value<double> deducted,
  Value<int> rowid,
});
typedef $$DosesTableUpdateCompanionBuilder = DosesCompanion Function({
  Value<String> doseKey,
  Value<int> medicine,
  Value<int> patient,
  Value<String> name,
  Value<String> label,
  Value<double> quantity,
  Value<String> unit,
  Value<int> due,
  Value<String> day,
  Value<String> time,
  Value<String> status,
  Value<int?> takenAt,
  Value<double> deducted,
  Value<int> rowid,
});

final class $$DosesTableReferences
    extends BaseReferences<_$AppDatabase, $DosesTable, Dose> {
  $$DosesTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MedicinesTable _medicineTable(_$AppDatabase db) => db.medicines
      .createAlias($_aliasNameGenerator(db.doses.medicine, db.medicines.id));

  $$MedicinesTableProcessedTableManager get medicine {
    final $_column = $_itemColumn<int>('medicine')!;

    final manager = $$MedicinesTableTableManager($_db, $_db.medicines)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicineTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }

  static $PatientsTable _patientTable(_$AppDatabase db) => db.patients
      .createAlias($_aliasNameGenerator(db.doses.patient, db.patients.id));

  $$PatientsTableProcessedTableManager get patient {
    final $_column = $_itemColumn<int>('patient')!;

    final manager = $$PatientsTableTableManager($_db, $_db.patients)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_patientTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$DosesTableFilterComposer extends Composer<_$AppDatabase, $DosesTable> {
  $$DosesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get doseKey => $composableBuilder(
      column: $table.doseKey, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get unit => $composableBuilder(
      column: $table.unit, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get due => $composableBuilder(
      column: $table.due, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get time => $composableBuilder(
      column: $table.time, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get takenAt => $composableBuilder(
      column: $table.takenAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get deducted => $composableBuilder(
      column: $table.deducted, builder: (column) => ColumnFilters(column));

  $$MedicinesTableFilterComposer get medicine {
    final $$MedicinesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.medicine,
        referencedTable: $db.medicines,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicinesTableFilterComposer(
              $db: $db,
              $table: $db.medicines,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$PatientsTableFilterComposer get patient {
    final $$PatientsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.patient,
        referencedTable: $db.patients,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PatientsTableFilterComposer(
              $db: $db,
              $table: $db.patients,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DosesTableOrderingComposer
    extends Composer<_$AppDatabase, $DosesTable> {
  $$DosesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get doseKey => $composableBuilder(
      column: $table.doseKey, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get name => $composableBuilder(
      column: $table.name, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get label => $composableBuilder(
      column: $table.label, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get quantity => $composableBuilder(
      column: $table.quantity, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get unit => $composableBuilder(
      column: $table.unit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get due => $composableBuilder(
      column: $table.due, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get time => $composableBuilder(
      column: $table.time, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get status => $composableBuilder(
      column: $table.status, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get takenAt => $composableBuilder(
      column: $table.takenAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get deducted => $composableBuilder(
      column: $table.deducted, builder: (column) => ColumnOrderings(column));

  $$MedicinesTableOrderingComposer get medicine {
    final $$MedicinesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.medicine,
        referencedTable: $db.medicines,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicinesTableOrderingComposer(
              $db: $db,
              $table: $db.medicines,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$PatientsTableOrderingComposer get patient {
    final $$PatientsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.patient,
        referencedTable: $db.patients,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PatientsTableOrderingComposer(
              $db: $db,
              $table: $db.patients,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DosesTableAnnotationComposer
    extends Composer<_$AppDatabase, $DosesTable> {
  $$DosesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get doseKey =>
      $composableBuilder(column: $table.doseKey, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get label =>
      $composableBuilder(column: $table.label, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get unit =>
      $composableBuilder(column: $table.unit, builder: (column) => column);

  GeneratedColumn<int> get due =>
      $composableBuilder(column: $table.due, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<String> get time =>
      $composableBuilder(column: $table.time, builder: (column) => column);

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get takenAt =>
      $composableBuilder(column: $table.takenAt, builder: (column) => column);

  GeneratedColumn<double> get deducted =>
      $composableBuilder(column: $table.deducted, builder: (column) => column);

  $$MedicinesTableAnnotationComposer get medicine {
    final $$MedicinesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.medicine,
        referencedTable: $db.medicines,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicinesTableAnnotationComposer(
              $db: $db,
              $table: $db.medicines,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }

  $$PatientsTableAnnotationComposer get patient {
    final $$PatientsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.patient,
        referencedTable: $db.patients,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PatientsTableAnnotationComposer(
              $db: $db,
              $table: $db.patients,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$DosesTableTableManager extends RootTableManager<
    _$AppDatabase,
    $DosesTable,
    Dose,
    $$DosesTableFilterComposer,
    $$DosesTableOrderingComposer,
    $$DosesTableAnnotationComposer,
    $$DosesTableCreateCompanionBuilder,
    $$DosesTableUpdateCompanionBuilder,
    (Dose, $$DosesTableReferences),
    Dose,
    PrefetchHooks Function({bool medicine, bool patient})> {
  $$DosesTableTableManager(_$AppDatabase db, $DosesTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$DosesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$DosesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$DosesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<String> doseKey = const Value.absent(),
            Value<int> medicine = const Value.absent(),
            Value<int> patient = const Value.absent(),
            Value<String> name = const Value.absent(),
            Value<String> label = const Value.absent(),
            Value<double> quantity = const Value.absent(),
            Value<String> unit = const Value.absent(),
            Value<int> due = const Value.absent(),
            Value<String> day = const Value.absent(),
            Value<String> time = const Value.absent(),
            Value<String> status = const Value.absent(),
            Value<int?> takenAt = const Value.absent(),
            Value<double> deducted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DosesCompanion(
            doseKey: doseKey,
            medicine: medicine,
            patient: patient,
            name: name,
            label: label,
            quantity: quantity,
            unit: unit,
            due: due,
            day: day,
            time: time,
            status: status,
            takenAt: takenAt,
            deducted: deducted,
            rowid: rowid,
          ),
          createCompanionCallback: ({
            required String doseKey,
            required int medicine,
            required int patient,
            required String name,
            required String label,
            required double quantity,
            required String unit,
            required int due,
            required String day,
            required String time,
            Value<String> status = const Value.absent(),
            Value<int?> takenAt = const Value.absent(),
            Value<double> deducted = const Value.absent(),
            Value<int> rowid = const Value.absent(),
          }) =>
              DosesCompanion.insert(
            doseKey: doseKey,
            medicine: medicine,
            patient: patient,
            name: name,
            label: label,
            quantity: quantity,
            unit: unit,
            due: due,
            day: day,
            time: time,
            status: status,
            takenAt: takenAt,
            deducted: deducted,
            rowid: rowid,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$DosesTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({medicine = false, patient = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (medicine) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.medicine,
                    referencedTable: $$DosesTableReferences._medicineTable(db),
                    referencedColumn:
                        $$DosesTableReferences._medicineTable(db).id,
                  ) as T;
                }
                if (patient) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.patient,
                    referencedTable: $$DosesTableReferences._patientTable(db),
                    referencedColumn:
                        $$DosesTableReferences._patientTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$DosesTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $DosesTable,
    Dose,
    $$DosesTableFilterComposer,
    $$DosesTableOrderingComposer,
    $$DosesTableAnnotationComposer,
    $$DosesTableCreateCompanionBuilder,
    $$DosesTableUpdateCompanionBuilder,
    (Dose, $$DosesTableReferences),
    Dose,
    PrefetchHooks Function({bool medicine, bool patient})>;
typedef $$RestocksTableCreateCompanionBuilder = RestocksCompanion Function({
  Value<int> id,
  required int medicine,
  required String day,
  required double amount,
});
typedef $$RestocksTableUpdateCompanionBuilder = RestocksCompanion Function({
  Value<int> id,
  Value<int> medicine,
  Value<String> day,
  Value<double> amount,
});

final class $$RestocksTableReferences
    extends BaseReferences<_$AppDatabase, $RestocksTable, Restock> {
  $$RestocksTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MedicinesTable _medicineTable(_$AppDatabase db) => db.medicines
      .createAlias($_aliasNameGenerator(db.restocks.medicine, db.medicines.id));

  $$MedicinesTableProcessedTableManager get medicine {
    final $_column = $_itemColumn<int>('medicine')!;

    final manager = $$MedicinesTableTableManager($_db, $_db.medicines)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_medicineTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$RestocksTableFilterComposer
    extends Composer<_$AppDatabase, $RestocksTable> {
  $$RestocksTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnFilters(column));

  $$MedicinesTableFilterComposer get medicine {
    final $$MedicinesTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.medicine,
        referencedTable: $db.medicines,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicinesTableFilterComposer(
              $db: $db,
              $table: $db.medicines,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RestocksTableOrderingComposer
    extends Composer<_$AppDatabase, $RestocksTable> {
  $$RestocksTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get amount => $composableBuilder(
      column: $table.amount, builder: (column) => ColumnOrderings(column));

  $$MedicinesTableOrderingComposer get medicine {
    final $$MedicinesTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.medicine,
        referencedTable: $db.medicines,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicinesTableOrderingComposer(
              $db: $db,
              $table: $db.medicines,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RestocksTableAnnotationComposer
    extends Composer<_$AppDatabase, $RestocksTable> {
  $$RestocksTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  $$MedicinesTableAnnotationComposer get medicine {
    final $$MedicinesTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.medicine,
        referencedTable: $db.medicines,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$MedicinesTableAnnotationComposer(
              $db: $db,
              $table: $db.medicines,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$RestocksTableTableManager extends RootTableManager<
    _$AppDatabase,
    $RestocksTable,
    Restock,
    $$RestocksTableFilterComposer,
    $$RestocksTableOrderingComposer,
    $$RestocksTableAnnotationComposer,
    $$RestocksTableCreateCompanionBuilder,
    $$RestocksTableUpdateCompanionBuilder,
    (Restock, $$RestocksTableReferences),
    Restock,
    PrefetchHooks Function({bool medicine})> {
  $$RestocksTableTableManager(_$AppDatabase db, $RestocksTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$RestocksTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$RestocksTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$RestocksTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> medicine = const Value.absent(),
            Value<String> day = const Value.absent(),
            Value<double> amount = const Value.absent(),
          }) =>
              RestocksCompanion(
            id: id,
            medicine: medicine,
            day: day,
            amount: amount,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int medicine,
            required String day,
            required double amount,
          }) =>
              RestocksCompanion.insert(
            id: id,
            medicine: medicine,
            day: day,
            amount: amount,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) =>
                  (e.readTable(table), $$RestocksTableReferences(db, table, e)))
              .toList(),
          prefetchHooksCallback: ({medicine = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (medicine) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.medicine,
                    referencedTable:
                        $$RestocksTableReferences._medicineTable(db),
                    referencedColumn:
                        $$RestocksTableReferences._medicineTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$RestocksTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $RestocksTable,
    Restock,
    $$RestocksTableFilterComposer,
    $$RestocksTableOrderingComposer,
    $$RestocksTableAnnotationComposer,
    $$RestocksTableCreateCompanionBuilder,
    $$RestocksTableUpdateCompanionBuilder,
    (Restock, $$RestocksTableReferences),
    Restock,
    PrefetchHooks Function({bool medicine})>;
typedef $$HealthRecordsTableCreateCompanionBuilder = HealthRecordsCompanion
    Function({
  Value<int> id,
  required int patient,
  required String kind,
  required int recordedAt,
  required String day,
  Value<int?> systolic,
  Value<int?> diastolic,
  Value<int?> pulse,
  Value<double?> glucose,
  Value<String?> glucoseUnit,
  Value<String?> glucoseType,
  Value<String> notes,
});
typedef $$HealthRecordsTableUpdateCompanionBuilder = HealthRecordsCompanion
    Function({
  Value<int> id,
  Value<int> patient,
  Value<String> kind,
  Value<int> recordedAt,
  Value<String> day,
  Value<int?> systolic,
  Value<int?> diastolic,
  Value<int?> pulse,
  Value<double?> glucose,
  Value<String?> glucoseUnit,
  Value<String?> glucoseType,
  Value<String> notes,
});

final class $$HealthRecordsTableReferences
    extends BaseReferences<_$AppDatabase, $HealthRecordsTable, HealthRecord> {
  $$HealthRecordsTableReferences(
      super.$_db, super.$_table, super.$_typedResult);

  static $PatientsTable _patientTable(_$AppDatabase db) =>
      db.patients.createAlias(
          $_aliasNameGenerator(db.healthRecords.patient, db.patients.id));

  $$PatientsTableProcessedTableManager get patient {
    final $_column = $_itemColumn<int>('patient')!;

    final manager = $$PatientsTableTableManager($_db, $_db.patients)
        .filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_patientTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
        manager.$state.copyWith(prefetchedData: [item]));
  }
}

class $$HealthRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $HealthRecordsTable> {
  $$HealthRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get recordedAt => $composableBuilder(
      column: $table.recordedAt, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get systolic => $composableBuilder(
      column: $table.systolic, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get diastolic => $composableBuilder(
      column: $table.diastolic, builder: (column) => ColumnFilters(column));

  ColumnFilters<int> get pulse => $composableBuilder(
      column: $table.pulse, builder: (column) => ColumnFilters(column));

  ColumnFilters<double> get glucose => $composableBuilder(
      column: $table.glucose, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get glucoseUnit => $composableBuilder(
      column: $table.glucoseUnit, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get glucoseType => $composableBuilder(
      column: $table.glucoseType, builder: (column) => ColumnFilters(column));

  ColumnFilters<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnFilters(column));

  $$PatientsTableFilterComposer get patient {
    final $$PatientsTableFilterComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.patient,
        referencedTable: $db.patients,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PatientsTableFilterComposer(
              $db: $db,
              $table: $db.patients,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$HealthRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $HealthRecordsTable> {
  $$HealthRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
      column: $table.id, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get kind => $composableBuilder(
      column: $table.kind, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get recordedAt => $composableBuilder(
      column: $table.recordedAt, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get day => $composableBuilder(
      column: $table.day, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get systolic => $composableBuilder(
      column: $table.systolic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get diastolic => $composableBuilder(
      column: $table.diastolic, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<int> get pulse => $composableBuilder(
      column: $table.pulse, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<double> get glucose => $composableBuilder(
      column: $table.glucose, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get glucoseUnit => $composableBuilder(
      column: $table.glucoseUnit, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get glucoseType => $composableBuilder(
      column: $table.glucoseType, builder: (column) => ColumnOrderings(column));

  ColumnOrderings<String> get notes => $composableBuilder(
      column: $table.notes, builder: (column) => ColumnOrderings(column));

  $$PatientsTableOrderingComposer get patient {
    final $$PatientsTableOrderingComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.patient,
        referencedTable: $db.patients,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PatientsTableOrderingComposer(
              $db: $db,
              $table: $db.patients,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$HealthRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $HealthRecordsTable> {
  $$HealthRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<int> get recordedAt => $composableBuilder(
      column: $table.recordedAt, builder: (column) => column);

  GeneratedColumn<String> get day =>
      $composableBuilder(column: $table.day, builder: (column) => column);

  GeneratedColumn<int> get systolic =>
      $composableBuilder(column: $table.systolic, builder: (column) => column);

  GeneratedColumn<int> get diastolic =>
      $composableBuilder(column: $table.diastolic, builder: (column) => column);

  GeneratedColumn<int> get pulse =>
      $composableBuilder(column: $table.pulse, builder: (column) => column);

  GeneratedColumn<double> get glucose =>
      $composableBuilder(column: $table.glucose, builder: (column) => column);

  GeneratedColumn<String> get glucoseUnit => $composableBuilder(
      column: $table.glucoseUnit, builder: (column) => column);

  GeneratedColumn<String> get glucoseType => $composableBuilder(
      column: $table.glucoseType, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  $$PatientsTableAnnotationComposer get patient {
    final $$PatientsTableAnnotationComposer composer = $composerBuilder(
        composer: this,
        getCurrentColumn: (t) => t.patient,
        referencedTable: $db.patients,
        getReferencedColumn: (t) => t.id,
        builder: (joinBuilder,
                {$addJoinBuilderToRootComposer,
                $removeJoinBuilderFromRootComposer}) =>
            $$PatientsTableAnnotationComposer(
              $db: $db,
              $table: $db.patients,
              $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
              joinBuilder: joinBuilder,
              $removeJoinBuilderFromRootComposer:
                  $removeJoinBuilderFromRootComposer,
            ));
    return composer;
  }
}

class $$HealthRecordsTableTableManager extends RootTableManager<
    _$AppDatabase,
    $HealthRecordsTable,
    HealthRecord,
    $$HealthRecordsTableFilterComposer,
    $$HealthRecordsTableOrderingComposer,
    $$HealthRecordsTableAnnotationComposer,
    $$HealthRecordsTableCreateCompanionBuilder,
    $$HealthRecordsTableUpdateCompanionBuilder,
    (HealthRecord, $$HealthRecordsTableReferences),
    HealthRecord,
    PrefetchHooks Function({bool patient})> {
  $$HealthRecordsTableTableManager(_$AppDatabase db, $HealthRecordsTable table)
      : super(TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$HealthRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$HealthRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$HealthRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback: ({
            Value<int> id = const Value.absent(),
            Value<int> patient = const Value.absent(),
            Value<String> kind = const Value.absent(),
            Value<int> recordedAt = const Value.absent(),
            Value<String> day = const Value.absent(),
            Value<int?> systolic = const Value.absent(),
            Value<int?> diastolic = const Value.absent(),
            Value<int?> pulse = const Value.absent(),
            Value<double?> glucose = const Value.absent(),
            Value<String?> glucoseUnit = const Value.absent(),
            Value<String?> glucoseType = const Value.absent(),
            Value<String> notes = const Value.absent(),
          }) =>
              HealthRecordsCompanion(
            id: id,
            patient: patient,
            kind: kind,
            recordedAt: recordedAt,
            day: day,
            systolic: systolic,
            diastolic: diastolic,
            pulse: pulse,
            glucose: glucose,
            glucoseUnit: glucoseUnit,
            glucoseType: glucoseType,
            notes: notes,
          ),
          createCompanionCallback: ({
            Value<int> id = const Value.absent(),
            required int patient,
            required String kind,
            required int recordedAt,
            required String day,
            Value<int?> systolic = const Value.absent(),
            Value<int?> diastolic = const Value.absent(),
            Value<int?> pulse = const Value.absent(),
            Value<double?> glucose = const Value.absent(),
            Value<String?> glucoseUnit = const Value.absent(),
            Value<String?> glucoseType = const Value.absent(),
            Value<String> notes = const Value.absent(),
          }) =>
              HealthRecordsCompanion.insert(
            id: id,
            patient: patient,
            kind: kind,
            recordedAt: recordedAt,
            day: day,
            systolic: systolic,
            diastolic: diastolic,
            pulse: pulse,
            glucose: glucose,
            glucoseUnit: glucoseUnit,
            glucoseType: glucoseType,
            notes: notes,
          ),
          withReferenceMapper: (p0) => p0
              .map((e) => (
                    e.readTable(table),
                    $$HealthRecordsTableReferences(db, table, e)
                  ))
              .toList(),
          prefetchHooksCallback: ({patient = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins: <
                  T extends TableManagerState<
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic,
                      dynamic>>(state) {
                if (patient) {
                  state = state.withJoin(
                    currentTable: table,
                    currentColumn: table.patient,
                    referencedTable:
                        $$HealthRecordsTableReferences._patientTable(db),
                    referencedColumn:
                        $$HealthRecordsTableReferences._patientTable(db).id,
                  ) as T;
                }

                return state;
              },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ));
}

typedef $$HealthRecordsTableProcessedTableManager = ProcessedTableManager<
    _$AppDatabase,
    $HealthRecordsTable,
    HealthRecord,
    $$HealthRecordsTableFilterComposer,
    $$HealthRecordsTableOrderingComposer,
    $$HealthRecordsTableAnnotationComposer,
    $$HealthRecordsTableCreateCompanionBuilder,
    $$HealthRecordsTableUpdateCompanionBuilder,
    (HealthRecord, $$HealthRecordsTableReferences),
    HealthRecord,
    PrefetchHooks Function({bool patient})>;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$PatientsTableTableManager get patients =>
      $$PatientsTableTableManager(_db, _db.patients);
  $$MedicinesTableTableManager get medicines =>
      $$MedicinesTableTableManager(_db, _db.medicines);
  $$DosesTableTableManager get doses =>
      $$DosesTableTableManager(_db, _db.doses);
  $$RestocksTableTableManager get restocks =>
      $$RestocksTableTableManager(_db, _db.restocks);
  $$HealthRecordsTableTableManager get healthRecords =>
      $$HealthRecordsTableTableManager(_db, _db.healthRecords);
}
