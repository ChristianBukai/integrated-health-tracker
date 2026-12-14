// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'database.dart';

// ignore_for_file: type=lint
class $WaterIntakesTable extends WaterIntakes
    with TableInfo<$WaterIntakesTable, WaterIntake> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterIntakesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtUtcMeta = const VerificationMeta(
    'occurredAtUtc',
  );
  @override
  late final GeneratedColumn<int> occurredAtUtc = GeneratedColumn<int>(
    'occurred_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utcOffsetMinMeta = const VerificationMeta(
    'utcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMin = GeneratedColumn<int>(
    'utc_offset_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  @override
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    check: () =>
        source.isIn(const [RecordSource.manual, RecordSource.appleHealth]),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    check: () => ComparableExpr(notes.length).isSmallerOrEqualValue(500),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountMlMeta = const VerificationMeta(
    'amountMl',
  );
  @override
  late final GeneratedColumn<int> amountMl = GeneratedColumn<int>(
    'amount_ml',
    aliasedName,
    false,
    check: () => ComparableExpr(amountMl).isBetweenValues(1, 5000),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    occurredAtUtc,
    utcOffsetMin,
    timeZone,
    localDate,
    createdAtUtc,
    updatedAtUtc,
    source,
    notes,
    amountMl,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_intakes';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaterIntake> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
        _occurredAtUtcMeta,
        occurredAtUtc.isAcceptableOrUnknown(
          data['occurred_at_utc']!,
          _occurredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    if (data.containsKey('utc_offset_min')) {
      context.handle(
        _utcOffsetMinMeta,
        utcOffsetMin.isAcceptableOrUnknown(
          data['utc_offset_min']!,
          _utcOffsetMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utcOffsetMinMeta);
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timeZoneMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('amount_ml')) {
      context.handle(
        _amountMlMeta,
        amountMl.isAcceptableOrUnknown(data['amount_ml']!, _amountMlMeta),
      );
    } else if (isInserting) {
      context.missing(_amountMlMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WaterIntake map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterIntake(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      utcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_min'],
      )!,
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      amountMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}amount_ml'],
      )!,
    );
  }

  @override
  $WaterIntakesTable createAlias(String alias) {
    return $WaterIntakesTable(attachedDatabase, alias);
  }
}

class WaterIntake extends DataClass implements Insertable<WaterIntake> {
  /// UUID version 4.
  final String id;

  /// When it happened (for sleep: the start).
  final int occurredAtUtc;

  /// Offset from UTC in minutes at that moment.
  final int utcOffsetMin;

  /// IANA name of the phone's time zone.
  final String timeZone;

  /// The calendar day the record belongs to, `YYYY-MM-DD`.
  final String localDate;
  final int createdAtUtc;
  final int updatedAtUtc;
  final String source;
  final String? notes;
  final int amountMl;
  const WaterIntake({
    required this.id,
    required this.occurredAtUtc,
    required this.utcOffsetMin,
    required this.timeZone,
    required this.localDate,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.source,
    this.notes,
    required this.amountMl,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['occurred_at_utc'] = Variable<int>(occurredAtUtc);
    map['utc_offset_min'] = Variable<int>(utcOffsetMin);
    map['time_zone'] = Variable<String>(timeZone);
    map['local_date'] = Variable<String>(localDate);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['amount_ml'] = Variable<int>(amountMl);
    return map;
  }

  WaterIntakesCompanion toCompanion(bool nullToAbsent) {
    return WaterIntakesCompanion(
      id: Value(id),
      occurredAtUtc: Value(occurredAtUtc),
      utcOffsetMin: Value(utcOffsetMin),
      timeZone: Value(timeZone),
      localDate: Value(localDate),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      source: Value(source),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      amountMl: Value(amountMl),
    );
  }

  factory WaterIntake.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterIntake(
      id: serializer.fromJson<String>(json['id']),
      occurredAtUtc: serializer.fromJson<int>(json['occurredAtUtc']),
      utcOffsetMin: serializer.fromJson<int>(json['utcOffsetMin']),
      timeZone: serializer.fromJson<String>(json['timeZone']),
      localDate: serializer.fromJson<String>(json['localDate']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      source: serializer.fromJson<String>(json['source']),
      notes: serializer.fromJson<String?>(json['notes']),
      amountMl: serializer.fromJson<int>(json['amountMl']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurredAtUtc': serializer.toJson<int>(occurredAtUtc),
      'utcOffsetMin': serializer.toJson<int>(utcOffsetMin),
      'timeZone': serializer.toJson<String>(timeZone),
      'localDate': serializer.toJson<String>(localDate),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'source': serializer.toJson<String>(source),
      'notes': serializer.toJson<String?>(notes),
      'amountMl': serializer.toJson<int>(amountMl),
    };
  }

  WaterIntake copyWith({
    String? id,
    int? occurredAtUtc,
    int? utcOffsetMin,
    String? timeZone,
    String? localDate,
    int? createdAtUtc,
    int? updatedAtUtc,
    String? source,
    Value<String?> notes = const Value.absent(),
    int? amountMl,
  }) => WaterIntake(
    id: id ?? this.id,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
    timeZone: timeZone ?? this.timeZone,
    localDate: localDate ?? this.localDate,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    source: source ?? this.source,
    notes: notes.present ? notes.value : this.notes,
    amountMl: amountMl ?? this.amountMl,
  );
  WaterIntake copyWithCompanion(WaterIntakesCompanion data) {
    return WaterIntake(
      id: data.id.present ? data.id.value : this.id,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      utcOffsetMin: data.utcOffsetMin.present
          ? data.utcOffsetMin.value
          : this.utcOffsetMin,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      source: data.source.present ? data.source.value : this.source,
      notes: data.notes.present ? data.notes.value : this.notes,
      amountMl: data.amountMl.present ? data.amountMl.value : this.amountMl,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterIntake(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('amountMl: $amountMl')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    occurredAtUtc,
    utcOffsetMin,
    timeZone,
    localDate,
    createdAtUtc,
    updatedAtUtc,
    source,
    notes,
    amountMl,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterIntake &&
          other.id == this.id &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.utcOffsetMin == this.utcOffsetMin &&
          other.timeZone == this.timeZone &&
          other.localDate == this.localDate &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.source == this.source &&
          other.notes == this.notes &&
          other.amountMl == this.amountMl);
}

class WaterIntakesCompanion extends UpdateCompanion<WaterIntake> {
  final Value<String> id;
  final Value<int> occurredAtUtc;
  final Value<int> utcOffsetMin;
  final Value<String> timeZone;
  final Value<String> localDate;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<String> source;
  final Value<String?> notes;
  final Value<int> amountMl;
  final Value<int> rowid;
  const WaterIntakesCompanion({
    this.id = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.utcOffsetMin = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.localDate = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.source = const Value.absent(),
    this.notes = const Value.absent(),
    this.amountMl = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WaterIntakesCompanion.insert({
    required String id,
    required int occurredAtUtc,
    required int utcOffsetMin,
    required String timeZone,
    required String localDate,
    required int createdAtUtc,
    required int updatedAtUtc,
    required String source,
    this.notes = const Value.absent(),
    required int amountMl,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurredAtUtc = Value(occurredAtUtc),
       utcOffsetMin = Value(utcOffsetMin),
       timeZone = Value(timeZone),
       localDate = Value(localDate),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       source = Value(source),
       amountMl = Value(amountMl);
  static Insertable<WaterIntake> custom({
    Expression<String>? id,
    Expression<int>? occurredAtUtc,
    Expression<int>? utcOffsetMin,
    Expression<String>? timeZone,
    Expression<String>? localDate,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<String>? source,
    Expression<String>? notes,
    Expression<int>? amountMl,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (utcOffsetMin != null) 'utc_offset_min': utcOffsetMin,
      if (timeZone != null) 'time_zone': timeZone,
      if (localDate != null) 'local_date': localDate,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (source != null) 'source': source,
      if (notes != null) 'notes': notes,
      if (amountMl != null) 'amount_ml': amountMl,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WaterIntakesCompanion copyWith({
    Value<String>? id,
    Value<int>? occurredAtUtc,
    Value<int>? utcOffsetMin,
    Value<String>? timeZone,
    Value<String>? localDate,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<String>? source,
    Value<String?>? notes,
    Value<int>? amountMl,
    Value<int>? rowid,
  }) {
    return WaterIntakesCompanion(
      id: id ?? this.id,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
      timeZone: timeZone ?? this.timeZone,
      localDate: localDate ?? this.localDate,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      source: source ?? this.source,
      notes: notes ?? this.notes,
      amountMl: amountMl ?? this.amountMl,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<int>(occurredAtUtc.value);
    }
    if (utcOffsetMin.present) {
      map['utc_offset_min'] = Variable<int>(utcOffsetMin.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (amountMl.present) {
      map['amount_ml'] = Variable<int>(amountMl.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaterIntakesCompanion(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('amountMl: $amountMl, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $AppSettingsTable extends AppSettings
    with TableInfo<$AppSettingsTable, AppSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $AppSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(AppSettings.onlyRowId),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _glucoseUnitMeta = const VerificationMeta(
    'glucoseUnit',
  );
  @override
  late final GeneratedColumn<String> glucoseUnit = GeneratedColumn<String>(
    'glucose_unit',
    aliasedName,
    false,
    check: () => glucoseUnit.isIn(const ['mg_dl', 'mmol_l']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('mg_dl'),
  );
  static const VerificationMeta _weightUnitMeta = const VerificationMeta(
    'weightUnit',
  );
  @override
  late final GeneratedColumn<String> weightUnit = GeneratedColumn<String>(
    'weight_unit',
    aliasedName,
    false,
    check: () => weightUnit.isIn(const ['kg', 'lb']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('kg'),
  );
  static const VerificationMeta _waterUnitMeta = const VerificationMeta(
    'waterUnit',
  );
  @override
  late final GeneratedColumn<String> waterUnit = GeneratedColumn<String>(
    'water_unit',
    aliasedName,
    false,
    check: () => waterUnit.isIn(const ['ml', 'fl_oz']),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('ml'),
  );
  static const VerificationMeta _disclaimerAcceptedMeta =
      const VerificationMeta('disclaimerAccepted');
  @override
  late final GeneratedColumn<bool> disclaimerAccepted = GeneratedColumn<bool>(
    'disclaimer_accepted',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("disclaimer_accepted" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _healthConnectAttemptedMeta =
      const VerificationMeta('healthConnectAttempted');
  @override
  late final GeneratedColumn<bool> healthConnectAttempted =
      GeneratedColumn<bool>(
        'health_connect_attempted',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("health_connect_attempted" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  static const VerificationMeta _notificationsRequestedMeta =
      const VerificationMeta('notificationsRequested');
  @override
  late final GeneratedColumn<bool> notificationsRequested =
      GeneratedColumn<bool>(
        'notifications_requested',
        aliasedName,
        false,
        type: DriftSqlType.bool,
        requiredDuringInsert: false,
        defaultConstraints: GeneratedColumn.constraintIsAlways(
          'CHECK ("notifications_requested" IN (0, 1))',
        ),
        defaultValue: const Constant(false),
      );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    glucoseUnit,
    weightUnit,
    waterUnit,
    disclaimerAccepted,
    healthConnectAttempted,
    notificationsRequested,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'app_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<AppSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('glucose_unit')) {
      context.handle(
        _glucoseUnitMeta,
        glucoseUnit.isAcceptableOrUnknown(
          data['glucose_unit']!,
          _glucoseUnitMeta,
        ),
      );
    }
    if (data.containsKey('weight_unit')) {
      context.handle(
        _weightUnitMeta,
        weightUnit.isAcceptableOrUnknown(data['weight_unit']!, _weightUnitMeta),
      );
    }
    if (data.containsKey('water_unit')) {
      context.handle(
        _waterUnitMeta,
        waterUnit.isAcceptableOrUnknown(data['water_unit']!, _waterUnitMeta),
      );
    }
    if (data.containsKey('disclaimer_accepted')) {
      context.handle(
        _disclaimerAcceptedMeta,
        disclaimerAccepted.isAcceptableOrUnknown(
          data['disclaimer_accepted']!,
          _disclaimerAcceptedMeta,
        ),
      );
    }
    if (data.containsKey('health_connect_attempted')) {
      context.handle(
        _healthConnectAttemptedMeta,
        healthConnectAttempted.isAcceptableOrUnknown(
          data['health_connect_attempted']!,
          _healthConnectAttemptedMeta,
        ),
      );
    }
    if (data.containsKey('notifications_requested')) {
      context.handle(
        _notificationsRequestedMeta,
        notificationsRequested.isAcceptableOrUnknown(
          data['notifications_requested']!,
          _notificationsRequestedMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  AppSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return AppSettingsRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      glucoseUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}glucose_unit'],
      )!,
      weightUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}weight_unit'],
      )!,
      waterUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}water_unit'],
      )!,
      disclaimerAccepted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}disclaimer_accepted'],
      )!,
      healthConnectAttempted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}health_connect_attempted'],
      )!,
      notificationsRequested: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}notifications_requested'],
      )!,
    );
  }

  @override
  $AppSettingsTable createAlias(String alias) {
    return $AppSettingsTable(attachedDatabase, alias);
  }
}

class AppSettingsRow extends DataClass implements Insertable<AppSettingsRow> {
  final int id;
  final String glucoseUnit;
  final String weightUnit;
  final String waterUnit;
  final bool disclaimerAccepted;
  final bool healthConnectAttempted;
  final bool notificationsRequested;
  const AppSettingsRow({
    required this.id,
    required this.glucoseUnit,
    required this.weightUnit,
    required this.waterUnit,
    required this.disclaimerAccepted,
    required this.healthConnectAttempted,
    required this.notificationsRequested,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    map['glucose_unit'] = Variable<String>(glucoseUnit);
    map['weight_unit'] = Variable<String>(weightUnit);
    map['water_unit'] = Variable<String>(waterUnit);
    map['disclaimer_accepted'] = Variable<bool>(disclaimerAccepted);
    map['health_connect_attempted'] = Variable<bool>(healthConnectAttempted);
    map['notifications_requested'] = Variable<bool>(notificationsRequested);
    return map;
  }

  AppSettingsCompanion toCompanion(bool nullToAbsent) {
    return AppSettingsCompanion(
      id: Value(id),
      glucoseUnit: Value(glucoseUnit),
      weightUnit: Value(weightUnit),
      waterUnit: Value(waterUnit),
      disclaimerAccepted: Value(disclaimerAccepted),
      healthConnectAttempted: Value(healthConnectAttempted),
      notificationsRequested: Value(notificationsRequested),
    );
  }

  factory AppSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return AppSettingsRow(
      id: serializer.fromJson<int>(json['id']),
      glucoseUnit: serializer.fromJson<String>(json['glucoseUnit']),
      weightUnit: serializer.fromJson<String>(json['weightUnit']),
      waterUnit: serializer.fromJson<String>(json['waterUnit']),
      disclaimerAccepted: serializer.fromJson<bool>(json['disclaimerAccepted']),
      healthConnectAttempted: serializer.fromJson<bool>(
        json['healthConnectAttempted'],
      ),
      notificationsRequested: serializer.fromJson<bool>(
        json['notificationsRequested'],
      ),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'glucoseUnit': serializer.toJson<String>(glucoseUnit),
      'weightUnit': serializer.toJson<String>(weightUnit),
      'waterUnit': serializer.toJson<String>(waterUnit),
      'disclaimerAccepted': serializer.toJson<bool>(disclaimerAccepted),
      'healthConnectAttempted': serializer.toJson<bool>(healthConnectAttempted),
      'notificationsRequested': serializer.toJson<bool>(notificationsRequested),
    };
  }

  AppSettingsRow copyWith({
    int? id,
    String? glucoseUnit,
    String? weightUnit,
    String? waterUnit,
    bool? disclaimerAccepted,
    bool? healthConnectAttempted,
    bool? notificationsRequested,
  }) => AppSettingsRow(
    id: id ?? this.id,
    glucoseUnit: glucoseUnit ?? this.glucoseUnit,
    weightUnit: weightUnit ?? this.weightUnit,
    waterUnit: waterUnit ?? this.waterUnit,
    disclaimerAccepted: disclaimerAccepted ?? this.disclaimerAccepted,
    healthConnectAttempted:
        healthConnectAttempted ?? this.healthConnectAttempted,
    notificationsRequested:
        notificationsRequested ?? this.notificationsRequested,
  );
  AppSettingsRow copyWithCompanion(AppSettingsCompanion data) {
    return AppSettingsRow(
      id: data.id.present ? data.id.value : this.id,
      glucoseUnit: data.glucoseUnit.present
          ? data.glucoseUnit.value
          : this.glucoseUnit,
      weightUnit: data.weightUnit.present
          ? data.weightUnit.value
          : this.weightUnit,
      waterUnit: data.waterUnit.present ? data.waterUnit.value : this.waterUnit,
      disclaimerAccepted: data.disclaimerAccepted.present
          ? data.disclaimerAccepted.value
          : this.disclaimerAccepted,
      healthConnectAttempted: data.healthConnectAttempted.present
          ? data.healthConnectAttempted.value
          : this.healthConnectAttempted,
      notificationsRequested: data.notificationsRequested.present
          ? data.notificationsRequested.value
          : this.notificationsRequested,
    );
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsRow(')
          ..write('id: $id, ')
          ..write('glucoseUnit: $glucoseUnit, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('waterUnit: $waterUnit, ')
          ..write('disclaimerAccepted: $disclaimerAccepted, ')
          ..write('healthConnectAttempted: $healthConnectAttempted, ')
          ..write('notificationsRequested: $notificationsRequested')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    glucoseUnit,
    weightUnit,
    waterUnit,
    disclaimerAccepted,
    healthConnectAttempted,
    notificationsRequested,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is AppSettingsRow &&
          other.id == this.id &&
          other.glucoseUnit == this.glucoseUnit &&
          other.weightUnit == this.weightUnit &&
          other.waterUnit == this.waterUnit &&
          other.disclaimerAccepted == this.disclaimerAccepted &&
          other.healthConnectAttempted == this.healthConnectAttempted &&
          other.notificationsRequested == this.notificationsRequested);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<String> glucoseUnit;
  final Value<String> weightUnit;
  final Value<String> waterUnit;
  final Value<bool> disclaimerAccepted;
  final Value<bool> healthConnectAttempted;
  final Value<bool> notificationsRequested;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.glucoseUnit = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.waterUnit = const Value.absent(),
    this.disclaimerAccepted = const Value.absent(),
    this.healthConnectAttempted = const Value.absent(),
    this.notificationsRequested = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.glucoseUnit = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.waterUnit = const Value.absent(),
    this.disclaimerAccepted = const Value.absent(),
    this.healthConnectAttempted = const Value.absent(),
    this.notificationsRequested = const Value.absent(),
  });
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? glucoseUnit,
    Expression<String>? weightUnit,
    Expression<String>? waterUnit,
    Expression<bool>? disclaimerAccepted,
    Expression<bool>? healthConnectAttempted,
    Expression<bool>? notificationsRequested,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (glucoseUnit != null) 'glucose_unit': glucoseUnit,
      if (weightUnit != null) 'weight_unit': weightUnit,
      if (waterUnit != null) 'water_unit': waterUnit,
      if (disclaimerAccepted != null) 'disclaimer_accepted': disclaimerAccepted,
      if (healthConnectAttempted != null)
        'health_connect_attempted': healthConnectAttempted,
      if (notificationsRequested != null)
        'notifications_requested': notificationsRequested,
    });
  }

  AppSettingsCompanion copyWith({
    Value<int>? id,
    Value<String>? glucoseUnit,
    Value<String>? weightUnit,
    Value<String>? waterUnit,
    Value<bool>? disclaimerAccepted,
    Value<bool>? healthConnectAttempted,
    Value<bool>? notificationsRequested,
  }) {
    return AppSettingsCompanion(
      id: id ?? this.id,
      glucoseUnit: glucoseUnit ?? this.glucoseUnit,
      weightUnit: weightUnit ?? this.weightUnit,
      waterUnit: waterUnit ?? this.waterUnit,
      disclaimerAccepted: disclaimerAccepted ?? this.disclaimerAccepted,
      healthConnectAttempted:
          healthConnectAttempted ?? this.healthConnectAttempted,
      notificationsRequested:
          notificationsRequested ?? this.notificationsRequested,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (glucoseUnit.present) {
      map['glucose_unit'] = Variable<String>(glucoseUnit.value);
    }
    if (weightUnit.present) {
      map['weight_unit'] = Variable<String>(weightUnit.value);
    }
    if (waterUnit.present) {
      map['water_unit'] = Variable<String>(waterUnit.value);
    }
    if (disclaimerAccepted.present) {
      map['disclaimer_accepted'] = Variable<bool>(disclaimerAccepted.value);
    }
    if (healthConnectAttempted.present) {
      map['health_connect_attempted'] = Variable<bool>(
        healthConnectAttempted.value,
      );
    }
    if (notificationsRequested.present) {
      map['notifications_requested'] = Variable<bool>(
        notificationsRequested.value,
      );
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('AppSettingsCompanion(')
          ..write('id: $id, ')
          ..write('glucoseUnit: $glucoseUnit, ')
          ..write('weightUnit: $weightUnit, ')
          ..write('waterUnit: $waterUnit, ')
          ..write('disclaimerAccepted: $disclaimerAccepted, ')
          ..write('healthConnectAttempted: $healthConnectAttempted, ')
          ..write('notificationsRequested: $notificationsRequested')
          ..write(')'))
        .toString();
  }
}

class $InsulinEventsTable extends InsulinEvents
    with TableInfo<$InsulinEventsTable, InsulinEvent> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $InsulinEventsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtUtcMeta = const VerificationMeta(
    'occurredAtUtc',
  );
  @override
  late final GeneratedColumn<int> occurredAtUtc = GeneratedColumn<int>(
    'occurred_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utcOffsetMinMeta = const VerificationMeta(
    'utcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMin = GeneratedColumn<int>(
    'utc_offset_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  @override
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    check: () =>
        source.isIn(const [RecordSource.manual, RecordSource.appleHealth]),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    check: () => ComparableExpr(notes.length).isSmallerOrEqualValue(500),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitsMeta = const VerificationMeta('units');
  @override
  late final GeneratedColumn<double> units = GeneratedColumn<double>(
    'units',
    aliasedName,
    false,
    check: () =>
        ComparableExpr(units).isBiggerThanValue(0) &
        ComparableExpr(units).isSmallerOrEqualValue(100),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _insulinTypeMeta = const VerificationMeta(
    'insulinType',
  );
  @override
  late final GeneratedColumn<String> insulinType = GeneratedColumn<String>(
    'insulin_type',
    aliasedName,
    true,
    check: () => ComparableExpr(insulinType.length).isSmallerOrEqualValue(100),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    occurredAtUtc,
    utcOffsetMin,
    timeZone,
    localDate,
    createdAtUtc,
    updatedAtUtc,
    source,
    notes,
    units,
    insulinType,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'insulin_events';
  @override
  VerificationContext validateIntegrity(
    Insertable<InsulinEvent> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
        _occurredAtUtcMeta,
        occurredAtUtc.isAcceptableOrUnknown(
          data['occurred_at_utc']!,
          _occurredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    if (data.containsKey('utc_offset_min')) {
      context.handle(
        _utcOffsetMinMeta,
        utcOffsetMin.isAcceptableOrUnknown(
          data['utc_offset_min']!,
          _utcOffsetMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utcOffsetMinMeta);
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timeZoneMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('units')) {
      context.handle(
        _unitsMeta,
        units.isAcceptableOrUnknown(data['units']!, _unitsMeta),
      );
    } else if (isInserting) {
      context.missing(_unitsMeta);
    }
    if (data.containsKey('insulin_type')) {
      context.handle(
        _insulinTypeMeta,
        insulinType.isAcceptableOrUnknown(
          data['insulin_type']!,
          _insulinTypeMeta,
        ),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  InsulinEvent map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return InsulinEvent(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      utcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_min'],
      )!,
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      units: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}units'],
      )!,
      insulinType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}insulin_type'],
      ),
    );
  }

  @override
  $InsulinEventsTable createAlias(String alias) {
    return $InsulinEventsTable(attachedDatabase, alias);
  }
}

class InsulinEvent extends DataClass implements Insertable<InsulinEvent> {
  /// UUID version 4.
  final String id;

  /// When it happened (for sleep: the start).
  final int occurredAtUtc;

  /// Offset from UTC in minutes at that moment.
  final int utcOffsetMin;

  /// IANA name of the phone's time zone.
  final String timeZone;

  /// The calendar day the record belongs to, `YYYY-MM-DD`.
  final String localDate;
  final int createdAtUtc;
  final int updatedAtUtc;
  final String source;
  final String? notes;

  /// Above 0, at most 100. Decimals are allowed.
  final double units;
  final String? insulinType;
  const InsulinEvent({
    required this.id,
    required this.occurredAtUtc,
    required this.utcOffsetMin,
    required this.timeZone,
    required this.localDate,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.source,
    this.notes,
    required this.units,
    this.insulinType,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['occurred_at_utc'] = Variable<int>(occurredAtUtc);
    map['utc_offset_min'] = Variable<int>(utcOffsetMin);
    map['time_zone'] = Variable<String>(timeZone);
    map['local_date'] = Variable<String>(localDate);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['units'] = Variable<double>(units);
    if (!nullToAbsent || insulinType != null) {
      map['insulin_type'] = Variable<String>(insulinType);
    }
    return map;
  }

  InsulinEventsCompanion toCompanion(bool nullToAbsent) {
    return InsulinEventsCompanion(
      id: Value(id),
      occurredAtUtc: Value(occurredAtUtc),
      utcOffsetMin: Value(utcOffsetMin),
      timeZone: Value(timeZone),
      localDate: Value(localDate),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      source: Value(source),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      units: Value(units),
      insulinType: insulinType == null && nullToAbsent
          ? const Value.absent()
          : Value(insulinType),
    );
  }

  factory InsulinEvent.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return InsulinEvent(
      id: serializer.fromJson<String>(json['id']),
      occurredAtUtc: serializer.fromJson<int>(json['occurredAtUtc']),
      utcOffsetMin: serializer.fromJson<int>(json['utcOffsetMin']),
      timeZone: serializer.fromJson<String>(json['timeZone']),
      localDate: serializer.fromJson<String>(json['localDate']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      source: serializer.fromJson<String>(json['source']),
      notes: serializer.fromJson<String?>(json['notes']),
      units: serializer.fromJson<double>(json['units']),
      insulinType: serializer.fromJson<String?>(json['insulinType']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurredAtUtc': serializer.toJson<int>(occurredAtUtc),
      'utcOffsetMin': serializer.toJson<int>(utcOffsetMin),
      'timeZone': serializer.toJson<String>(timeZone),
      'localDate': serializer.toJson<String>(localDate),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'source': serializer.toJson<String>(source),
      'notes': serializer.toJson<String?>(notes),
      'units': serializer.toJson<double>(units),
      'insulinType': serializer.toJson<String?>(insulinType),
    };
  }

  InsulinEvent copyWith({
    String? id,
    int? occurredAtUtc,
    int? utcOffsetMin,
    String? timeZone,
    String? localDate,
    int? createdAtUtc,
    int? updatedAtUtc,
    String? source,
    Value<String?> notes = const Value.absent(),
    double? units,
    Value<String?> insulinType = const Value.absent(),
  }) => InsulinEvent(
    id: id ?? this.id,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
    timeZone: timeZone ?? this.timeZone,
    localDate: localDate ?? this.localDate,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    source: source ?? this.source,
    notes: notes.present ? notes.value : this.notes,
    units: units ?? this.units,
    insulinType: insulinType.present ? insulinType.value : this.insulinType,
  );
  InsulinEvent copyWithCompanion(InsulinEventsCompanion data) {
    return InsulinEvent(
      id: data.id.present ? data.id.value : this.id,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      utcOffsetMin: data.utcOffsetMin.present
          ? data.utcOffsetMin.value
          : this.utcOffsetMin,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      source: data.source.present ? data.source.value : this.source,
      notes: data.notes.present ? data.notes.value : this.notes,
      units: data.units.present ? data.units.value : this.units,
      insulinType: data.insulinType.present
          ? data.insulinType.value
          : this.insulinType,
    );
  }

  @override
  String toString() {
    return (StringBuffer('InsulinEvent(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('units: $units, ')
          ..write('insulinType: $insulinType')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    occurredAtUtc,
    utcOffsetMin,
    timeZone,
    localDate,
    createdAtUtc,
    updatedAtUtc,
    source,
    notes,
    units,
    insulinType,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is InsulinEvent &&
          other.id == this.id &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.utcOffsetMin == this.utcOffsetMin &&
          other.timeZone == this.timeZone &&
          other.localDate == this.localDate &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.source == this.source &&
          other.notes == this.notes &&
          other.units == this.units &&
          other.insulinType == this.insulinType);
}

class InsulinEventsCompanion extends UpdateCompanion<InsulinEvent> {
  final Value<String> id;
  final Value<int> occurredAtUtc;
  final Value<int> utcOffsetMin;
  final Value<String> timeZone;
  final Value<String> localDate;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<String> source;
  final Value<String?> notes;
  final Value<double> units;
  final Value<String?> insulinType;
  final Value<int> rowid;
  const InsulinEventsCompanion({
    this.id = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.utcOffsetMin = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.localDate = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.source = const Value.absent(),
    this.notes = const Value.absent(),
    this.units = const Value.absent(),
    this.insulinType = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  InsulinEventsCompanion.insert({
    required String id,
    required int occurredAtUtc,
    required int utcOffsetMin,
    required String timeZone,
    required String localDate,
    required int createdAtUtc,
    required int updatedAtUtc,
    required String source,
    this.notes = const Value.absent(),
    required double units,
    this.insulinType = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurredAtUtc = Value(occurredAtUtc),
       utcOffsetMin = Value(utcOffsetMin),
       timeZone = Value(timeZone),
       localDate = Value(localDate),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       source = Value(source),
       units = Value(units);
  static Insertable<InsulinEvent> custom({
    Expression<String>? id,
    Expression<int>? occurredAtUtc,
    Expression<int>? utcOffsetMin,
    Expression<String>? timeZone,
    Expression<String>? localDate,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<String>? source,
    Expression<String>? notes,
    Expression<double>? units,
    Expression<String>? insulinType,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (utcOffsetMin != null) 'utc_offset_min': utcOffsetMin,
      if (timeZone != null) 'time_zone': timeZone,
      if (localDate != null) 'local_date': localDate,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (source != null) 'source': source,
      if (notes != null) 'notes': notes,
      if (units != null) 'units': units,
      if (insulinType != null) 'insulin_type': insulinType,
      if (rowid != null) 'rowid': rowid,
    });
  }

  InsulinEventsCompanion copyWith({
    Value<String>? id,
    Value<int>? occurredAtUtc,
    Value<int>? utcOffsetMin,
    Value<String>? timeZone,
    Value<String>? localDate,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<String>? source,
    Value<String?>? notes,
    Value<double>? units,
    Value<String?>? insulinType,
    Value<int>? rowid,
  }) {
    return InsulinEventsCompanion(
      id: id ?? this.id,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
      timeZone: timeZone ?? this.timeZone,
      localDate: localDate ?? this.localDate,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      source: source ?? this.source,
      notes: notes ?? this.notes,
      units: units ?? this.units,
      insulinType: insulinType ?? this.insulinType,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<int>(occurredAtUtc.value);
    }
    if (utcOffsetMin.present) {
      map['utc_offset_min'] = Variable<int>(utcOffsetMin.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (units.present) {
      map['units'] = Variable<double>(units.value);
    }
    if (insulinType.present) {
      map['insulin_type'] = Variable<String>(insulinType.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('InsulinEventsCompanion(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('units: $units, ')
          ..write('insulinType: $insulinType, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $ExerciseSessionsTable extends ExerciseSessions
    with TableInfo<$ExerciseSessionsTable, ExerciseSession> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ExerciseSessionsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtUtcMeta = const VerificationMeta(
    'occurredAtUtc',
  );
  @override
  late final GeneratedColumn<int> occurredAtUtc = GeneratedColumn<int>(
    'occurred_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utcOffsetMinMeta = const VerificationMeta(
    'utcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMin = GeneratedColumn<int>(
    'utc_offset_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  @override
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    check: () =>
        source.isIn(const [RecordSource.manual, RecordSource.appleHealth]),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    check: () => ComparableExpr(notes.length).isSmallerOrEqualValue(500),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activityTypeMeta = const VerificationMeta(
    'activityType',
  );
  @override
  late final GeneratedColumn<String> activityType = GeneratedColumn<String>(
    'activity_type',
    aliasedName,
    false,
    check: () => activityType.isIn(const [
      ActivityType.strength,
      ActivityType.cardio,
      ActivityType.walking,
      ActivityType.other,
    ]),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customNameMeta = const VerificationMeta(
    'customName',
  );
  @override
  late final GeneratedColumn<String> customName = GeneratedColumn<String>(
    'custom_name',
    aliasedName,
    true,
    check: () => ComparableExpr(customName.length).isSmallerOrEqualValue(100),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationMinMeta = const VerificationMeta(
    'durationMin',
  );
  @override
  late final GeneratedColumn<int> durationMin = GeneratedColumn<int>(
    'duration_min',
    aliasedName,
    false,
    check: () => ComparableExpr(durationMin).isBetweenValues(1, 600),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _intensityMeta = const VerificationMeta(
    'intensity',
  );
  @override
  late final GeneratedColumn<String> intensity = GeneratedColumn<String>(
    'intensity',
    aliasedName,
    true,
    check: () => intensity.isIn(const [
      ExerciseIntensity.low,
      ExerciseIntensity.moderate,
      ExerciseIntensity.high,
    ]),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    occurredAtUtc,
    utcOffsetMin,
    timeZone,
    localDate,
    createdAtUtc,
    updatedAtUtc,
    source,
    notes,
    activityType,
    customName,
    durationMin,
    intensity,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'exercise_sessions';
  @override
  VerificationContext validateIntegrity(
    Insertable<ExerciseSession> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
        _occurredAtUtcMeta,
        occurredAtUtc.isAcceptableOrUnknown(
          data['occurred_at_utc']!,
          _occurredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    if (data.containsKey('utc_offset_min')) {
      context.handle(
        _utcOffsetMinMeta,
        utcOffsetMin.isAcceptableOrUnknown(
          data['utc_offset_min']!,
          _utcOffsetMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utcOffsetMinMeta);
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timeZoneMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('activity_type')) {
      context.handle(
        _activityTypeMeta,
        activityType.isAcceptableOrUnknown(
          data['activity_type']!,
          _activityTypeMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_activityTypeMeta);
    }
    if (data.containsKey('custom_name')) {
      context.handle(
        _customNameMeta,
        customName.isAcceptableOrUnknown(data['custom_name']!, _customNameMeta),
      );
    }
    if (data.containsKey('duration_min')) {
      context.handle(
        _durationMinMeta,
        durationMin.isAcceptableOrUnknown(
          data['duration_min']!,
          _durationMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationMinMeta);
    }
    if (data.containsKey('intensity')) {
      context.handle(
        _intensityMeta,
        intensity.isAcceptableOrUnknown(data['intensity']!, _intensityMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  ExerciseSession map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ExerciseSession(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      utcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_min'],
      )!,
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      activityType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_type'],
      )!,
      customName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_name'],
      ),
      durationMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_min'],
      )!,
      intensity: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}intensity'],
      ),
    );
  }

  @override
  $ExerciseSessionsTable createAlias(String alias) {
    return $ExerciseSessionsTable(attachedDatabase, alias);
  }
}

class ExerciseSession extends DataClass implements Insertable<ExerciseSession> {
  /// UUID version 4.
  final String id;

  /// When it happened (for sleep: the start).
  final int occurredAtUtc;

  /// Offset from UTC in minutes at that moment.
  final int utcOffsetMin;

  /// IANA name of the phone's time zone.
  final String timeZone;

  /// The calendar day the record belongs to, `YYYY-MM-DD`.
  final String localDate;
  final int createdAtUtc;
  final int updatedAtUtc;
  final String source;
  final String? notes;
  final String activityType;
  final String? customName;
  final int durationMin;
  final String? intensity;
  const ExerciseSession({
    required this.id,
    required this.occurredAtUtc,
    required this.utcOffsetMin,
    required this.timeZone,
    required this.localDate,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.source,
    this.notes,
    required this.activityType,
    this.customName,
    required this.durationMin,
    this.intensity,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['occurred_at_utc'] = Variable<int>(occurredAtUtc);
    map['utc_offset_min'] = Variable<int>(utcOffsetMin);
    map['time_zone'] = Variable<String>(timeZone);
    map['local_date'] = Variable<String>(localDate);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['activity_type'] = Variable<String>(activityType);
    if (!nullToAbsent || customName != null) {
      map['custom_name'] = Variable<String>(customName);
    }
    map['duration_min'] = Variable<int>(durationMin);
    if (!nullToAbsent || intensity != null) {
      map['intensity'] = Variable<String>(intensity);
    }
    return map;
  }

  ExerciseSessionsCompanion toCompanion(bool nullToAbsent) {
    return ExerciseSessionsCompanion(
      id: Value(id),
      occurredAtUtc: Value(occurredAtUtc),
      utcOffsetMin: Value(utcOffsetMin),
      timeZone: Value(timeZone),
      localDate: Value(localDate),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      source: Value(source),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      activityType: Value(activityType),
      customName: customName == null && nullToAbsent
          ? const Value.absent()
          : Value(customName),
      durationMin: Value(durationMin),
      intensity: intensity == null && nullToAbsent
          ? const Value.absent()
          : Value(intensity),
    );
  }

  factory ExerciseSession.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ExerciseSession(
      id: serializer.fromJson<String>(json['id']),
      occurredAtUtc: serializer.fromJson<int>(json['occurredAtUtc']),
      utcOffsetMin: serializer.fromJson<int>(json['utcOffsetMin']),
      timeZone: serializer.fromJson<String>(json['timeZone']),
      localDate: serializer.fromJson<String>(json['localDate']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      source: serializer.fromJson<String>(json['source']),
      notes: serializer.fromJson<String?>(json['notes']),
      activityType: serializer.fromJson<String>(json['activityType']),
      customName: serializer.fromJson<String?>(json['customName']),
      durationMin: serializer.fromJson<int>(json['durationMin']),
      intensity: serializer.fromJson<String?>(json['intensity']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurredAtUtc': serializer.toJson<int>(occurredAtUtc),
      'utcOffsetMin': serializer.toJson<int>(utcOffsetMin),
      'timeZone': serializer.toJson<String>(timeZone),
      'localDate': serializer.toJson<String>(localDate),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'source': serializer.toJson<String>(source),
      'notes': serializer.toJson<String?>(notes),
      'activityType': serializer.toJson<String>(activityType),
      'customName': serializer.toJson<String?>(customName),
      'durationMin': serializer.toJson<int>(durationMin),
      'intensity': serializer.toJson<String?>(intensity),
    };
  }

  ExerciseSession copyWith({
    String? id,
    int? occurredAtUtc,
    int? utcOffsetMin,
    String? timeZone,
    String? localDate,
    int? createdAtUtc,
    int? updatedAtUtc,
    String? source,
    Value<String?> notes = const Value.absent(),
    String? activityType,
    Value<String?> customName = const Value.absent(),
    int? durationMin,
    Value<String?> intensity = const Value.absent(),
  }) => ExerciseSession(
    id: id ?? this.id,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
    timeZone: timeZone ?? this.timeZone,
    localDate: localDate ?? this.localDate,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    source: source ?? this.source,
    notes: notes.present ? notes.value : this.notes,
    activityType: activityType ?? this.activityType,
    customName: customName.present ? customName.value : this.customName,
    durationMin: durationMin ?? this.durationMin,
    intensity: intensity.present ? intensity.value : this.intensity,
  );
  ExerciseSession copyWithCompanion(ExerciseSessionsCompanion data) {
    return ExerciseSession(
      id: data.id.present ? data.id.value : this.id,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      utcOffsetMin: data.utcOffsetMin.present
          ? data.utcOffsetMin.value
          : this.utcOffsetMin,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      source: data.source.present ? data.source.value : this.source,
      notes: data.notes.present ? data.notes.value : this.notes,
      activityType: data.activityType.present
          ? data.activityType.value
          : this.activityType,
      customName: data.customName.present
          ? data.customName.value
          : this.customName,
      durationMin: data.durationMin.present
          ? data.durationMin.value
          : this.durationMin,
      intensity: data.intensity.present ? data.intensity.value : this.intensity,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseSession(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('activityType: $activityType, ')
          ..write('customName: $customName, ')
          ..write('durationMin: $durationMin, ')
          ..write('intensity: $intensity')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    occurredAtUtc,
    utcOffsetMin,
    timeZone,
    localDate,
    createdAtUtc,
    updatedAtUtc,
    source,
    notes,
    activityType,
    customName,
    durationMin,
    intensity,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ExerciseSession &&
          other.id == this.id &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.utcOffsetMin == this.utcOffsetMin &&
          other.timeZone == this.timeZone &&
          other.localDate == this.localDate &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.source == this.source &&
          other.notes == this.notes &&
          other.activityType == this.activityType &&
          other.customName == this.customName &&
          other.durationMin == this.durationMin &&
          other.intensity == this.intensity);
}

class ExerciseSessionsCompanion extends UpdateCompanion<ExerciseSession> {
  final Value<String> id;
  final Value<int> occurredAtUtc;
  final Value<int> utcOffsetMin;
  final Value<String> timeZone;
  final Value<String> localDate;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<String> source;
  final Value<String?> notes;
  final Value<String> activityType;
  final Value<String?> customName;
  final Value<int> durationMin;
  final Value<String?> intensity;
  final Value<int> rowid;
  const ExerciseSessionsCompanion({
    this.id = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.utcOffsetMin = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.localDate = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.source = const Value.absent(),
    this.notes = const Value.absent(),
    this.activityType = const Value.absent(),
    this.customName = const Value.absent(),
    this.durationMin = const Value.absent(),
    this.intensity = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ExerciseSessionsCompanion.insert({
    required String id,
    required int occurredAtUtc,
    required int utcOffsetMin,
    required String timeZone,
    required String localDate,
    required int createdAtUtc,
    required int updatedAtUtc,
    required String source,
    this.notes = const Value.absent(),
    required String activityType,
    this.customName = const Value.absent(),
    required int durationMin,
    this.intensity = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurredAtUtc = Value(occurredAtUtc),
       utcOffsetMin = Value(utcOffsetMin),
       timeZone = Value(timeZone),
       localDate = Value(localDate),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       source = Value(source),
       activityType = Value(activityType),
       durationMin = Value(durationMin);
  static Insertable<ExerciseSession> custom({
    Expression<String>? id,
    Expression<int>? occurredAtUtc,
    Expression<int>? utcOffsetMin,
    Expression<String>? timeZone,
    Expression<String>? localDate,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<String>? source,
    Expression<String>? notes,
    Expression<String>? activityType,
    Expression<String>? customName,
    Expression<int>? durationMin,
    Expression<String>? intensity,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (utcOffsetMin != null) 'utc_offset_min': utcOffsetMin,
      if (timeZone != null) 'time_zone': timeZone,
      if (localDate != null) 'local_date': localDate,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (source != null) 'source': source,
      if (notes != null) 'notes': notes,
      if (activityType != null) 'activity_type': activityType,
      if (customName != null) 'custom_name': customName,
      if (durationMin != null) 'duration_min': durationMin,
      if (intensity != null) 'intensity': intensity,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ExerciseSessionsCompanion copyWith({
    Value<String>? id,
    Value<int>? occurredAtUtc,
    Value<int>? utcOffsetMin,
    Value<String>? timeZone,
    Value<String>? localDate,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<String>? source,
    Value<String?>? notes,
    Value<String>? activityType,
    Value<String?>? customName,
    Value<int>? durationMin,
    Value<String?>? intensity,
    Value<int>? rowid,
  }) {
    return ExerciseSessionsCompanion(
      id: id ?? this.id,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
      timeZone: timeZone ?? this.timeZone,
      localDate: localDate ?? this.localDate,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      source: source ?? this.source,
      notes: notes ?? this.notes,
      activityType: activityType ?? this.activityType,
      customName: customName ?? this.customName,
      durationMin: durationMin ?? this.durationMin,
      intensity: intensity ?? this.intensity,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<int>(occurredAtUtc.value);
    }
    if (utcOffsetMin.present) {
      map['utc_offset_min'] = Variable<int>(utcOffsetMin.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (activityType.present) {
      map['activity_type'] = Variable<String>(activityType.value);
    }
    if (customName.present) {
      map['custom_name'] = Variable<String>(customName.value);
    }
    if (durationMin.present) {
      map['duration_min'] = Variable<int>(durationMin.value);
    }
    if (intensity.present) {
      map['intensity'] = Variable<String>(intensity.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ExerciseSessionsCompanion(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('activityType: $activityType, ')
          ..write('customName: $customName, ')
          ..write('durationMin: $durationMin, ')
          ..write('intensity: $intensity, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SleepRecordsTable extends SleepRecords
    with TableInfo<$SleepRecordsTable, SleepRecord> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SleepRecordsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtUtcMeta = const VerificationMeta(
    'occurredAtUtc',
  );
  @override
  late final GeneratedColumn<int> occurredAtUtc = GeneratedColumn<int>(
    'occurred_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utcOffsetMinMeta = const VerificationMeta(
    'utcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMin = GeneratedColumn<int>(
    'utc_offset_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  @override
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    check: () =>
        source.isIn(const [RecordSource.manual, RecordSource.appleHealth]),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    check: () => ComparableExpr(notes.length).isSmallerOrEqualValue(500),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _endUtcMeta = const VerificationMeta('endUtc');
  @override
  late final GeneratedColumn<int> endUtc = GeneratedColumn<int>(
    'end_utc',
    aliasedName,
    false,
    check: () =>
        ComparableExpr(endUtc).isBiggerThan(occurredAtUtc) &
        ComparableExpr((endUtc - occurredAtUtc))
            .isSmallerOrEqualValue(Duration.millisecondsPerDay),
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _endUtcOffsetMinMeta = const VerificationMeta(
    'endUtcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> endUtcOffsetMin = GeneratedColumn<int>(
    'end_utc_offset_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    occurredAtUtc,
    utcOffsetMin,
    timeZone,
    localDate,
    createdAtUtc,
    updatedAtUtc,
    source,
    notes,
    endUtc,
    endUtcOffsetMin,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'sleep_records';
  @override
  VerificationContext validateIntegrity(
    Insertable<SleepRecord> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
        _occurredAtUtcMeta,
        occurredAtUtc.isAcceptableOrUnknown(
          data['occurred_at_utc']!,
          _occurredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    if (data.containsKey('utc_offset_min')) {
      context.handle(
        _utcOffsetMinMeta,
        utcOffsetMin.isAcceptableOrUnknown(
          data['utc_offset_min']!,
          _utcOffsetMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utcOffsetMinMeta);
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timeZoneMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('end_utc')) {
      context.handle(
        _endUtcMeta,
        endUtc.isAcceptableOrUnknown(data['end_utc']!, _endUtcMeta),
      );
    } else if (isInserting) {
      context.missing(_endUtcMeta);
    }
    if (data.containsKey('end_utc_offset_min')) {
      context.handle(
        _endUtcOffsetMinMeta,
        endUtcOffsetMin.isAcceptableOrUnknown(
          data['end_utc_offset_min']!,
          _endUtcOffsetMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_endUtcOffsetMinMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SleepRecord map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SleepRecord(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      utcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_min'],
      )!,
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      endUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_utc'],
      )!,
      endUtcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}end_utc_offset_min'],
      )!,
    );
  }

  @override
  $SleepRecordsTable createAlias(String alias) {
    return $SleepRecordsTable(attachedDatabase, alias);
  }
}

class SleepRecord extends DataClass implements Insertable<SleepRecord> {
  /// UUID version 4.
  final String id;

  /// When it happened (for sleep: the start).
  final int occurredAtUtc;

  /// Offset from UTC in minutes at that moment.
  final int utcOffsetMin;

  /// IANA name of the phone's time zone.
  final String timeZone;

  /// The calendar day the record belongs to, `YYYY-MM-DD`.
  final String localDate;
  final int createdAtUtc;
  final int updatedAtUtc;
  final String source;
  final String? notes;

  /// Later than the start, and at most 24 hours later.
  final int endUtc;

  /// Offset from UTC in minutes at the end.
  final int endUtcOffsetMin;
  const SleepRecord({
    required this.id,
    required this.occurredAtUtc,
    required this.utcOffsetMin,
    required this.timeZone,
    required this.localDate,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.source,
    this.notes,
    required this.endUtc,
    required this.endUtcOffsetMin,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['occurred_at_utc'] = Variable<int>(occurredAtUtc);
    map['utc_offset_min'] = Variable<int>(utcOffsetMin);
    map['time_zone'] = Variable<String>(timeZone);
    map['local_date'] = Variable<String>(localDate);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['end_utc'] = Variable<int>(endUtc);
    map['end_utc_offset_min'] = Variable<int>(endUtcOffsetMin);
    return map;
  }

  SleepRecordsCompanion toCompanion(bool nullToAbsent) {
    return SleepRecordsCompanion(
      id: Value(id),
      occurredAtUtc: Value(occurredAtUtc),
      utcOffsetMin: Value(utcOffsetMin),
      timeZone: Value(timeZone),
      localDate: Value(localDate),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      source: Value(source),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      endUtc: Value(endUtc),
      endUtcOffsetMin: Value(endUtcOffsetMin),
    );
  }

  factory SleepRecord.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SleepRecord(
      id: serializer.fromJson<String>(json['id']),
      occurredAtUtc: serializer.fromJson<int>(json['occurredAtUtc']),
      utcOffsetMin: serializer.fromJson<int>(json['utcOffsetMin']),
      timeZone: serializer.fromJson<String>(json['timeZone']),
      localDate: serializer.fromJson<String>(json['localDate']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      source: serializer.fromJson<String>(json['source']),
      notes: serializer.fromJson<String?>(json['notes']),
      endUtc: serializer.fromJson<int>(json['endUtc']),
      endUtcOffsetMin: serializer.fromJson<int>(json['endUtcOffsetMin']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurredAtUtc': serializer.toJson<int>(occurredAtUtc),
      'utcOffsetMin': serializer.toJson<int>(utcOffsetMin),
      'timeZone': serializer.toJson<String>(timeZone),
      'localDate': serializer.toJson<String>(localDate),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'source': serializer.toJson<String>(source),
      'notes': serializer.toJson<String?>(notes),
      'endUtc': serializer.toJson<int>(endUtc),
      'endUtcOffsetMin': serializer.toJson<int>(endUtcOffsetMin),
    };
  }

  SleepRecord copyWith({
    String? id,
    int? occurredAtUtc,
    int? utcOffsetMin,
    String? timeZone,
    String? localDate,
    int? createdAtUtc,
    int? updatedAtUtc,
    String? source,
    Value<String?> notes = const Value.absent(),
    int? endUtc,
    int? endUtcOffsetMin,
  }) => SleepRecord(
    id: id ?? this.id,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
    timeZone: timeZone ?? this.timeZone,
    localDate: localDate ?? this.localDate,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    source: source ?? this.source,
    notes: notes.present ? notes.value : this.notes,
    endUtc: endUtc ?? this.endUtc,
    endUtcOffsetMin: endUtcOffsetMin ?? this.endUtcOffsetMin,
  );
  SleepRecord copyWithCompanion(SleepRecordsCompanion data) {
    return SleepRecord(
      id: data.id.present ? data.id.value : this.id,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      utcOffsetMin: data.utcOffsetMin.present
          ? data.utcOffsetMin.value
          : this.utcOffsetMin,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      source: data.source.present ? data.source.value : this.source,
      notes: data.notes.present ? data.notes.value : this.notes,
      endUtc: data.endUtc.present ? data.endUtc.value : this.endUtc,
      endUtcOffsetMin: data.endUtcOffsetMin.present
          ? data.endUtcOffsetMin.value
          : this.endUtcOffsetMin,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SleepRecord(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('endUtc: $endUtc, ')
          ..write('endUtcOffsetMin: $endUtcOffsetMin')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    occurredAtUtc,
    utcOffsetMin,
    timeZone,
    localDate,
    createdAtUtc,
    updatedAtUtc,
    source,
    notes,
    endUtc,
    endUtcOffsetMin,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SleepRecord &&
          other.id == this.id &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.utcOffsetMin == this.utcOffsetMin &&
          other.timeZone == this.timeZone &&
          other.localDate == this.localDate &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.source == this.source &&
          other.notes == this.notes &&
          other.endUtc == this.endUtc &&
          other.endUtcOffsetMin == this.endUtcOffsetMin);
}

class SleepRecordsCompanion extends UpdateCompanion<SleepRecord> {
  final Value<String> id;
  final Value<int> occurredAtUtc;
  final Value<int> utcOffsetMin;
  final Value<String> timeZone;
  final Value<String> localDate;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<String> source;
  final Value<String?> notes;
  final Value<int> endUtc;
  final Value<int> endUtcOffsetMin;
  final Value<int> rowid;
  const SleepRecordsCompanion({
    this.id = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.utcOffsetMin = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.localDate = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.source = const Value.absent(),
    this.notes = const Value.absent(),
    this.endUtc = const Value.absent(),
    this.endUtcOffsetMin = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SleepRecordsCompanion.insert({
    required String id,
    required int occurredAtUtc,
    required int utcOffsetMin,
    required String timeZone,
    required String localDate,
    required int createdAtUtc,
    required int updatedAtUtc,
    required String source,
    this.notes = const Value.absent(),
    required int endUtc,
    required int endUtcOffsetMin,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurredAtUtc = Value(occurredAtUtc),
       utcOffsetMin = Value(utcOffsetMin),
       timeZone = Value(timeZone),
       localDate = Value(localDate),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       source = Value(source),
       endUtc = Value(endUtc),
       endUtcOffsetMin = Value(endUtcOffsetMin);
  static Insertable<SleepRecord> custom({
    Expression<String>? id,
    Expression<int>? occurredAtUtc,
    Expression<int>? utcOffsetMin,
    Expression<String>? timeZone,
    Expression<String>? localDate,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<String>? source,
    Expression<String>? notes,
    Expression<int>? endUtc,
    Expression<int>? endUtcOffsetMin,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (utcOffsetMin != null) 'utc_offset_min': utcOffsetMin,
      if (timeZone != null) 'time_zone': timeZone,
      if (localDate != null) 'local_date': localDate,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (source != null) 'source': source,
      if (notes != null) 'notes': notes,
      if (endUtc != null) 'end_utc': endUtc,
      if (endUtcOffsetMin != null) 'end_utc_offset_min': endUtcOffsetMin,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SleepRecordsCompanion copyWith({
    Value<String>? id,
    Value<int>? occurredAtUtc,
    Value<int>? utcOffsetMin,
    Value<String>? timeZone,
    Value<String>? localDate,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<String>? source,
    Value<String?>? notes,
    Value<int>? endUtc,
    Value<int>? endUtcOffsetMin,
    Value<int>? rowid,
  }) {
    return SleepRecordsCompanion(
      id: id ?? this.id,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
      timeZone: timeZone ?? this.timeZone,
      localDate: localDate ?? this.localDate,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      source: source ?? this.source,
      notes: notes ?? this.notes,
      endUtc: endUtc ?? this.endUtc,
      endUtcOffsetMin: endUtcOffsetMin ?? this.endUtcOffsetMin,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<int>(occurredAtUtc.value);
    }
    if (utcOffsetMin.present) {
      map['utc_offset_min'] = Variable<int>(utcOffsetMin.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (endUtc.present) {
      map['end_utc'] = Variable<int>(endUtc.value);
    }
    if (endUtcOffsetMin.present) {
      map['end_utc_offset_min'] = Variable<int>(endUtcOffsetMin.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SleepRecordsCompanion(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('endUtc: $endUtc, ')
          ..write('endUtcOffsetMin: $endUtcOffsetMin, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WeightMeasurementsTable extends WeightMeasurements
    with TableInfo<$WeightMeasurementsTable, WeightMeasurement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WeightMeasurementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtUtcMeta = const VerificationMeta(
    'occurredAtUtc',
  );
  @override
  late final GeneratedColumn<int> occurredAtUtc = GeneratedColumn<int>(
    'occurred_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utcOffsetMinMeta = const VerificationMeta(
    'utcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMin = GeneratedColumn<int>(
    'utc_offset_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  @override
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    check: () =>
        source.isIn(const [RecordSource.manual, RecordSource.appleHealth]),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    check: () => ComparableExpr(notes.length).isSmallerOrEqualValue(500),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    check: () => ComparableExpr(weightKg).isBetweenValues(20, 400),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    occurredAtUtc,
    utcOffsetMin,
    timeZone,
    localDate,
    createdAtUtc,
    updatedAtUtc,
    source,
    notes,
    weightKg,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'weight_measurements';
  @override
  VerificationContext validateIntegrity(
    Insertable<WeightMeasurement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
        _occurredAtUtcMeta,
        occurredAtUtc.isAcceptableOrUnknown(
          data['occurred_at_utc']!,
          _occurredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    if (data.containsKey('utc_offset_min')) {
      context.handle(
        _utcOffsetMinMeta,
        utcOffsetMin.isAcceptableOrUnknown(
          data['utc_offset_min']!,
          _utcOffsetMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utcOffsetMinMeta);
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timeZoneMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    } else if (isInserting) {
      context.missing(_weightKgMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WeightMeasurement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WeightMeasurement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      utcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_min'],
      )!,
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
    );
  }

  @override
  $WeightMeasurementsTable createAlias(String alias) {
    return $WeightMeasurementsTable(attachedDatabase, alias);
  }
}

class WeightMeasurement extends DataClass
    implements Insertable<WeightMeasurement> {
  /// UUID version 4.
  final String id;

  /// When it happened (for sleep: the start).
  final int occurredAtUtc;

  /// Offset from UTC in minutes at that moment.
  final int utcOffsetMin;

  /// IANA name of the phone's time zone.
  final String timeZone;

  /// The calendar day the record belongs to, `YYYY-MM-DD`.
  final String localDate;
  final int createdAtUtc;
  final int updatedAtUtc;
  final String source;
  final String? notes;

  /// 20 to 400, rounded to 2 decimals before it is stored.
  final double weightKg;
  const WeightMeasurement({
    required this.id,
    required this.occurredAtUtc,
    required this.utcOffsetMin,
    required this.timeZone,
    required this.localDate,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.source,
    this.notes,
    required this.weightKg,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['occurred_at_utc'] = Variable<int>(occurredAtUtc);
    map['utc_offset_min'] = Variable<int>(utcOffsetMin);
    map['time_zone'] = Variable<String>(timeZone);
    map['local_date'] = Variable<String>(localDate);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['weight_kg'] = Variable<double>(weightKg);
    return map;
  }

  WeightMeasurementsCompanion toCompanion(bool nullToAbsent) {
    return WeightMeasurementsCompanion(
      id: Value(id),
      occurredAtUtc: Value(occurredAtUtc),
      utcOffsetMin: Value(utcOffsetMin),
      timeZone: Value(timeZone),
      localDate: Value(localDate),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      source: Value(source),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      weightKg: Value(weightKg),
    );
  }

  factory WeightMeasurement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WeightMeasurement(
      id: serializer.fromJson<String>(json['id']),
      occurredAtUtc: serializer.fromJson<int>(json['occurredAtUtc']),
      utcOffsetMin: serializer.fromJson<int>(json['utcOffsetMin']),
      timeZone: serializer.fromJson<String>(json['timeZone']),
      localDate: serializer.fromJson<String>(json['localDate']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      source: serializer.fromJson<String>(json['source']),
      notes: serializer.fromJson<String?>(json['notes']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurredAtUtc': serializer.toJson<int>(occurredAtUtc),
      'utcOffsetMin': serializer.toJson<int>(utcOffsetMin),
      'timeZone': serializer.toJson<String>(timeZone),
      'localDate': serializer.toJson<String>(localDate),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'source': serializer.toJson<String>(source),
      'notes': serializer.toJson<String?>(notes),
      'weightKg': serializer.toJson<double>(weightKg),
    };
  }

  WeightMeasurement copyWith({
    String? id,
    int? occurredAtUtc,
    int? utcOffsetMin,
    String? timeZone,
    String? localDate,
    int? createdAtUtc,
    int? updatedAtUtc,
    String? source,
    Value<String?> notes = const Value.absent(),
    double? weightKg,
  }) => WeightMeasurement(
    id: id ?? this.id,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
    timeZone: timeZone ?? this.timeZone,
    localDate: localDate ?? this.localDate,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    source: source ?? this.source,
    notes: notes.present ? notes.value : this.notes,
    weightKg: weightKg ?? this.weightKg,
  );
  WeightMeasurement copyWithCompanion(WeightMeasurementsCompanion data) {
    return WeightMeasurement(
      id: data.id.present ? data.id.value : this.id,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      utcOffsetMin: data.utcOffsetMin.present
          ? data.utcOffsetMin.value
          : this.utcOffsetMin,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      source: data.source.present ? data.source.value : this.source,
      notes: data.notes.present ? data.notes.value : this.notes,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WeightMeasurement(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('weightKg: $weightKg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    occurredAtUtc,
    utcOffsetMin,
    timeZone,
    localDate,
    createdAtUtc,
    updatedAtUtc,
    source,
    notes,
    weightKg,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WeightMeasurement &&
          other.id == this.id &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.utcOffsetMin == this.utcOffsetMin &&
          other.timeZone == this.timeZone &&
          other.localDate == this.localDate &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.source == this.source &&
          other.notes == this.notes &&
          other.weightKg == this.weightKg);
}

class WeightMeasurementsCompanion extends UpdateCompanion<WeightMeasurement> {
  final Value<String> id;
  final Value<int> occurredAtUtc;
  final Value<int> utcOffsetMin;
  final Value<String> timeZone;
  final Value<String> localDate;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<String> source;
  final Value<String?> notes;
  final Value<double> weightKg;
  final Value<int> rowid;
  const WeightMeasurementsCompanion({
    this.id = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.utcOffsetMin = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.localDate = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.source = const Value.absent(),
    this.notes = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WeightMeasurementsCompanion.insert({
    required String id,
    required int occurredAtUtc,
    required int utcOffsetMin,
    required String timeZone,
    required String localDate,
    required int createdAtUtc,
    required int updatedAtUtc,
    required String source,
    this.notes = const Value.absent(),
    required double weightKg,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurredAtUtc = Value(occurredAtUtc),
       utcOffsetMin = Value(utcOffsetMin),
       timeZone = Value(timeZone),
       localDate = Value(localDate),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       source = Value(source),
       weightKg = Value(weightKg);
  static Insertable<WeightMeasurement> custom({
    Expression<String>? id,
    Expression<int>? occurredAtUtc,
    Expression<int>? utcOffsetMin,
    Expression<String>? timeZone,
    Expression<String>? localDate,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<String>? source,
    Expression<String>? notes,
    Expression<double>? weightKg,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (utcOffsetMin != null) 'utc_offset_min': utcOffsetMin,
      if (timeZone != null) 'time_zone': timeZone,
      if (localDate != null) 'local_date': localDate,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (source != null) 'source': source,
      if (notes != null) 'notes': notes,
      if (weightKg != null) 'weight_kg': weightKg,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WeightMeasurementsCompanion copyWith({
    Value<String>? id,
    Value<int>? occurredAtUtc,
    Value<int>? utcOffsetMin,
    Value<String>? timeZone,
    Value<String>? localDate,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<String>? source,
    Value<String?>? notes,
    Value<double>? weightKg,
    Value<int>? rowid,
  }) {
    return WeightMeasurementsCompanion(
      id: id ?? this.id,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
      timeZone: timeZone ?? this.timeZone,
      localDate: localDate ?? this.localDate,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      source: source ?? this.source,
      notes: notes ?? this.notes,
      weightKg: weightKg ?? this.weightKg,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<int>(occurredAtUtc.value);
    }
    if (utcOffsetMin.present) {
      map['utc_offset_min'] = Variable<int>(utcOffsetMin.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WeightMeasurementsCompanion(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('weightKg: $weightKg, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SupplementIntakesTable extends SupplementIntakes
    with TableInfo<$SupplementIntakesTable, SupplementIntake> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SupplementIntakesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _occurredAtUtcMeta = const VerificationMeta(
    'occurredAtUtc',
  );
  @override
  late final GeneratedColumn<int> occurredAtUtc = GeneratedColumn<int>(
    'occurred_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _utcOffsetMinMeta = const VerificationMeta(
    'utcOffsetMin',
  );
  @override
  late final GeneratedColumn<int> utcOffsetMin = GeneratedColumn<int>(
    'utc_offset_min',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _timeZoneMeta = const VerificationMeta(
    'timeZone',
  );
  @override
  late final GeneratedColumn<String> timeZone = GeneratedColumn<String>(
    'time_zone',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _localDateMeta = const VerificationMeta(
    'localDate',
  );
  @override
  late final GeneratedColumn<String> localDate = GeneratedColumn<String>(
    'local_date',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _createdAtUtcMeta = const VerificationMeta(
    'createdAtUtc',
  );
  @override
  late final GeneratedColumn<int> createdAtUtc = GeneratedColumn<int>(
    'created_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtUtcMeta = const VerificationMeta(
    'updatedAtUtc',
  );
  @override
  late final GeneratedColumn<int> updatedAtUtc = GeneratedColumn<int>(
    'updated_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    check: () =>
        source.isIn(const [RecordSource.manual, RecordSource.appleHealth]),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    check: () => ComparableExpr(notes.length).isSmallerOrEqualValue(500),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    check: () => ComparableExpr(name.length).isSmallerOrEqualValue(100),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _amountMeta = const VerificationMeta('amount');
  @override
  late final GeneratedColumn<double> amount = GeneratedColumn<double>(
    'amount',
    aliasedName,
    true,
    check: () => ComparableExpr(amount).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _amountUnitMeta = const VerificationMeta(
    'amountUnit',
  );
  @override
  late final GeneratedColumn<String> amountUnit = GeneratedColumn<String>(
    'amount_unit',
    aliasedName,
    true,
    check: () => ComparableExpr(amountUnit.length).isSmallerOrEqualValue(20),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    occurredAtUtc,
    utcOffsetMin,
    timeZone,
    localDate,
    createdAtUtc,
    updatedAtUtc,
    source,
    notes,
    name,
    amount,
    amountUnit,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'supplement_intakes';
  @override
  VerificationContext validateIntegrity(
    Insertable<SupplementIntake> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('occurred_at_utc')) {
      context.handle(
        _occurredAtUtcMeta,
        occurredAtUtc.isAcceptableOrUnknown(
          data['occurred_at_utc']!,
          _occurredAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_occurredAtUtcMeta);
    }
    if (data.containsKey('utc_offset_min')) {
      context.handle(
        _utcOffsetMinMeta,
        utcOffsetMin.isAcceptableOrUnknown(
          data['utc_offset_min']!,
          _utcOffsetMinMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_utcOffsetMinMeta);
    }
    if (data.containsKey('time_zone')) {
      context.handle(
        _timeZoneMeta,
        timeZone.isAcceptableOrUnknown(data['time_zone']!, _timeZoneMeta),
      );
    } else if (isInserting) {
      context.missing(_timeZoneMeta);
    }
    if (data.containsKey('local_date')) {
      context.handle(
        _localDateMeta,
        localDate.isAcceptableOrUnknown(data['local_date']!, _localDateMeta),
      );
    } else if (isInserting) {
      context.missing(_localDateMeta);
    }
    if (data.containsKey('created_at_utc')) {
      context.handle(
        _createdAtUtcMeta,
        createdAtUtc.isAcceptableOrUnknown(
          data['created_at_utc']!,
          _createdAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_createdAtUtcMeta);
    }
    if (data.containsKey('updated_at_utc')) {
      context.handle(
        _updatedAtUtcMeta,
        updatedAtUtc.isAcceptableOrUnknown(
          data['updated_at_utc']!,
          _updatedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_updatedAtUtcMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('amount')) {
      context.handle(
        _amountMeta,
        amount.isAcceptableOrUnknown(data['amount']!, _amountMeta),
      );
    }
    if (data.containsKey('amount_unit')) {
      context.handle(
        _amountUnitMeta,
        amountUnit.isAcceptableOrUnknown(data['amount_unit']!, _amountUnitMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SupplementIntake map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SupplementIntake(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      occurredAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}occurred_at_utc'],
      )!,
      utcOffsetMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}utc_offset_min'],
      )!,
      timeZone: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}time_zone'],
      )!,
      localDate: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}local_date'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      amount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}amount'],
      ),
      amountUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}amount_unit'],
      ),
    );
  }

  @override
  $SupplementIntakesTable createAlias(String alias) {
    return $SupplementIntakesTable(attachedDatabase, alias);
  }
}

class SupplementIntake extends DataClass
    implements Insertable<SupplementIntake> {
  /// UUID version 4.
  final String id;

  /// When it happened (for sleep: the start).
  final int occurredAtUtc;

  /// Offset from UTC in minutes at that moment.
  final int utcOffsetMin;

  /// IANA name of the phone's time zone.
  final String timeZone;

  /// The calendar day the record belongs to, `YYYY-MM-DD`.
  final String localDate;
  final int createdAtUtc;
  final int updatedAtUtc;
  final String source;
  final String? notes;
  final String name;

  /// 0 or more, or nothing if the user gave no amount.
  final double? amount;
  final String? amountUnit;
  const SupplementIntake({
    required this.id,
    required this.occurredAtUtc,
    required this.utcOffsetMin,
    required this.timeZone,
    required this.localDate,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.source,
    this.notes,
    required this.name,
    this.amount,
    this.amountUnit,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['occurred_at_utc'] = Variable<int>(occurredAtUtc);
    map['utc_offset_min'] = Variable<int>(utcOffsetMin);
    map['time_zone'] = Variable<String>(timeZone);
    map['local_date'] = Variable<String>(localDate);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || amount != null) {
      map['amount'] = Variable<double>(amount);
    }
    if (!nullToAbsent || amountUnit != null) {
      map['amount_unit'] = Variable<String>(amountUnit);
    }
    return map;
  }

  SupplementIntakesCompanion toCompanion(bool nullToAbsent) {
    return SupplementIntakesCompanion(
      id: Value(id),
      occurredAtUtc: Value(occurredAtUtc),
      utcOffsetMin: Value(utcOffsetMin),
      timeZone: Value(timeZone),
      localDate: Value(localDate),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
      source: Value(source),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      name: Value(name),
      amount: amount == null && nullToAbsent
          ? const Value.absent()
          : Value(amount),
      amountUnit: amountUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(amountUnit),
    );
  }

  factory SupplementIntake.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SupplementIntake(
      id: serializer.fromJson<String>(json['id']),
      occurredAtUtc: serializer.fromJson<int>(json['occurredAtUtc']),
      utcOffsetMin: serializer.fromJson<int>(json['utcOffsetMin']),
      timeZone: serializer.fromJson<String>(json['timeZone']),
      localDate: serializer.fromJson<String>(json['localDate']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      source: serializer.fromJson<String>(json['source']),
      notes: serializer.fromJson<String?>(json['notes']),
      name: serializer.fromJson<String>(json['name']),
      amount: serializer.fromJson<double?>(json['amount']),
      amountUnit: serializer.fromJson<String?>(json['amountUnit']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'occurredAtUtc': serializer.toJson<int>(occurredAtUtc),
      'utcOffsetMin': serializer.toJson<int>(utcOffsetMin),
      'timeZone': serializer.toJson<String>(timeZone),
      'localDate': serializer.toJson<String>(localDate),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
      'source': serializer.toJson<String>(source),
      'notes': serializer.toJson<String?>(notes),
      'name': serializer.toJson<String>(name),
      'amount': serializer.toJson<double?>(amount),
      'amountUnit': serializer.toJson<String?>(amountUnit),
    };
  }

  SupplementIntake copyWith({
    String? id,
    int? occurredAtUtc,
    int? utcOffsetMin,
    String? timeZone,
    String? localDate,
    int? createdAtUtc,
    int? updatedAtUtc,
    String? source,
    Value<String?> notes = const Value.absent(),
    String? name,
    Value<double?> amount = const Value.absent(),
    Value<String?> amountUnit = const Value.absent(),
  }) => SupplementIntake(
    id: id ?? this.id,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
    timeZone: timeZone ?? this.timeZone,
    localDate: localDate ?? this.localDate,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    source: source ?? this.source,
    notes: notes.present ? notes.value : this.notes,
    name: name ?? this.name,
    amount: amount.present ? amount.value : this.amount,
    amountUnit: amountUnit.present ? amountUnit.value : this.amountUnit,
  );
  SupplementIntake copyWithCompanion(SupplementIntakesCompanion data) {
    return SupplementIntake(
      id: data.id.present ? data.id.value : this.id,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      utcOffsetMin: data.utcOffsetMin.present
          ? data.utcOffsetMin.value
          : this.utcOffsetMin,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
      source: data.source.present ? data.source.value : this.source,
      notes: data.notes.present ? data.notes.value : this.notes,
      name: data.name.present ? data.name.value : this.name,
      amount: data.amount.present ? data.amount.value : this.amount,
      amountUnit: data.amountUnit.present
          ? data.amountUnit.value
          : this.amountUnit,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SupplementIntake(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('amountUnit: $amountUnit')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    occurredAtUtc,
    utcOffsetMin,
    timeZone,
    localDate,
    createdAtUtc,
    updatedAtUtc,
    source,
    notes,
    name,
    amount,
    amountUnit,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SupplementIntake &&
          other.id == this.id &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.utcOffsetMin == this.utcOffsetMin &&
          other.timeZone == this.timeZone &&
          other.localDate == this.localDate &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.source == this.source &&
          other.notes == this.notes &&
          other.name == this.name &&
          other.amount == this.amount &&
          other.amountUnit == this.amountUnit);
}

class SupplementIntakesCompanion extends UpdateCompanion<SupplementIntake> {
  final Value<String> id;
  final Value<int> occurredAtUtc;
  final Value<int> utcOffsetMin;
  final Value<String> timeZone;
  final Value<String> localDate;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<String> source;
  final Value<String?> notes;
  final Value<String> name;
  final Value<double?> amount;
  final Value<String?> amountUnit;
  final Value<int> rowid;
  const SupplementIntakesCompanion({
    this.id = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.utcOffsetMin = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.localDate = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.source = const Value.absent(),
    this.notes = const Value.absent(),
    this.name = const Value.absent(),
    this.amount = const Value.absent(),
    this.amountUnit = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SupplementIntakesCompanion.insert({
    required String id,
    required int occurredAtUtc,
    required int utcOffsetMin,
    required String timeZone,
    required String localDate,
    required int createdAtUtc,
    required int updatedAtUtc,
    required String source,
    this.notes = const Value.absent(),
    required String name,
    this.amount = const Value.absent(),
    this.amountUnit = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurredAtUtc = Value(occurredAtUtc),
       utcOffsetMin = Value(utcOffsetMin),
       timeZone = Value(timeZone),
       localDate = Value(localDate),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       source = Value(source),
       name = Value(name);
  static Insertable<SupplementIntake> custom({
    Expression<String>? id,
    Expression<int>? occurredAtUtc,
    Expression<int>? utcOffsetMin,
    Expression<String>? timeZone,
    Expression<String>? localDate,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<String>? source,
    Expression<String>? notes,
    Expression<String>? name,
    Expression<double>? amount,
    Expression<String>? amountUnit,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (utcOffsetMin != null) 'utc_offset_min': utcOffsetMin,
      if (timeZone != null) 'time_zone': timeZone,
      if (localDate != null) 'local_date': localDate,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (source != null) 'source': source,
      if (notes != null) 'notes': notes,
      if (name != null) 'name': name,
      if (amount != null) 'amount': amount,
      if (amountUnit != null) 'amount_unit': amountUnit,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SupplementIntakesCompanion copyWith({
    Value<String>? id,
    Value<int>? occurredAtUtc,
    Value<int>? utcOffsetMin,
    Value<String>? timeZone,
    Value<String>? localDate,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<String>? source,
    Value<String?>? notes,
    Value<String>? name,
    Value<double?>? amount,
    Value<String?>? amountUnit,
    Value<int>? rowid,
  }) {
    return SupplementIntakesCompanion(
      id: id ?? this.id,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
      timeZone: timeZone ?? this.timeZone,
      localDate: localDate ?? this.localDate,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      source: source ?? this.source,
      notes: notes ?? this.notes,
      name: name ?? this.name,
      amount: amount ?? this.amount,
      amountUnit: amountUnit ?? this.amountUnit,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (occurredAtUtc.present) {
      map['occurred_at_utc'] = Variable<int>(occurredAtUtc.value);
    }
    if (utcOffsetMin.present) {
      map['utc_offset_min'] = Variable<int>(utcOffsetMin.value);
    }
    if (timeZone.present) {
      map['time_zone'] = Variable<String>(timeZone.value);
    }
    if (localDate.present) {
      map['local_date'] = Variable<String>(localDate.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (amount.present) {
      map['amount'] = Variable<double>(amount.value);
    }
    if (amountUnit.present) {
      map['amount_unit'] = Variable<String>(amountUnit.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SupplementIntakesCompanion(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('name: $name, ')
          ..write('amount: $amount, ')
          ..write('amountUnit: $amountUnit, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WaterIntakesTable waterIntakes = $WaterIntakesTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final $InsulinEventsTable insulinEvents = $InsulinEventsTable(this);
  late final $ExerciseSessionsTable exerciseSessions = $ExerciseSessionsTable(
    this,
  );
  late final $SleepRecordsTable sleepRecords = $SleepRecordsTable(this);
  late final $WeightMeasurementsTable weightMeasurements =
      $WeightMeasurementsTable(this);
  late final $SupplementIntakesTable supplementIntakes =
      $SupplementIntakesTable(this);
  late final Index waterIntakesLocalDate = Index(
    'water_intakes_local_date',
    'CREATE INDEX water_intakes_local_date ON water_intakes (local_date)',
  );
  late final Index insulinEventsLocalDate = Index(
    'insulin_events_local_date',
    'CREATE INDEX insulin_events_local_date ON insulin_events (local_date)',
  );
  late final Index exerciseSessionsLocalDate = Index(
    'exercise_sessions_local_date',
    'CREATE INDEX exercise_sessions_local_date ON exercise_sessions (local_date)',
  );
  late final Index sleepRecordsLocalDate = Index(
    'sleep_records_local_date',
    'CREATE INDEX sleep_records_local_date ON sleep_records (local_date)',
  );
  late final Index weightMeasurementsLocalDate = Index(
    'weight_measurements_local_date',
    'CREATE INDEX weight_measurements_local_date ON weight_measurements (local_date)',
  );
  late final Index supplementIntakesLocalDate = Index(
    'supplement_intakes_local_date',
    'CREATE INDEX supplement_intakes_local_date ON supplement_intakes (local_date)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    waterIntakes,
    appSettings,
    insulinEvents,
    exerciseSessions,
    sleepRecords,
    weightMeasurements,
    supplementIntakes,
    waterIntakesLocalDate,
    insulinEventsLocalDate,
    exerciseSessionsLocalDate,
    sleepRecordsLocalDate,
    weightMeasurementsLocalDate,
    supplementIntakesLocalDate,
  ];
}

typedef $$WaterIntakesTableCreateCompanionBuilder =
    WaterIntakesCompanion Function({
      required String id,
      required int occurredAtUtc,
      required int utcOffsetMin,
      required String timeZone,
      required String localDate,
      required int createdAtUtc,
      required int updatedAtUtc,
      required String source,
      Value<String?> notes,
      required int amountMl,
      Value<int> rowid,
    });
typedef $$WaterIntakesTableUpdateCompanionBuilder =
    WaterIntakesCompanion Function({
      Value<String> id,
      Value<int> occurredAtUtc,
      Value<int> utcOffsetMin,
      Value<String> timeZone,
      Value<String> localDate,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<String> source,
      Value<String?> notes,
      Value<int> amountMl,
      Value<int> rowid,
    });

class $$WaterIntakesTableFilterComposer
    extends Composer<_$AppDatabase, $WaterIntakesTable> {
  $$WaterIntakesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get amountMl => $composableBuilder(
    column: $table.amountMl,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WaterIntakesTableOrderingComposer
    extends Composer<_$AppDatabase, $WaterIntakesTable> {
  $$WaterIntakesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get amountMl => $composableBuilder(
    column: $table.amountMl,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaterIntakesTableAnnotationComposer
    extends Composer<_$AppDatabase, $WaterIntakesTable> {
  $$WaterIntakesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get amountMl =>
      $composableBuilder(column: $table.amountMl, builder: (column) => column);
}

class $$WaterIntakesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WaterIntakesTable,
          WaterIntake,
          $$WaterIntakesTableFilterComposer,
          $$WaterIntakesTableOrderingComposer,
          $$WaterIntakesTableAnnotationComposer,
          $$WaterIntakesTableCreateCompanionBuilder,
          $$WaterIntakesTableUpdateCompanionBuilder,
          (
            WaterIntake,
            BaseReferences<_$AppDatabase, $WaterIntakesTable, WaterIntake>,
          ),
          WaterIntake,
          PrefetchHooks Function()
        > {
  $$WaterIntakesTableTableManager(_$AppDatabase db, $WaterIntakesTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaterIntakesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaterIntakesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaterIntakesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> occurredAtUtc = const Value.absent(),
                Value<int> utcOffsetMin = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> amountMl = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WaterIntakesCompanion(
                id: id,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                source: source,
                notes: notes,
                amountMl: amountMl,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int occurredAtUtc,
                required int utcOffsetMin,
                required String timeZone,
                required String localDate,
                required int createdAtUtc,
                required int updatedAtUtc,
                required String source,
                Value<String?> notes = const Value.absent(),
                required int amountMl,
                Value<int> rowid = const Value.absent(),
              }) => WaterIntakesCompanion.insert(
                id: id,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                source: source,
                notes: notes,
                amountMl: amountMl,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WaterIntakesTable, WaterIntake>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WaterIntakesTable,
                    WaterIntake
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WaterIntakesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WaterIntakesTable,
      WaterIntake,
      $$WaterIntakesTableFilterComposer,
      $$WaterIntakesTableOrderingComposer,
      $$WaterIntakesTableAnnotationComposer,
      $$WaterIntakesTableCreateCompanionBuilder,
      $$WaterIntakesTableUpdateCompanionBuilder,
      (
        WaterIntake,
        BaseReferences<_$AppDatabase, $WaterIntakesTable, WaterIntake>,
      ),
      WaterIntake,
      PrefetchHooks Function()
    >;
typedef $$AppSettingsTableCreateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String> glucoseUnit,
      Value<String> weightUnit,
      Value<String> waterUnit,
      Value<bool> disclaimerAccepted,
      Value<bool> healthConnectAttempted,
      Value<bool> notificationsRequested,
    });
typedef $$AppSettingsTableUpdateCompanionBuilder =
    AppSettingsCompanion Function({
      Value<int> id,
      Value<String> glucoseUnit,
      Value<String> weightUnit,
      Value<String> waterUnit,
      Value<bool> disclaimerAccepted,
      Value<bool> healthConnectAttempted,
      Value<bool> notificationsRequested,
    });

class $$AppSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get glucoseUnit => $composableBuilder(
    column: $table.glucoseUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get waterUnit => $composableBuilder(
    column: $table.waterUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get disclaimerAccepted => $composableBuilder(
    column: $table.disclaimerAccepted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get healthConnectAttempted => $composableBuilder(
    column: $table.healthConnectAttempted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get notificationsRequested => $composableBuilder(
    column: $table.notificationsRequested,
    builder: (column) => ColumnFilters(column),
  );
}

class $$AppSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<int> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get glucoseUnit => $composableBuilder(
    column: $table.glucoseUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get waterUnit => $composableBuilder(
    column: $table.waterUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get disclaimerAccepted => $composableBuilder(
    column: $table.disclaimerAccepted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get healthConnectAttempted => $composableBuilder(
    column: $table.healthConnectAttempted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get notificationsRequested => $composableBuilder(
    column: $table.notificationsRequested,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$AppSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $AppSettingsTable> {
  $$AppSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get glucoseUnit => $composableBuilder(
    column: $table.glucoseUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get weightUnit => $composableBuilder(
    column: $table.weightUnit,
    builder: (column) => column,
  );

  GeneratedColumn<String> get waterUnit =>
      $composableBuilder(column: $table.waterUnit, builder: (column) => column);

  GeneratedColumn<bool> get disclaimerAccepted => $composableBuilder(
    column: $table.disclaimerAccepted,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get healthConnectAttempted => $composableBuilder(
    column: $table.healthConnectAttempted,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get notificationsRequested => $composableBuilder(
    column: $table.notificationsRequested,
    builder: (column) => column,
  );
}

class $$AppSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $AppSettingsTable,
          AppSettingsRow,
          $$AppSettingsTableFilterComposer,
          $$AppSettingsTableOrderingComposer,
          $$AppSettingsTableAnnotationComposer,
          $$AppSettingsTableCreateCompanionBuilder,
          $$AppSettingsTableUpdateCompanionBuilder,
          (
            AppSettingsRow,
            BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingsRow>,
          ),
          AppSettingsRow,
          PrefetchHooks Function()
        > {
  $$AppSettingsTableTableManager(_$AppDatabase db, $AppSettingsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$AppSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$AppSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$AppSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> glucoseUnit = const Value.absent(),
                Value<String> weightUnit = const Value.absent(),
                Value<String> waterUnit = const Value.absent(),
                Value<bool> disclaimerAccepted = const Value.absent(),
                Value<bool> healthConnectAttempted = const Value.absent(),
                Value<bool> notificationsRequested = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                glucoseUnit: glucoseUnit,
                weightUnit: weightUnit,
                waterUnit: waterUnit,
                disclaimerAccepted: disclaimerAccepted,
                healthConnectAttempted: healthConnectAttempted,
                notificationsRequested: notificationsRequested,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<String> glucoseUnit = const Value.absent(),
                Value<String> weightUnit = const Value.absent(),
                Value<String> waterUnit = const Value.absent(),
                Value<bool> disclaimerAccepted = const Value.absent(),
                Value<bool> healthConnectAttempted = const Value.absent(),
                Value<bool> notificationsRequested = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                glucoseUnit: glucoseUnit,
                weightUnit: weightUnit,
                waterUnit: waterUnit,
                disclaimerAccepted: disclaimerAccepted,
                healthConnectAttempted: healthConnectAttempted,
                notificationsRequested: notificationsRequested,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$AppSettingsTable, AppSettingsRow>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $AppSettingsTable,
                    AppSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$AppSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $AppSettingsTable,
      AppSettingsRow,
      $$AppSettingsTableFilterComposer,
      $$AppSettingsTableOrderingComposer,
      $$AppSettingsTableAnnotationComposer,
      $$AppSettingsTableCreateCompanionBuilder,
      $$AppSettingsTableUpdateCompanionBuilder,
      (
        AppSettingsRow,
        BaseReferences<_$AppDatabase, $AppSettingsTable, AppSettingsRow>,
      ),
      AppSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$InsulinEventsTableCreateCompanionBuilder =
    InsulinEventsCompanion Function({
      required String id,
      required int occurredAtUtc,
      required int utcOffsetMin,
      required String timeZone,
      required String localDate,
      required int createdAtUtc,
      required int updatedAtUtc,
      required String source,
      Value<String?> notes,
      required double units,
      Value<String?> insulinType,
      Value<int> rowid,
    });
typedef $$InsulinEventsTableUpdateCompanionBuilder =
    InsulinEventsCompanion Function({
      Value<String> id,
      Value<int> occurredAtUtc,
      Value<int> utcOffsetMin,
      Value<String> timeZone,
      Value<String> localDate,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<String> source,
      Value<String?> notes,
      Value<double> units,
      Value<String?> insulinType,
      Value<int> rowid,
    });

class $$InsulinEventsTableFilterComposer
    extends Composer<_$AppDatabase, $InsulinEventsTable> {
  $$InsulinEventsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get insulinType => $composableBuilder(
    column: $table.insulinType,
    builder: (column) => ColumnFilters(column),
  );
}

class $$InsulinEventsTableOrderingComposer
    extends Composer<_$AppDatabase, $InsulinEventsTable> {
  $$InsulinEventsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get units => $composableBuilder(
    column: $table.units,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get insulinType => $composableBuilder(
    column: $table.insulinType,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$InsulinEventsTableAnnotationComposer
    extends Composer<_$AppDatabase, $InsulinEventsTable> {
  $$InsulinEventsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<double> get units =>
      $composableBuilder(column: $table.units, builder: (column) => column);

  GeneratedColumn<String> get insulinType => $composableBuilder(
    column: $table.insulinType,
    builder: (column) => column,
  );
}

class $$InsulinEventsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $InsulinEventsTable,
          InsulinEvent,
          $$InsulinEventsTableFilterComposer,
          $$InsulinEventsTableOrderingComposer,
          $$InsulinEventsTableAnnotationComposer,
          $$InsulinEventsTableCreateCompanionBuilder,
          $$InsulinEventsTableUpdateCompanionBuilder,
          (
            InsulinEvent,
            BaseReferences<_$AppDatabase, $InsulinEventsTable, InsulinEvent>,
          ),
          InsulinEvent,
          PrefetchHooks Function()
        > {
  $$InsulinEventsTableTableManager(_$AppDatabase db, $InsulinEventsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$InsulinEventsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$InsulinEventsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$InsulinEventsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> occurredAtUtc = const Value.absent(),
                Value<int> utcOffsetMin = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<double> units = const Value.absent(),
                Value<String?> insulinType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InsulinEventsCompanion(
                id: id,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                source: source,
                notes: notes,
                units: units,
                insulinType: insulinType,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int occurredAtUtc,
                required int utcOffsetMin,
                required String timeZone,
                required String localDate,
                required int createdAtUtc,
                required int updatedAtUtc,
                required String source,
                Value<String?> notes = const Value.absent(),
                required double units,
                Value<String?> insulinType = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => InsulinEventsCompanion.insert(
                id: id,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                source: source,
                notes: notes,
                units: units,
                insulinType: insulinType,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$InsulinEventsTable, InsulinEvent>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $InsulinEventsTable,
                    InsulinEvent
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$InsulinEventsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $InsulinEventsTable,
      InsulinEvent,
      $$InsulinEventsTableFilterComposer,
      $$InsulinEventsTableOrderingComposer,
      $$InsulinEventsTableAnnotationComposer,
      $$InsulinEventsTableCreateCompanionBuilder,
      $$InsulinEventsTableUpdateCompanionBuilder,
      (
        InsulinEvent,
        BaseReferences<_$AppDatabase, $InsulinEventsTable, InsulinEvent>,
      ),
      InsulinEvent,
      PrefetchHooks Function()
    >;
typedef $$ExerciseSessionsTableCreateCompanionBuilder =
    ExerciseSessionsCompanion Function({
      required String id,
      required int occurredAtUtc,
      required int utcOffsetMin,
      required String timeZone,
      required String localDate,
      required int createdAtUtc,
      required int updatedAtUtc,
      required String source,
      Value<String?> notes,
      required String activityType,
      Value<String?> customName,
      required int durationMin,
      Value<String?> intensity,
      Value<int> rowid,
    });
typedef $$ExerciseSessionsTableUpdateCompanionBuilder =
    ExerciseSessionsCompanion Function({
      Value<String> id,
      Value<int> occurredAtUtc,
      Value<int> utcOffsetMin,
      Value<String> timeZone,
      Value<String> localDate,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<String> source,
      Value<String?> notes,
      Value<String> activityType,
      Value<String?> customName,
      Value<int> durationMin,
      Value<String?> intensity,
      Value<int> rowid,
    });

class $$ExerciseSessionsTableFilterComposer
    extends Composer<_$AppDatabase, $ExerciseSessionsTable> {
  $$ExerciseSessionsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get intensity => $composableBuilder(
    column: $table.intensity,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ExerciseSessionsTableOrderingComposer
    extends Composer<_$AppDatabase, $ExerciseSessionsTable> {
  $$ExerciseSessionsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get intensity => $composableBuilder(
    column: $table.intensity,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ExerciseSessionsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ExerciseSessionsTable> {
  $$ExerciseSessionsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get activityType => $composableBuilder(
    column: $table.activityType,
    builder: (column) => column,
  );

  GeneratedColumn<String> get customName => $composableBuilder(
    column: $table.customName,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationMin => $composableBuilder(
    column: $table.durationMin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get intensity =>
      $composableBuilder(column: $table.intensity, builder: (column) => column);
}

class $$ExerciseSessionsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ExerciseSessionsTable,
          ExerciseSession,
          $$ExerciseSessionsTableFilterComposer,
          $$ExerciseSessionsTableOrderingComposer,
          $$ExerciseSessionsTableAnnotationComposer,
          $$ExerciseSessionsTableCreateCompanionBuilder,
          $$ExerciseSessionsTableUpdateCompanionBuilder,
          (
            ExerciseSession,
            BaseReferences<
              _$AppDatabase,
              $ExerciseSessionsTable,
              ExerciseSession
            >,
          ),
          ExerciseSession,
          PrefetchHooks Function()
        > {
  $$ExerciseSessionsTableTableManager(
    _$AppDatabase db,
    $ExerciseSessionsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ExerciseSessionsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ExerciseSessionsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ExerciseSessionsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> occurredAtUtc = const Value.absent(),
                Value<int> utcOffsetMin = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> activityType = const Value.absent(),
                Value<String?> customName = const Value.absent(),
                Value<int> durationMin = const Value.absent(),
                Value<String?> intensity = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseSessionsCompanion(
                id: id,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                source: source,
                notes: notes,
                activityType: activityType,
                customName: customName,
                durationMin: durationMin,
                intensity: intensity,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int occurredAtUtc,
                required int utcOffsetMin,
                required String timeZone,
                required String localDate,
                required int createdAtUtc,
                required int updatedAtUtc,
                required String source,
                Value<String?> notes = const Value.absent(),
                required String activityType,
                Value<String?> customName = const Value.absent(),
                required int durationMin,
                Value<String?> intensity = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ExerciseSessionsCompanion.insert(
                id: id,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                source: source,
                notes: notes,
                activityType: activityType,
                customName: customName,
                durationMin: durationMin,
                intensity: intensity,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ExerciseSessionsTable, ExerciseSession>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $ExerciseSessionsTable,
                    ExerciseSession
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ExerciseSessionsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ExerciseSessionsTable,
      ExerciseSession,
      $$ExerciseSessionsTableFilterComposer,
      $$ExerciseSessionsTableOrderingComposer,
      $$ExerciseSessionsTableAnnotationComposer,
      $$ExerciseSessionsTableCreateCompanionBuilder,
      $$ExerciseSessionsTableUpdateCompanionBuilder,
      (
        ExerciseSession,
        BaseReferences<_$AppDatabase, $ExerciseSessionsTable, ExerciseSession>,
      ),
      ExerciseSession,
      PrefetchHooks Function()
    >;
typedef $$SleepRecordsTableCreateCompanionBuilder =
    SleepRecordsCompanion Function({
      required String id,
      required int occurredAtUtc,
      required int utcOffsetMin,
      required String timeZone,
      required String localDate,
      required int createdAtUtc,
      required int updatedAtUtc,
      required String source,
      Value<String?> notes,
      required int endUtc,
      required int endUtcOffsetMin,
      Value<int> rowid,
    });
typedef $$SleepRecordsTableUpdateCompanionBuilder =
    SleepRecordsCompanion Function({
      Value<String> id,
      Value<int> occurredAtUtc,
      Value<int> utcOffsetMin,
      Value<String> timeZone,
      Value<String> localDate,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<String> source,
      Value<String?> notes,
      Value<int> endUtc,
      Value<int> endUtcOffsetMin,
      Value<int> rowid,
    });

class $$SleepRecordsTableFilterComposer
    extends Composer<_$AppDatabase, $SleepRecordsTable> {
  $$SleepRecordsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endUtc => $composableBuilder(
    column: $table.endUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get endUtcOffsetMin => $composableBuilder(
    column: $table.endUtcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SleepRecordsTableOrderingComposer
    extends Composer<_$AppDatabase, $SleepRecordsTable> {
  $$SleepRecordsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endUtc => $composableBuilder(
    column: $table.endUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get endUtcOffsetMin => $composableBuilder(
    column: $table.endUtcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SleepRecordsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SleepRecordsTable> {
  $$SleepRecordsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<int> get endUtc =>
      $composableBuilder(column: $table.endUtc, builder: (column) => column);

  GeneratedColumn<int> get endUtcOffsetMin => $composableBuilder(
    column: $table.endUtcOffsetMin,
    builder: (column) => column,
  );
}

class $$SleepRecordsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SleepRecordsTable,
          SleepRecord,
          $$SleepRecordsTableFilterComposer,
          $$SleepRecordsTableOrderingComposer,
          $$SleepRecordsTableAnnotationComposer,
          $$SleepRecordsTableCreateCompanionBuilder,
          $$SleepRecordsTableUpdateCompanionBuilder,
          (
            SleepRecord,
            BaseReferences<_$AppDatabase, $SleepRecordsTable, SleepRecord>,
          ),
          SleepRecord,
          PrefetchHooks Function()
        > {
  $$SleepRecordsTableTableManager(_$AppDatabase db, $SleepRecordsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SleepRecordsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SleepRecordsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SleepRecordsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> occurredAtUtc = const Value.absent(),
                Value<int> utcOffsetMin = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<int> endUtc = const Value.absent(),
                Value<int> endUtcOffsetMin = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SleepRecordsCompanion(
                id: id,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                source: source,
                notes: notes,
                endUtc: endUtc,
                endUtcOffsetMin: endUtcOffsetMin,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int occurredAtUtc,
                required int utcOffsetMin,
                required String timeZone,
                required String localDate,
                required int createdAtUtc,
                required int updatedAtUtc,
                required String source,
                Value<String?> notes = const Value.absent(),
                required int endUtc,
                required int endUtcOffsetMin,
                Value<int> rowid = const Value.absent(),
              }) => SleepRecordsCompanion.insert(
                id: id,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                source: source,
                notes: notes,
                endUtc: endUtc,
                endUtcOffsetMin: endUtcOffsetMin,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SleepRecordsTable, SleepRecord>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SleepRecordsTable,
                    SleepRecord
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SleepRecordsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SleepRecordsTable,
      SleepRecord,
      $$SleepRecordsTableFilterComposer,
      $$SleepRecordsTableOrderingComposer,
      $$SleepRecordsTableAnnotationComposer,
      $$SleepRecordsTableCreateCompanionBuilder,
      $$SleepRecordsTableUpdateCompanionBuilder,
      (
        SleepRecord,
        BaseReferences<_$AppDatabase, $SleepRecordsTable, SleepRecord>,
      ),
      SleepRecord,
      PrefetchHooks Function()
    >;
typedef $$WeightMeasurementsTableCreateCompanionBuilder =
    WeightMeasurementsCompanion Function({
      required String id,
      required int occurredAtUtc,
      required int utcOffsetMin,
      required String timeZone,
      required String localDate,
      required int createdAtUtc,
      required int updatedAtUtc,
      required String source,
      Value<String?> notes,
      required double weightKg,
      Value<int> rowid,
    });
typedef $$WeightMeasurementsTableUpdateCompanionBuilder =
    WeightMeasurementsCompanion Function({
      Value<String> id,
      Value<int> occurredAtUtc,
      Value<int> utcOffsetMin,
      Value<String> timeZone,
      Value<String> localDate,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<String> source,
      Value<String?> notes,
      Value<double> weightKg,
      Value<int> rowid,
    });

class $$WeightMeasurementsTableFilterComposer
    extends Composer<_$AppDatabase, $WeightMeasurementsTable> {
  $$WeightMeasurementsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WeightMeasurementsTableOrderingComposer
    extends Composer<_$AppDatabase, $WeightMeasurementsTable> {
  $$WeightMeasurementsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WeightMeasurementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WeightMeasurementsTable> {
  $$WeightMeasurementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);
}

class $$WeightMeasurementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WeightMeasurementsTable,
          WeightMeasurement,
          $$WeightMeasurementsTableFilterComposer,
          $$WeightMeasurementsTableOrderingComposer,
          $$WeightMeasurementsTableAnnotationComposer,
          $$WeightMeasurementsTableCreateCompanionBuilder,
          $$WeightMeasurementsTableUpdateCompanionBuilder,
          (
            WeightMeasurement,
            BaseReferences<
              _$AppDatabase,
              $WeightMeasurementsTable,
              WeightMeasurement
            >,
          ),
          WeightMeasurement,
          PrefetchHooks Function()
        > {
  $$WeightMeasurementsTableTableManager(
    _$AppDatabase db,
    $WeightMeasurementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WeightMeasurementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WeightMeasurementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WeightMeasurementsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> occurredAtUtc = const Value.absent(),
                Value<int> utcOffsetMin = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WeightMeasurementsCompanion(
                id: id,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                source: source,
                notes: notes,
                weightKg: weightKg,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int occurredAtUtc,
                required int utcOffsetMin,
                required String timeZone,
                required String localDate,
                required int createdAtUtc,
                required int updatedAtUtc,
                required String source,
                Value<String?> notes = const Value.absent(),
                required double weightKg,
                Value<int> rowid = const Value.absent(),
              }) => WeightMeasurementsCompanion.insert(
                id: id,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                source: source,
                notes: notes,
                weightKg: weightKg,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WeightMeasurementsTable, WeightMeasurement>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $WeightMeasurementsTable,
                    WeightMeasurement
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WeightMeasurementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WeightMeasurementsTable,
      WeightMeasurement,
      $$WeightMeasurementsTableFilterComposer,
      $$WeightMeasurementsTableOrderingComposer,
      $$WeightMeasurementsTableAnnotationComposer,
      $$WeightMeasurementsTableCreateCompanionBuilder,
      $$WeightMeasurementsTableUpdateCompanionBuilder,
      (
        WeightMeasurement,
        BaseReferences<
          _$AppDatabase,
          $WeightMeasurementsTable,
          WeightMeasurement
        >,
      ),
      WeightMeasurement,
      PrefetchHooks Function()
    >;
typedef $$SupplementIntakesTableCreateCompanionBuilder =
    SupplementIntakesCompanion Function({
      required String id,
      required int occurredAtUtc,
      required int utcOffsetMin,
      required String timeZone,
      required String localDate,
      required int createdAtUtc,
      required int updatedAtUtc,
      required String source,
      Value<String?> notes,
      required String name,
      Value<double?> amount,
      Value<String?> amountUnit,
      Value<int> rowid,
    });
typedef $$SupplementIntakesTableUpdateCompanionBuilder =
    SupplementIntakesCompanion Function({
      Value<String> id,
      Value<int> occurredAtUtc,
      Value<int> utcOffsetMin,
      Value<String> timeZone,
      Value<String> localDate,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<String> source,
      Value<String?> notes,
      Value<String> name,
      Value<double?> amount,
      Value<String?> amountUnit,
      Value<int> rowid,
    });

class $$SupplementIntakesTableFilterComposer
    extends Composer<_$AppDatabase, $SupplementIntakesTable> {
  $$SupplementIntakesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get amountUnit => $composableBuilder(
    column: $table.amountUnit,
    builder: (column) => ColumnFilters(column),
  );
}

class $$SupplementIntakesTableOrderingComposer
    extends Composer<_$AppDatabase, $SupplementIntakesTable> {
  $$SupplementIntakesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get timeZone => $composableBuilder(
    column: $table.timeZone,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get localDate => $composableBuilder(
    column: $table.localDate,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get amount => $composableBuilder(
    column: $table.amount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get amountUnit => $composableBuilder(
    column: $table.amountUnit,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$SupplementIntakesTableAnnotationComposer
    extends Composer<_$AppDatabase, $SupplementIntakesTable> {
  $$SupplementIntakesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get occurredAtUtc => $composableBuilder(
    column: $table.occurredAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get utcOffsetMin => $composableBuilder(
    column: $table.utcOffsetMin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get timeZone =>
      $composableBuilder(column: $table.timeZone, builder: (column) => column);

  GeneratedColumn<String> get localDate =>
      $composableBuilder(column: $table.localDate, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get amount =>
      $composableBuilder(column: $table.amount, builder: (column) => column);

  GeneratedColumn<String> get amountUnit => $composableBuilder(
    column: $table.amountUnit,
    builder: (column) => column,
  );
}

class $$SupplementIntakesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SupplementIntakesTable,
          SupplementIntake,
          $$SupplementIntakesTableFilterComposer,
          $$SupplementIntakesTableOrderingComposer,
          $$SupplementIntakesTableAnnotationComposer,
          $$SupplementIntakesTableCreateCompanionBuilder,
          $$SupplementIntakesTableUpdateCompanionBuilder,
          (
            SupplementIntake,
            BaseReferences<
              _$AppDatabase,
              $SupplementIntakesTable,
              SupplementIntake
            >,
          ),
          SupplementIntake,
          PrefetchHooks Function()
        > {
  $$SupplementIntakesTableTableManager(
    _$AppDatabase db,
    $SupplementIntakesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SupplementIntakesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SupplementIntakesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SupplementIntakesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int> occurredAtUtc = const Value.absent(),
                Value<int> utcOffsetMin = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> amount = const Value.absent(),
                Value<String?> amountUnit = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SupplementIntakesCompanion(
                id: id,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                source: source,
                notes: notes,
                name: name,
                amount: amount,
                amountUnit: amountUnit,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required int occurredAtUtc,
                required int utcOffsetMin,
                required String timeZone,
                required String localDate,
                required int createdAtUtc,
                required int updatedAtUtc,
                required String source,
                Value<String?> notes = const Value.absent(),
                required String name,
                Value<double?> amount = const Value.absent(),
                Value<String?> amountUnit = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SupplementIntakesCompanion.insert(
                id: id,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                source: source,
                notes: notes,
                name: name,
                amount: amount,
                amountUnit: amountUnit,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SupplementIntakesTable, SupplementIntake>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SupplementIntakesTable,
                    SupplementIntake
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SupplementIntakesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SupplementIntakesTable,
      SupplementIntake,
      $$SupplementIntakesTableFilterComposer,
      $$SupplementIntakesTableOrderingComposer,
      $$SupplementIntakesTableAnnotationComposer,
      $$SupplementIntakesTableCreateCompanionBuilder,
      $$SupplementIntakesTableUpdateCompanionBuilder,
      (
        SupplementIntake,
        BaseReferences<
          _$AppDatabase,
          $SupplementIntakesTable,
          SupplementIntake
        >,
      ),
      SupplementIntake,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WaterIntakesTableTableManager get waterIntakes =>
      $$WaterIntakesTableTableManager(_db, _db.waterIntakes);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
  $$InsulinEventsTableTableManager get insulinEvents =>
      $$InsulinEventsTableTableManager(_db, _db.insulinEvents);
  $$ExerciseSessionsTableTableManager get exerciseSessions =>
      $$ExerciseSessionsTableTableManager(_db, _db.exerciseSessions);
  $$SleepRecordsTableTableManager get sleepRecords =>
      $$SleepRecordsTableTableManager(_db, _db.sleepRecords);
  $$WeightMeasurementsTableTableManager get weightMeasurements =>
      $$WeightMeasurementsTableTableManager(_db, _db.weightMeasurements);
  $$SupplementIntakesTableTableManager get supplementIntakes =>
      $$SupplementIntakesTableTableManager(_db, _db.supplementIntakes);
}
