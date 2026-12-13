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

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $WaterIntakesTable waterIntakes = $WaterIntakesTable(this);
  late final $AppSettingsTable appSettings = $AppSettingsTable(this);
  late final Index waterIntakesLocalDate = Index(
    'water_intakes_local_date',
    'CREATE INDEX water_intakes_local_date ON water_intakes (local_date)',
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    waterIntakes,
    appSettings,
    waterIntakesLocalDate,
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

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$WaterIntakesTableTableManager get waterIntakes =>
      $$WaterIntakesTableTableManager(_db, _db.waterIntakes);
  $$AppSettingsTableTableManager get appSettings =>
      $$AppSettingsTableTableManager(_db, _db.appSettings);
}
