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
  static const VerificationMeta _dailyCheckTimeMeta = const VerificationMeta(
    'dailyCheckTime',
  );
  @override
  late final GeneratedColumn<String> dailyCheckTime = GeneratedColumn<String>(
    'daily_check_time',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
    dailyCheckTime,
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
    if (data.containsKey('daily_check_time')) {
      context.handle(
        _dailyCheckTimeMeta,
        dailyCheckTime.isAcceptableOrUnknown(
          data['daily_check_time']!,
          _dailyCheckTimeMeta,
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
      dailyCheckTime: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}daily_check_time'],
      ),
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

  /// The time of the daily-check reminder as `HH:MM`. Null means that the
  /// reminder is off (DESIGN §8.5). Added in version 12.
  final String? dailyCheckTime;
  const AppSettingsRow({
    required this.id,
    required this.glucoseUnit,
    required this.weightUnit,
    required this.waterUnit,
    required this.disclaimerAccepted,
    required this.healthConnectAttempted,
    required this.notificationsRequested,
    this.dailyCheckTime,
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
    if (!nullToAbsent || dailyCheckTime != null) {
      map['daily_check_time'] = Variable<String>(dailyCheckTime);
    }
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
      dailyCheckTime: dailyCheckTime == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyCheckTime),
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
      dailyCheckTime: serializer.fromJson<String?>(json['dailyCheckTime']),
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
      'dailyCheckTime': serializer.toJson<String?>(dailyCheckTime),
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
    Value<String?> dailyCheckTime = const Value.absent(),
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
    dailyCheckTime: dailyCheckTime.present
        ? dailyCheckTime.value
        : this.dailyCheckTime,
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
      dailyCheckTime: data.dailyCheckTime.present
          ? data.dailyCheckTime.value
          : this.dailyCheckTime,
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
          ..write('notificationsRequested: $notificationsRequested, ')
          ..write('dailyCheckTime: $dailyCheckTime')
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
    dailyCheckTime,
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
          other.notificationsRequested == this.notificationsRequested &&
          other.dailyCheckTime == this.dailyCheckTime);
}

class AppSettingsCompanion extends UpdateCompanion<AppSettingsRow> {
  final Value<int> id;
  final Value<String> glucoseUnit;
  final Value<String> weightUnit;
  final Value<String> waterUnit;
  final Value<bool> disclaimerAccepted;
  final Value<bool> healthConnectAttempted;
  final Value<bool> notificationsRequested;
  final Value<String?> dailyCheckTime;
  const AppSettingsCompanion({
    this.id = const Value.absent(),
    this.glucoseUnit = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.waterUnit = const Value.absent(),
    this.disclaimerAccepted = const Value.absent(),
    this.healthConnectAttempted = const Value.absent(),
    this.notificationsRequested = const Value.absent(),
    this.dailyCheckTime = const Value.absent(),
  });
  AppSettingsCompanion.insert({
    this.id = const Value.absent(),
    this.glucoseUnit = const Value.absent(),
    this.weightUnit = const Value.absent(),
    this.waterUnit = const Value.absent(),
    this.disclaimerAccepted = const Value.absent(),
    this.healthConnectAttempted = const Value.absent(),
    this.notificationsRequested = const Value.absent(),
    this.dailyCheckTime = const Value.absent(),
  });
  static Insertable<AppSettingsRow> custom({
    Expression<int>? id,
    Expression<String>? glucoseUnit,
    Expression<String>? weightUnit,
    Expression<String>? waterUnit,
    Expression<bool>? disclaimerAccepted,
    Expression<bool>? healthConnectAttempted,
    Expression<bool>? notificationsRequested,
    Expression<String>? dailyCheckTime,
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
      if (dailyCheckTime != null) 'daily_check_time': dailyCheckTime,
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
    Value<String?>? dailyCheckTime,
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
      dailyCheckTime: dailyCheckTime ?? this.dailyCheckTime,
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
    if (dailyCheckTime.present) {
      map['daily_check_time'] = Variable<String>(dailyCheckTime.value);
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
          ..write('notificationsRequested: $notificationsRequested, ')
          ..write('dailyCheckTime: $dailyCheckTime')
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
  static const VerificationMeta _fibreGMeta = const VerificationMeta('fibreG');
  @override
  late final GeneratedColumn<double> fibreG = GeneratedColumn<double>(
    'fibre_g',
    aliasedName,
    true,
    check: () => ComparableExpr(fibreG).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sodiumMgMeta = const VerificationMeta(
    'sodiumMg',
  );
  @override
  late final GeneratedColumn<double> sodiumMg = GeneratedColumn<double>(
    'sodium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(sodiumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _potassiumMgMeta = const VerificationMeta(
    'potassiumMg',
  );
  @override
  late final GeneratedColumn<double> potassiumMg = GeneratedColumn<double>(
    'potassium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(potassiumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calciumMgMeta = const VerificationMeta(
    'calciumMg',
  );
  @override
  late final GeneratedColumn<double> calciumMg = GeneratedColumn<double>(
    'calcium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(calciumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _magnesiumMgMeta = const VerificationMeta(
    'magnesiumMg',
  );
  @override
  late final GeneratedColumn<double> magnesiumMg = GeneratedColumn<double>(
    'magnesium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(magnesiumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ironMgMeta = const VerificationMeta('ironMg');
  @override
  late final GeneratedColumn<double> ironMg = GeneratedColumn<double>(
    'iron_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(ironMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminAUgMeta = const VerificationMeta(
    'vitaminAUg',
  );
  @override
  late final GeneratedColumn<double> vitaminAUg = GeneratedColumn<double>(
    'vitamin_a_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminAUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminCMgMeta = const VerificationMeta(
    'vitaminCMg',
  );
  @override
  late final GeneratedColumn<double> vitaminCMg = GeneratedColumn<double>(
    'vitamin_c_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminCMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminDUgMeta = const VerificationMeta(
    'vitaminDUg',
  );
  @override
  late final GeneratedColumn<double> vitaminDUg = GeneratedColumn<double>(
    'vitamin_d_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminDUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminEMgMeta = const VerificationMeta(
    'vitaminEMg',
  );
  @override
  late final GeneratedColumn<double> vitaminEMg = GeneratedColumn<double>(
    'vitamin_e_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminEMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminKUgMeta = const VerificationMeta(
    'vitaminKUg',
  );
  @override
  late final GeneratedColumn<double> vitaminKUg = GeneratedColumn<double>(
    'vitamin_k_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminKUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminB6MgMeta = const VerificationMeta(
    'vitaminB6Mg',
  );
  @override
  late final GeneratedColumn<double> vitaminB6Mg = GeneratedColumn<double>(
    'vitamin_b6_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminB6Mg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminB12UgMeta = const VerificationMeta(
    'vitaminB12Ug',
  );
  @override
  late final GeneratedColumn<double> vitaminB12Ug = GeneratedColumn<double>(
    'vitamin_b12_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminB12Ug).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _folateUgMeta = const VerificationMeta(
    'folateUg',
  );
  @override
  late final GeneratedColumn<double> folateUg = GeneratedColumn<double>(
    'folate_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(folateUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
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
    fibreG,
    sodiumMg,
    potassiumMg,
    calciumMg,
    magnesiumMg,
    ironMg,
    vitaminAUg,
    vitaminCMg,
    vitaminDUg,
    vitaminEMg,
    vitaminKUg,
    vitaminB6Mg,
    vitaminB12Ug,
    folateUg,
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
    if (data.containsKey('fibre_g')) {
      context.handle(
        _fibreGMeta,
        fibreG.isAcceptableOrUnknown(data['fibre_g']!, _fibreGMeta),
      );
    }
    if (data.containsKey('sodium_mg')) {
      context.handle(
        _sodiumMgMeta,
        sodiumMg.isAcceptableOrUnknown(data['sodium_mg']!, _sodiumMgMeta),
      );
    }
    if (data.containsKey('potassium_mg')) {
      context.handle(
        _potassiumMgMeta,
        potassiumMg.isAcceptableOrUnknown(
          data['potassium_mg']!,
          _potassiumMgMeta,
        ),
      );
    }
    if (data.containsKey('calcium_mg')) {
      context.handle(
        _calciumMgMeta,
        calciumMg.isAcceptableOrUnknown(data['calcium_mg']!, _calciumMgMeta),
      );
    }
    if (data.containsKey('magnesium_mg')) {
      context.handle(
        _magnesiumMgMeta,
        magnesiumMg.isAcceptableOrUnknown(
          data['magnesium_mg']!,
          _magnesiumMgMeta,
        ),
      );
    }
    if (data.containsKey('iron_mg')) {
      context.handle(
        _ironMgMeta,
        ironMg.isAcceptableOrUnknown(data['iron_mg']!, _ironMgMeta),
      );
    }
    if (data.containsKey('vitamin_a_ug')) {
      context.handle(
        _vitaminAUgMeta,
        vitaminAUg.isAcceptableOrUnknown(
          data['vitamin_a_ug']!,
          _vitaminAUgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_c_mg')) {
      context.handle(
        _vitaminCMgMeta,
        vitaminCMg.isAcceptableOrUnknown(
          data['vitamin_c_mg']!,
          _vitaminCMgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_d_ug')) {
      context.handle(
        _vitaminDUgMeta,
        vitaminDUg.isAcceptableOrUnknown(
          data['vitamin_d_ug']!,
          _vitaminDUgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_e_mg')) {
      context.handle(
        _vitaminEMgMeta,
        vitaminEMg.isAcceptableOrUnknown(
          data['vitamin_e_mg']!,
          _vitaminEMgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_k_ug')) {
      context.handle(
        _vitaminKUgMeta,
        vitaminKUg.isAcceptableOrUnknown(
          data['vitamin_k_ug']!,
          _vitaminKUgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_b6_mg')) {
      context.handle(
        _vitaminB6MgMeta,
        vitaminB6Mg.isAcceptableOrUnknown(
          data['vitamin_b6_mg']!,
          _vitaminB6MgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_b12_ug')) {
      context.handle(
        _vitaminB12UgMeta,
        vitaminB12Ug.isAcceptableOrUnknown(
          data['vitamin_b12_ug']!,
          _vitaminB12UgMeta,
        ),
      );
    }
    if (data.containsKey('folate_ug')) {
      context.handle(
        _folateUgMeta,
        folateUg.isAcceptableOrUnknown(data['folate_ug']!, _folateUgMeta),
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
      fibreG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fibre_g'],
      ),
      sodiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sodium_mg'],
      ),
      potassiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}potassium_mg'],
      ),
      calciumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calcium_mg'],
      ),
      magnesiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}magnesium_mg'],
      ),
      ironMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}iron_mg'],
      ),
      vitaminAUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_a_ug'],
      ),
      vitaminCMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_c_mg'],
      ),
      vitaminDUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_d_ug'],
      ),
      vitaminEMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_e_mg'],
      ),
      vitaminKUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_k_ug'],
      ),
      vitaminB6Mg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_b6_mg'],
      ),
      vitaminB12Ug: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_b12_ug'],
      ),
      folateUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}folate_ug'],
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
  final double? fibreG;
  final double? sodiumMg;
  final double? potassiumMg;
  final double? calciumMg;
  final double? magnesiumMg;
  final double? ironMg;
  final double? vitaminAUg;
  final double? vitaminCMg;
  final double? vitaminDUg;
  final double? vitaminEMg;
  final double? vitaminKUg;
  final double? vitaminB6Mg;
  final double? vitaminB12Ug;
  final double? folateUg;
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
    this.fibreG,
    this.sodiumMg,
    this.potassiumMg,
    this.calciumMg,
    this.magnesiumMg,
    this.ironMg,
    this.vitaminAUg,
    this.vitaminCMg,
    this.vitaminDUg,
    this.vitaminEMg,
    this.vitaminKUg,
    this.vitaminB6Mg,
    this.vitaminB12Ug,
    this.folateUg,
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
    if (!nullToAbsent || fibreG != null) {
      map['fibre_g'] = Variable<double>(fibreG);
    }
    if (!nullToAbsent || sodiumMg != null) {
      map['sodium_mg'] = Variable<double>(sodiumMg);
    }
    if (!nullToAbsent || potassiumMg != null) {
      map['potassium_mg'] = Variable<double>(potassiumMg);
    }
    if (!nullToAbsent || calciumMg != null) {
      map['calcium_mg'] = Variable<double>(calciumMg);
    }
    if (!nullToAbsent || magnesiumMg != null) {
      map['magnesium_mg'] = Variable<double>(magnesiumMg);
    }
    if (!nullToAbsent || ironMg != null) {
      map['iron_mg'] = Variable<double>(ironMg);
    }
    if (!nullToAbsent || vitaminAUg != null) {
      map['vitamin_a_ug'] = Variable<double>(vitaminAUg);
    }
    if (!nullToAbsent || vitaminCMg != null) {
      map['vitamin_c_mg'] = Variable<double>(vitaminCMg);
    }
    if (!nullToAbsent || vitaminDUg != null) {
      map['vitamin_d_ug'] = Variable<double>(vitaminDUg);
    }
    if (!nullToAbsent || vitaminEMg != null) {
      map['vitamin_e_mg'] = Variable<double>(vitaminEMg);
    }
    if (!nullToAbsent || vitaminKUg != null) {
      map['vitamin_k_ug'] = Variable<double>(vitaminKUg);
    }
    if (!nullToAbsent || vitaminB6Mg != null) {
      map['vitamin_b6_mg'] = Variable<double>(vitaminB6Mg);
    }
    if (!nullToAbsent || vitaminB12Ug != null) {
      map['vitamin_b12_ug'] = Variable<double>(vitaminB12Ug);
    }
    if (!nullToAbsent || folateUg != null) {
      map['folate_ug'] = Variable<double>(folateUg);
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
      fibreG: fibreG == null && nullToAbsent
          ? const Value.absent()
          : Value(fibreG),
      sodiumMg: sodiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(sodiumMg),
      potassiumMg: potassiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(potassiumMg),
      calciumMg: calciumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(calciumMg),
      magnesiumMg: magnesiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(magnesiumMg),
      ironMg: ironMg == null && nullToAbsent
          ? const Value.absent()
          : Value(ironMg),
      vitaminAUg: vitaminAUg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminAUg),
      vitaminCMg: vitaminCMg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminCMg),
      vitaminDUg: vitaminDUg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminDUg),
      vitaminEMg: vitaminEMg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminEMg),
      vitaminKUg: vitaminKUg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminKUg),
      vitaminB6Mg: vitaminB6Mg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminB6Mg),
      vitaminB12Ug: vitaminB12Ug == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminB12Ug),
      folateUg: folateUg == null && nullToAbsent
          ? const Value.absent()
          : Value(folateUg),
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
      fibreG: serializer.fromJson<double?>(json['fibreG']),
      sodiumMg: serializer.fromJson<double?>(json['sodiumMg']),
      potassiumMg: serializer.fromJson<double?>(json['potassiumMg']),
      calciumMg: serializer.fromJson<double?>(json['calciumMg']),
      magnesiumMg: serializer.fromJson<double?>(json['magnesiumMg']),
      ironMg: serializer.fromJson<double?>(json['ironMg']),
      vitaminAUg: serializer.fromJson<double?>(json['vitaminAUg']),
      vitaminCMg: serializer.fromJson<double?>(json['vitaminCMg']),
      vitaminDUg: serializer.fromJson<double?>(json['vitaminDUg']),
      vitaminEMg: serializer.fromJson<double?>(json['vitaminEMg']),
      vitaminKUg: serializer.fromJson<double?>(json['vitaminKUg']),
      vitaminB6Mg: serializer.fromJson<double?>(json['vitaminB6Mg']),
      vitaminB12Ug: serializer.fromJson<double?>(json['vitaminB12Ug']),
      folateUg: serializer.fromJson<double?>(json['folateUg']),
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
      'fibreG': serializer.toJson<double?>(fibreG),
      'sodiumMg': serializer.toJson<double?>(sodiumMg),
      'potassiumMg': serializer.toJson<double?>(potassiumMg),
      'calciumMg': serializer.toJson<double?>(calciumMg),
      'magnesiumMg': serializer.toJson<double?>(magnesiumMg),
      'ironMg': serializer.toJson<double?>(ironMg),
      'vitaminAUg': serializer.toJson<double?>(vitaminAUg),
      'vitaminCMg': serializer.toJson<double?>(vitaminCMg),
      'vitaminDUg': serializer.toJson<double?>(vitaminDUg),
      'vitaminEMg': serializer.toJson<double?>(vitaminEMg),
      'vitaminKUg': serializer.toJson<double?>(vitaminKUg),
      'vitaminB6Mg': serializer.toJson<double?>(vitaminB6Mg),
      'vitaminB12Ug': serializer.toJson<double?>(vitaminB12Ug),
      'folateUg': serializer.toJson<double?>(folateUg),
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
    Value<double?> fibreG = const Value.absent(),
    Value<double?> sodiumMg = const Value.absent(),
    Value<double?> potassiumMg = const Value.absent(),
    Value<double?> calciumMg = const Value.absent(),
    Value<double?> magnesiumMg = const Value.absent(),
    Value<double?> ironMg = const Value.absent(),
    Value<double?> vitaminAUg = const Value.absent(),
    Value<double?> vitaminCMg = const Value.absent(),
    Value<double?> vitaminDUg = const Value.absent(),
    Value<double?> vitaminEMg = const Value.absent(),
    Value<double?> vitaminKUg = const Value.absent(),
    Value<double?> vitaminB6Mg = const Value.absent(),
    Value<double?> vitaminB12Ug = const Value.absent(),
    Value<double?> folateUg = const Value.absent(),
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
    fibreG: fibreG.present ? fibreG.value : this.fibreG,
    sodiumMg: sodiumMg.present ? sodiumMg.value : this.sodiumMg,
    potassiumMg: potassiumMg.present ? potassiumMg.value : this.potassiumMg,
    calciumMg: calciumMg.present ? calciumMg.value : this.calciumMg,
    magnesiumMg: magnesiumMg.present ? magnesiumMg.value : this.magnesiumMg,
    ironMg: ironMg.present ? ironMg.value : this.ironMg,
    vitaminAUg: vitaminAUg.present ? vitaminAUg.value : this.vitaminAUg,
    vitaminCMg: vitaminCMg.present ? vitaminCMg.value : this.vitaminCMg,
    vitaminDUg: vitaminDUg.present ? vitaminDUg.value : this.vitaminDUg,
    vitaminEMg: vitaminEMg.present ? vitaminEMg.value : this.vitaminEMg,
    vitaminKUg: vitaminKUg.present ? vitaminKUg.value : this.vitaminKUg,
    vitaminB6Mg: vitaminB6Mg.present ? vitaminB6Mg.value : this.vitaminB6Mg,
    vitaminB12Ug: vitaminB12Ug.present ? vitaminB12Ug.value : this.vitaminB12Ug,
    folateUg: folateUg.present ? folateUg.value : this.folateUg,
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
      fibreG: data.fibreG.present ? data.fibreG.value : this.fibreG,
      sodiumMg: data.sodiumMg.present ? data.sodiumMg.value : this.sodiumMg,
      potassiumMg: data.potassiumMg.present
          ? data.potassiumMg.value
          : this.potassiumMg,
      calciumMg: data.calciumMg.present ? data.calciumMg.value : this.calciumMg,
      magnesiumMg: data.magnesiumMg.present
          ? data.magnesiumMg.value
          : this.magnesiumMg,
      ironMg: data.ironMg.present ? data.ironMg.value : this.ironMg,
      vitaminAUg: data.vitaminAUg.present
          ? data.vitaminAUg.value
          : this.vitaminAUg,
      vitaminCMg: data.vitaminCMg.present
          ? data.vitaminCMg.value
          : this.vitaminCMg,
      vitaminDUg: data.vitaminDUg.present
          ? data.vitaminDUg.value
          : this.vitaminDUg,
      vitaminEMg: data.vitaminEMg.present
          ? data.vitaminEMg.value
          : this.vitaminEMg,
      vitaminKUg: data.vitaminKUg.present
          ? data.vitaminKUg.value
          : this.vitaminKUg,
      vitaminB6Mg: data.vitaminB6Mg.present
          ? data.vitaminB6Mg.value
          : this.vitaminB6Mg,
      vitaminB12Ug: data.vitaminB12Ug.present
          ? data.vitaminB12Ug.value
          : this.vitaminB12Ug,
      folateUg: data.folateUg.present ? data.folateUg.value : this.folateUg,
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
          ..write('amountUnit: $amountUnit, ')
          ..write('fibreG: $fibreG, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('calciumMg: $calciumMg, ')
          ..write('magnesiumMg: $magnesiumMg, ')
          ..write('ironMg: $ironMg, ')
          ..write('vitaminAUg: $vitaminAUg, ')
          ..write('vitaminCMg: $vitaminCMg, ')
          ..write('vitaminDUg: $vitaminDUg, ')
          ..write('vitaminEMg: $vitaminEMg, ')
          ..write('vitaminKUg: $vitaminKUg, ')
          ..write('vitaminB6Mg: $vitaminB6Mg, ')
          ..write('vitaminB12Ug: $vitaminB12Ug, ')
          ..write('folateUg: $folateUg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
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
    fibreG,
    sodiumMg,
    potassiumMg,
    calciumMg,
    magnesiumMg,
    ironMg,
    vitaminAUg,
    vitaminCMg,
    vitaminDUg,
    vitaminEMg,
    vitaminKUg,
    vitaminB6Mg,
    vitaminB12Ug,
    folateUg,
  ]);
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
          other.amountUnit == this.amountUnit &&
          other.fibreG == this.fibreG &&
          other.sodiumMg == this.sodiumMg &&
          other.potassiumMg == this.potassiumMg &&
          other.calciumMg == this.calciumMg &&
          other.magnesiumMg == this.magnesiumMg &&
          other.ironMg == this.ironMg &&
          other.vitaminAUg == this.vitaminAUg &&
          other.vitaminCMg == this.vitaminCMg &&
          other.vitaminDUg == this.vitaminDUg &&
          other.vitaminEMg == this.vitaminEMg &&
          other.vitaminKUg == this.vitaminKUg &&
          other.vitaminB6Mg == this.vitaminB6Mg &&
          other.vitaminB12Ug == this.vitaminB12Ug &&
          other.folateUg == this.folateUg);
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
  final Value<double?> fibreG;
  final Value<double?> sodiumMg;
  final Value<double?> potassiumMg;
  final Value<double?> calciumMg;
  final Value<double?> magnesiumMg;
  final Value<double?> ironMg;
  final Value<double?> vitaminAUg;
  final Value<double?> vitaminCMg;
  final Value<double?> vitaminDUg;
  final Value<double?> vitaminEMg;
  final Value<double?> vitaminKUg;
  final Value<double?> vitaminB6Mg;
  final Value<double?> vitaminB12Ug;
  final Value<double?> folateUg;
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
    this.fibreG = const Value.absent(),
    this.sodiumMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.calciumMg = const Value.absent(),
    this.magnesiumMg = const Value.absent(),
    this.ironMg = const Value.absent(),
    this.vitaminAUg = const Value.absent(),
    this.vitaminCMg = const Value.absent(),
    this.vitaminDUg = const Value.absent(),
    this.vitaminEMg = const Value.absent(),
    this.vitaminKUg = const Value.absent(),
    this.vitaminB6Mg = const Value.absent(),
    this.vitaminB12Ug = const Value.absent(),
    this.folateUg = const Value.absent(),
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
    this.fibreG = const Value.absent(),
    this.sodiumMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.calciumMg = const Value.absent(),
    this.magnesiumMg = const Value.absent(),
    this.ironMg = const Value.absent(),
    this.vitaminAUg = const Value.absent(),
    this.vitaminCMg = const Value.absent(),
    this.vitaminDUg = const Value.absent(),
    this.vitaminEMg = const Value.absent(),
    this.vitaminKUg = const Value.absent(),
    this.vitaminB6Mg = const Value.absent(),
    this.vitaminB12Ug = const Value.absent(),
    this.folateUg = const Value.absent(),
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
    Expression<double>? fibreG,
    Expression<double>? sodiumMg,
    Expression<double>? potassiumMg,
    Expression<double>? calciumMg,
    Expression<double>? magnesiumMg,
    Expression<double>? ironMg,
    Expression<double>? vitaminAUg,
    Expression<double>? vitaminCMg,
    Expression<double>? vitaminDUg,
    Expression<double>? vitaminEMg,
    Expression<double>? vitaminKUg,
    Expression<double>? vitaminB6Mg,
    Expression<double>? vitaminB12Ug,
    Expression<double>? folateUg,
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
      if (fibreG != null) 'fibre_g': fibreG,
      if (sodiumMg != null) 'sodium_mg': sodiumMg,
      if (potassiumMg != null) 'potassium_mg': potassiumMg,
      if (calciumMg != null) 'calcium_mg': calciumMg,
      if (magnesiumMg != null) 'magnesium_mg': magnesiumMg,
      if (ironMg != null) 'iron_mg': ironMg,
      if (vitaminAUg != null) 'vitamin_a_ug': vitaminAUg,
      if (vitaminCMg != null) 'vitamin_c_mg': vitaminCMg,
      if (vitaminDUg != null) 'vitamin_d_ug': vitaminDUg,
      if (vitaminEMg != null) 'vitamin_e_mg': vitaminEMg,
      if (vitaminKUg != null) 'vitamin_k_ug': vitaminKUg,
      if (vitaminB6Mg != null) 'vitamin_b6_mg': vitaminB6Mg,
      if (vitaminB12Ug != null) 'vitamin_b12_ug': vitaminB12Ug,
      if (folateUg != null) 'folate_ug': folateUg,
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
    Value<double?>? fibreG,
    Value<double?>? sodiumMg,
    Value<double?>? potassiumMg,
    Value<double?>? calciumMg,
    Value<double?>? magnesiumMg,
    Value<double?>? ironMg,
    Value<double?>? vitaminAUg,
    Value<double?>? vitaminCMg,
    Value<double?>? vitaminDUg,
    Value<double?>? vitaminEMg,
    Value<double?>? vitaminKUg,
    Value<double?>? vitaminB6Mg,
    Value<double?>? vitaminB12Ug,
    Value<double?>? folateUg,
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
      fibreG: fibreG ?? this.fibreG,
      sodiumMg: sodiumMg ?? this.sodiumMg,
      potassiumMg: potassiumMg ?? this.potassiumMg,
      calciumMg: calciumMg ?? this.calciumMg,
      magnesiumMg: magnesiumMg ?? this.magnesiumMg,
      ironMg: ironMg ?? this.ironMg,
      vitaminAUg: vitaminAUg ?? this.vitaminAUg,
      vitaminCMg: vitaminCMg ?? this.vitaminCMg,
      vitaminDUg: vitaminDUg ?? this.vitaminDUg,
      vitaminEMg: vitaminEMg ?? this.vitaminEMg,
      vitaminKUg: vitaminKUg ?? this.vitaminKUg,
      vitaminB6Mg: vitaminB6Mg ?? this.vitaminB6Mg,
      vitaminB12Ug: vitaminB12Ug ?? this.vitaminB12Ug,
      folateUg: folateUg ?? this.folateUg,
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
    if (fibreG.present) {
      map['fibre_g'] = Variable<double>(fibreG.value);
    }
    if (sodiumMg.present) {
      map['sodium_mg'] = Variable<double>(sodiumMg.value);
    }
    if (potassiumMg.present) {
      map['potassium_mg'] = Variable<double>(potassiumMg.value);
    }
    if (calciumMg.present) {
      map['calcium_mg'] = Variable<double>(calciumMg.value);
    }
    if (magnesiumMg.present) {
      map['magnesium_mg'] = Variable<double>(magnesiumMg.value);
    }
    if (ironMg.present) {
      map['iron_mg'] = Variable<double>(ironMg.value);
    }
    if (vitaminAUg.present) {
      map['vitamin_a_ug'] = Variable<double>(vitaminAUg.value);
    }
    if (vitaminCMg.present) {
      map['vitamin_c_mg'] = Variable<double>(vitaminCMg.value);
    }
    if (vitaminDUg.present) {
      map['vitamin_d_ug'] = Variable<double>(vitaminDUg.value);
    }
    if (vitaminEMg.present) {
      map['vitamin_e_mg'] = Variable<double>(vitaminEMg.value);
    }
    if (vitaminKUg.present) {
      map['vitamin_k_ug'] = Variable<double>(vitaminKUg.value);
    }
    if (vitaminB6Mg.present) {
      map['vitamin_b6_mg'] = Variable<double>(vitaminB6Mg.value);
    }
    if (vitaminB12Ug.present) {
      map['vitamin_b12_ug'] = Variable<double>(vitaminB12Ug.value);
    }
    if (folateUg.present) {
      map['folate_ug'] = Variable<double>(folateUg.value);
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
          ..write('fibreG: $fibreG, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('calciumMg: $calciumMg, ')
          ..write('magnesiumMg: $magnesiumMg, ')
          ..write('ironMg: $ironMg, ')
          ..write('vitaminAUg: $vitaminAUg, ')
          ..write('vitaminCMg: $vitaminCMg, ')
          ..write('vitaminDUg: $vitaminDUg, ')
          ..write('vitaminEMg: $vitaminEMg, ')
          ..write('vitaminKUg: $vitaminKUg, ')
          ..write('vitaminB6Mg: $vitaminB6Mg, ')
          ..write('vitaminB12Ug: $vitaminB12Ug, ')
          ..write('folateUg: $folateUg, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MealsTable extends Meals with TableInfo<$MealsTable, Meal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealsTable(this.attachedDatabase, [this._alias]);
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
  static const VerificationMeta _mealTypeMeta = const VerificationMeta(
    'mealType',
  );
  @override
  late final GeneratedColumn<String> mealType = GeneratedColumn<String>(
    'meal_type',
    aliasedName,
    true,
    check: () => mealType.isIn(MealType.all),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    true,
    check: () => ComparableExpr(name.length).isSmallerOrEqualValue(100),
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
    mealType,
    name,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meals';
  @override
  VerificationContext validateIntegrity(
    Insertable<Meal> instance, {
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
    if (data.containsKey('meal_type')) {
      context.handle(
        _mealTypeMeta,
        mealType.isAcceptableOrUnknown(data['meal_type']!, _mealTypeMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  Meal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return Meal(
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
      mealType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal_type'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      ),
    );
  }

  @override
  $MealsTable createAlias(String alias) {
    return $MealsTable(attachedDatabase, alias);
  }
}

class Meal extends DataClass implements Insertable<Meal> {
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
  final String? mealType;
  final String? name;
  const Meal({
    required this.id,
    required this.occurredAtUtc,
    required this.utcOffsetMin,
    required this.timeZone,
    required this.localDate,
    required this.createdAtUtc,
    required this.updatedAtUtc,
    required this.source,
    this.notes,
    this.mealType,
    this.name,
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
    if (!nullToAbsent || mealType != null) {
      map['meal_type'] = Variable<String>(mealType);
    }
    if (!nullToAbsent || name != null) {
      map['name'] = Variable<String>(name);
    }
    return map;
  }

  MealsCompanion toCompanion(bool nullToAbsent) {
    return MealsCompanion(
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
      mealType: mealType == null && nullToAbsent
          ? const Value.absent()
          : Value(mealType),
      name: name == null && nullToAbsent ? const Value.absent() : Value(name),
    );
  }

  factory Meal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return Meal(
      id: serializer.fromJson<String>(json['id']),
      occurredAtUtc: serializer.fromJson<int>(json['occurredAtUtc']),
      utcOffsetMin: serializer.fromJson<int>(json['utcOffsetMin']),
      timeZone: serializer.fromJson<String>(json['timeZone']),
      localDate: serializer.fromJson<String>(json['localDate']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
      source: serializer.fromJson<String>(json['source']),
      notes: serializer.fromJson<String?>(json['notes']),
      mealType: serializer.fromJson<String?>(json['mealType']),
      name: serializer.fromJson<String?>(json['name']),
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
      'mealType': serializer.toJson<String?>(mealType),
      'name': serializer.toJson<String?>(name),
    };
  }

  Meal copyWith({
    String? id,
    int? occurredAtUtc,
    int? utcOffsetMin,
    String? timeZone,
    String? localDate,
    int? createdAtUtc,
    int? updatedAtUtc,
    String? source,
    Value<String?> notes = const Value.absent(),
    Value<String?> mealType = const Value.absent(),
    Value<String?> name = const Value.absent(),
  }) => Meal(
    id: id ?? this.id,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
    timeZone: timeZone ?? this.timeZone,
    localDate: localDate ?? this.localDate,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
    source: source ?? this.source,
    notes: notes.present ? notes.value : this.notes,
    mealType: mealType.present ? mealType.value : this.mealType,
    name: name.present ? name.value : this.name,
  );
  Meal copyWithCompanion(MealsCompanion data) {
    return Meal(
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
      mealType: data.mealType.present ? data.mealType.value : this.mealType,
      name: data.name.present ? data.name.value : this.name,
    );
  }

  @override
  String toString() {
    return (StringBuffer('Meal(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('mealType: $mealType, ')
          ..write('name: $name')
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
    mealType,
    name,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is Meal &&
          other.id == this.id &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.utcOffsetMin == this.utcOffsetMin &&
          other.timeZone == this.timeZone &&
          other.localDate == this.localDate &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc &&
          other.source == this.source &&
          other.notes == this.notes &&
          other.mealType == this.mealType &&
          other.name == this.name);
}

class MealsCompanion extends UpdateCompanion<Meal> {
  final Value<String> id;
  final Value<int> occurredAtUtc;
  final Value<int> utcOffsetMin;
  final Value<String> timeZone;
  final Value<String> localDate;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<String> source;
  final Value<String?> notes;
  final Value<String?> mealType;
  final Value<String?> name;
  final Value<int> rowid;
  const MealsCompanion({
    this.id = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.utcOffsetMin = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.localDate = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.source = const Value.absent(),
    this.notes = const Value.absent(),
    this.mealType = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MealsCompanion.insert({
    required String id,
    required int occurredAtUtc,
    required int utcOffsetMin,
    required String timeZone,
    required String localDate,
    required int createdAtUtc,
    required int updatedAtUtc,
    required String source,
    this.notes = const Value.absent(),
    this.mealType = const Value.absent(),
    this.name = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       occurredAtUtc = Value(occurredAtUtc),
       utcOffsetMin = Value(utcOffsetMin),
       timeZone = Value(timeZone),
       localDate = Value(localDate),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc),
       source = Value(source);
  static Insertable<Meal> custom({
    Expression<String>? id,
    Expression<int>? occurredAtUtc,
    Expression<int>? utcOffsetMin,
    Expression<String>? timeZone,
    Expression<String>? localDate,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<String>? source,
    Expression<String>? notes,
    Expression<String>? mealType,
    Expression<String>? name,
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
      if (mealType != null) 'meal_type': mealType,
      if (name != null) 'name': name,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MealsCompanion copyWith({
    Value<String>? id,
    Value<int>? occurredAtUtc,
    Value<int>? utcOffsetMin,
    Value<String>? timeZone,
    Value<String>? localDate,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<String>? source,
    Value<String?>? notes,
    Value<String?>? mealType,
    Value<String?>? name,
    Value<int>? rowid,
  }) {
    return MealsCompanion(
      id: id ?? this.id,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
      timeZone: timeZone ?? this.timeZone,
      localDate: localDate ?? this.localDate,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      source: source ?? this.source,
      notes: notes ?? this.notes,
      mealType: mealType ?? this.mealType,
      name: name ?? this.name,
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
    if (mealType.present) {
      map['meal_type'] = Variable<String>(mealType.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealsCompanion(')
          ..write('id: $id, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('source: $source, ')
          ..write('notes: $notes, ')
          ..write('mealType: $mealType, ')
          ..write('name: $name, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $MealItemsTable extends MealItems
    with TableInfo<$MealItemsTable, MealItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $MealItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _mealIdMeta = const VerificationMeta('mealId');
  @override
  late final GeneratedColumn<String> mealId = GeneratedColumn<String>(
    'meal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES meals (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    check: () => ComparableExpr(quantity).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityUnitMeta = const VerificationMeta(
    'quantityUnit',
  );
  @override
  late final GeneratedColumn<String> quantityUnit = GeneratedColumn<String>(
    'quantity_unit',
    aliasedName,
    false,
    check: () => ComparableExpr(quantityUnit.length).isSmallerOrEqualValue(20),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<double> kcal = GeneratedColumn<double>(
    'kcal',
    aliasedName,
    true,
    check: () => ComparableExpr(kcal).isBetweenValues(0, 5000),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
    'protein_g',
    aliasedName,
    true,
    check: () => ComparableExpr(proteinG).isBetweenValues(0, 1000),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbsGMeta = const VerificationMeta('carbsG');
  @override
  late final GeneratedColumn<double> carbsG = GeneratedColumn<double>(
    'carbs_g',
    aliasedName,
    true,
    check: () => ComparableExpr(carbsG).isBetweenValues(0, 1000),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatGMeta = const VerificationMeta('fatG');
  @override
  late final GeneratedColumn<double> fatG = GeneratedColumn<double>(
    'fat_g',
    aliasedName,
    true,
    check: () => ComparableExpr(fatG).isBetweenValues(0, 1000),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fibreGMeta = const VerificationMeta('fibreG');
  @override
  late final GeneratedColumn<double> fibreG = GeneratedColumn<double>(
    'fibre_g',
    aliasedName,
    true,
    check: () => ComparableExpr(fibreG).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sodiumMgMeta = const VerificationMeta(
    'sodiumMg',
  );
  @override
  late final GeneratedColumn<double> sodiumMg = GeneratedColumn<double>(
    'sodium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(sodiumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _potassiumMgMeta = const VerificationMeta(
    'potassiumMg',
  );
  @override
  late final GeneratedColumn<double> potassiumMg = GeneratedColumn<double>(
    'potassium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(potassiumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calciumMgMeta = const VerificationMeta(
    'calciumMg',
  );
  @override
  late final GeneratedColumn<double> calciumMg = GeneratedColumn<double>(
    'calcium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(calciumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _magnesiumMgMeta = const VerificationMeta(
    'magnesiumMg',
  );
  @override
  late final GeneratedColumn<double> magnesiumMg = GeneratedColumn<double>(
    'magnesium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(magnesiumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ironMgMeta = const VerificationMeta('ironMg');
  @override
  late final GeneratedColumn<double> ironMg = GeneratedColumn<double>(
    'iron_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(ironMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminAUgMeta = const VerificationMeta(
    'vitaminAUg',
  );
  @override
  late final GeneratedColumn<double> vitaminAUg = GeneratedColumn<double>(
    'vitamin_a_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminAUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminCMgMeta = const VerificationMeta(
    'vitaminCMg',
  );
  @override
  late final GeneratedColumn<double> vitaminCMg = GeneratedColumn<double>(
    'vitamin_c_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminCMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminDUgMeta = const VerificationMeta(
    'vitaminDUg',
  );
  @override
  late final GeneratedColumn<double> vitaminDUg = GeneratedColumn<double>(
    'vitamin_d_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminDUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminEMgMeta = const VerificationMeta(
    'vitaminEMg',
  );
  @override
  late final GeneratedColumn<double> vitaminEMg = GeneratedColumn<double>(
    'vitamin_e_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminEMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminKUgMeta = const VerificationMeta(
    'vitaminKUg',
  );
  @override
  late final GeneratedColumn<double> vitaminKUg = GeneratedColumn<double>(
    'vitamin_k_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminKUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminB6MgMeta = const VerificationMeta(
    'vitaminB6Mg',
  );
  @override
  late final GeneratedColumn<double> vitaminB6Mg = GeneratedColumn<double>(
    'vitamin_b6_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminB6Mg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminB12UgMeta = const VerificationMeta(
    'vitaminB12Ug',
  );
  @override
  late final GeneratedColumn<double> vitaminB12Ug = GeneratedColumn<double>(
    'vitamin_b12_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminB12Ug).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _folateUgMeta = const VerificationMeta(
    'folateUg',
  );
  @override
  late final GeneratedColumn<double> folateUg = GeneratedColumn<double>(
    'folate_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(folateUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    mealId,
    position,
    name,
    quantity,
    quantityUnit,
    kcal,
    proteinG,
    carbsG,
    fatG,
    fibreG,
    sodiumMg,
    potassiumMg,
    calciumMg,
    magnesiumMg,
    ironMg,
    vitaminAUg,
    vitaminCMg,
    vitaminDUg,
    vitaminEMg,
    vitaminKUg,
    vitaminB6Mg,
    vitaminB12Ug,
    folateUg,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'meal_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<MealItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('meal_id')) {
      context.handle(
        _mealIdMeta,
        mealId.isAcceptableOrUnknown(data['meal_id']!, _mealIdMeta),
      );
    } else if (isInserting) {
      context.missing(_mealIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('quantity_unit')) {
      context.handle(
        _quantityUnitMeta,
        quantityUnit.isAcceptableOrUnknown(
          data['quantity_unit']!,
          _quantityUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityUnitMeta);
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    }
    if (data.containsKey('carbs_g')) {
      context.handle(
        _carbsGMeta,
        carbsG.isAcceptableOrUnknown(data['carbs_g']!, _carbsGMeta),
      );
    }
    if (data.containsKey('fat_g')) {
      context.handle(
        _fatGMeta,
        fatG.isAcceptableOrUnknown(data['fat_g']!, _fatGMeta),
      );
    }
    if (data.containsKey('fibre_g')) {
      context.handle(
        _fibreGMeta,
        fibreG.isAcceptableOrUnknown(data['fibre_g']!, _fibreGMeta),
      );
    }
    if (data.containsKey('sodium_mg')) {
      context.handle(
        _sodiumMgMeta,
        sodiumMg.isAcceptableOrUnknown(data['sodium_mg']!, _sodiumMgMeta),
      );
    }
    if (data.containsKey('potassium_mg')) {
      context.handle(
        _potassiumMgMeta,
        potassiumMg.isAcceptableOrUnknown(
          data['potassium_mg']!,
          _potassiumMgMeta,
        ),
      );
    }
    if (data.containsKey('calcium_mg')) {
      context.handle(
        _calciumMgMeta,
        calciumMg.isAcceptableOrUnknown(data['calcium_mg']!, _calciumMgMeta),
      );
    }
    if (data.containsKey('magnesium_mg')) {
      context.handle(
        _magnesiumMgMeta,
        magnesiumMg.isAcceptableOrUnknown(
          data['magnesium_mg']!,
          _magnesiumMgMeta,
        ),
      );
    }
    if (data.containsKey('iron_mg')) {
      context.handle(
        _ironMgMeta,
        ironMg.isAcceptableOrUnknown(data['iron_mg']!, _ironMgMeta),
      );
    }
    if (data.containsKey('vitamin_a_ug')) {
      context.handle(
        _vitaminAUgMeta,
        vitaminAUg.isAcceptableOrUnknown(
          data['vitamin_a_ug']!,
          _vitaminAUgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_c_mg')) {
      context.handle(
        _vitaminCMgMeta,
        vitaminCMg.isAcceptableOrUnknown(
          data['vitamin_c_mg']!,
          _vitaminCMgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_d_ug')) {
      context.handle(
        _vitaminDUgMeta,
        vitaminDUg.isAcceptableOrUnknown(
          data['vitamin_d_ug']!,
          _vitaminDUgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_e_mg')) {
      context.handle(
        _vitaminEMgMeta,
        vitaminEMg.isAcceptableOrUnknown(
          data['vitamin_e_mg']!,
          _vitaminEMgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_k_ug')) {
      context.handle(
        _vitaminKUgMeta,
        vitaminKUg.isAcceptableOrUnknown(
          data['vitamin_k_ug']!,
          _vitaminKUgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_b6_mg')) {
      context.handle(
        _vitaminB6MgMeta,
        vitaminB6Mg.isAcceptableOrUnknown(
          data['vitamin_b6_mg']!,
          _vitaminB6MgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_b12_ug')) {
      context.handle(
        _vitaminB12UgMeta,
        vitaminB12Ug.isAcceptableOrUnknown(
          data['vitamin_b12_ug']!,
          _vitaminB12UgMeta,
        ),
      );
    }
    if (data.containsKey('folate_ug')) {
      context.handle(
        _folateUgMeta,
        folateUg.isAcceptableOrUnknown(data['folate_ug']!, _folateUgMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  MealItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return MealItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      mealId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      quantityUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity_unit'],
      )!,
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kcal'],
      ),
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g'],
      ),
      carbsG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs_g'],
      ),
      fatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_g'],
      ),
      fibreG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fibre_g'],
      ),
      sodiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sodium_mg'],
      ),
      potassiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}potassium_mg'],
      ),
      calciumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calcium_mg'],
      ),
      magnesiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}magnesium_mg'],
      ),
      ironMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}iron_mg'],
      ),
      vitaminAUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_a_ug'],
      ),
      vitaminCMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_c_mg'],
      ),
      vitaminDUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_d_ug'],
      ),
      vitaminEMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_e_mg'],
      ),
      vitaminKUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_k_ug'],
      ),
      vitaminB6Mg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_b6_mg'],
      ),
      vitaminB12Ug: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_b12_ug'],
      ),
      folateUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}folate_ug'],
      ),
    );
  }

  @override
  $MealItemsTable createAlias(String alias) {
    return $MealItemsTable(attachedDatabase, alias);
  }
}

class MealItem extends DataClass implements Insertable<MealItem> {
  /// UUID version 4.
  final String id;
  final String mealId;

  /// The display order, from 0.
  final int position;
  final String name;
  final double quantity;
  final String quantityUnit;
  final double? kcal;
  final double? proteinG;
  final double? carbsG;
  final double? fatG;
  final double? fibreG;
  final double? sodiumMg;
  final double? potassiumMg;
  final double? calciumMg;
  final double? magnesiumMg;
  final double? ironMg;
  final double? vitaminAUg;
  final double? vitaminCMg;
  final double? vitaminDUg;
  final double? vitaminEMg;
  final double? vitaminKUg;
  final double? vitaminB6Mg;
  final double? vitaminB12Ug;
  final double? folateUg;
  const MealItem({
    required this.id,
    required this.mealId,
    required this.position,
    required this.name,
    required this.quantity,
    required this.quantityUnit,
    this.kcal,
    this.proteinG,
    this.carbsG,
    this.fatG,
    this.fibreG,
    this.sodiumMg,
    this.potassiumMg,
    this.calciumMg,
    this.magnesiumMg,
    this.ironMg,
    this.vitaminAUg,
    this.vitaminCMg,
    this.vitaminDUg,
    this.vitaminEMg,
    this.vitaminKUg,
    this.vitaminB6Mg,
    this.vitaminB12Ug,
    this.folateUg,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['meal_id'] = Variable<String>(mealId);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    map['quantity'] = Variable<double>(quantity);
    map['quantity_unit'] = Variable<String>(quantityUnit);
    if (!nullToAbsent || kcal != null) {
      map['kcal'] = Variable<double>(kcal);
    }
    if (!nullToAbsent || proteinG != null) {
      map['protein_g'] = Variable<double>(proteinG);
    }
    if (!nullToAbsent || carbsG != null) {
      map['carbs_g'] = Variable<double>(carbsG);
    }
    if (!nullToAbsent || fatG != null) {
      map['fat_g'] = Variable<double>(fatG);
    }
    if (!nullToAbsent || fibreG != null) {
      map['fibre_g'] = Variable<double>(fibreG);
    }
    if (!nullToAbsent || sodiumMg != null) {
      map['sodium_mg'] = Variable<double>(sodiumMg);
    }
    if (!nullToAbsent || potassiumMg != null) {
      map['potassium_mg'] = Variable<double>(potassiumMg);
    }
    if (!nullToAbsent || calciumMg != null) {
      map['calcium_mg'] = Variable<double>(calciumMg);
    }
    if (!nullToAbsent || magnesiumMg != null) {
      map['magnesium_mg'] = Variable<double>(magnesiumMg);
    }
    if (!nullToAbsent || ironMg != null) {
      map['iron_mg'] = Variable<double>(ironMg);
    }
    if (!nullToAbsent || vitaminAUg != null) {
      map['vitamin_a_ug'] = Variable<double>(vitaminAUg);
    }
    if (!nullToAbsent || vitaminCMg != null) {
      map['vitamin_c_mg'] = Variable<double>(vitaminCMg);
    }
    if (!nullToAbsent || vitaminDUg != null) {
      map['vitamin_d_ug'] = Variable<double>(vitaminDUg);
    }
    if (!nullToAbsent || vitaminEMg != null) {
      map['vitamin_e_mg'] = Variable<double>(vitaminEMg);
    }
    if (!nullToAbsent || vitaminKUg != null) {
      map['vitamin_k_ug'] = Variable<double>(vitaminKUg);
    }
    if (!nullToAbsent || vitaminB6Mg != null) {
      map['vitamin_b6_mg'] = Variable<double>(vitaminB6Mg);
    }
    if (!nullToAbsent || vitaminB12Ug != null) {
      map['vitamin_b12_ug'] = Variable<double>(vitaminB12Ug);
    }
    if (!nullToAbsent || folateUg != null) {
      map['folate_ug'] = Variable<double>(folateUg);
    }
    return map;
  }

  MealItemsCompanion toCompanion(bool nullToAbsent) {
    return MealItemsCompanion(
      id: Value(id),
      mealId: Value(mealId),
      position: Value(position),
      name: Value(name),
      quantity: Value(quantity),
      quantityUnit: Value(quantityUnit),
      kcal: kcal == null && nullToAbsent ? const Value.absent() : Value(kcal),
      proteinG: proteinG == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinG),
      carbsG: carbsG == null && nullToAbsent
          ? const Value.absent()
          : Value(carbsG),
      fatG: fatG == null && nullToAbsent ? const Value.absent() : Value(fatG),
      fibreG: fibreG == null && nullToAbsent
          ? const Value.absent()
          : Value(fibreG),
      sodiumMg: sodiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(sodiumMg),
      potassiumMg: potassiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(potassiumMg),
      calciumMg: calciumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(calciumMg),
      magnesiumMg: magnesiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(magnesiumMg),
      ironMg: ironMg == null && nullToAbsent
          ? const Value.absent()
          : Value(ironMg),
      vitaminAUg: vitaminAUg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminAUg),
      vitaminCMg: vitaminCMg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminCMg),
      vitaminDUg: vitaminDUg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminDUg),
      vitaminEMg: vitaminEMg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminEMg),
      vitaminKUg: vitaminKUg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminKUg),
      vitaminB6Mg: vitaminB6Mg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminB6Mg),
      vitaminB12Ug: vitaminB12Ug == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminB12Ug),
      folateUg: folateUg == null && nullToAbsent
          ? const Value.absent()
          : Value(folateUg),
    );
  }

  factory MealItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return MealItem(
      id: serializer.fromJson<String>(json['id']),
      mealId: serializer.fromJson<String>(json['mealId']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      quantity: serializer.fromJson<double>(json['quantity']),
      quantityUnit: serializer.fromJson<String>(json['quantityUnit']),
      kcal: serializer.fromJson<double?>(json['kcal']),
      proteinG: serializer.fromJson<double?>(json['proteinG']),
      carbsG: serializer.fromJson<double?>(json['carbsG']),
      fatG: serializer.fromJson<double?>(json['fatG']),
      fibreG: serializer.fromJson<double?>(json['fibreG']),
      sodiumMg: serializer.fromJson<double?>(json['sodiumMg']),
      potassiumMg: serializer.fromJson<double?>(json['potassiumMg']),
      calciumMg: serializer.fromJson<double?>(json['calciumMg']),
      magnesiumMg: serializer.fromJson<double?>(json['magnesiumMg']),
      ironMg: serializer.fromJson<double?>(json['ironMg']),
      vitaminAUg: serializer.fromJson<double?>(json['vitaminAUg']),
      vitaminCMg: serializer.fromJson<double?>(json['vitaminCMg']),
      vitaminDUg: serializer.fromJson<double?>(json['vitaminDUg']),
      vitaminEMg: serializer.fromJson<double?>(json['vitaminEMg']),
      vitaminKUg: serializer.fromJson<double?>(json['vitaminKUg']),
      vitaminB6Mg: serializer.fromJson<double?>(json['vitaminB6Mg']),
      vitaminB12Ug: serializer.fromJson<double?>(json['vitaminB12Ug']),
      folateUg: serializer.fromJson<double?>(json['folateUg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'mealId': serializer.toJson<String>(mealId),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'quantity': serializer.toJson<double>(quantity),
      'quantityUnit': serializer.toJson<String>(quantityUnit),
      'kcal': serializer.toJson<double?>(kcal),
      'proteinG': serializer.toJson<double?>(proteinG),
      'carbsG': serializer.toJson<double?>(carbsG),
      'fatG': serializer.toJson<double?>(fatG),
      'fibreG': serializer.toJson<double?>(fibreG),
      'sodiumMg': serializer.toJson<double?>(sodiumMg),
      'potassiumMg': serializer.toJson<double?>(potassiumMg),
      'calciumMg': serializer.toJson<double?>(calciumMg),
      'magnesiumMg': serializer.toJson<double?>(magnesiumMg),
      'ironMg': serializer.toJson<double?>(ironMg),
      'vitaminAUg': serializer.toJson<double?>(vitaminAUg),
      'vitaminCMg': serializer.toJson<double?>(vitaminCMg),
      'vitaminDUg': serializer.toJson<double?>(vitaminDUg),
      'vitaminEMg': serializer.toJson<double?>(vitaminEMg),
      'vitaminKUg': serializer.toJson<double?>(vitaminKUg),
      'vitaminB6Mg': serializer.toJson<double?>(vitaminB6Mg),
      'vitaminB12Ug': serializer.toJson<double?>(vitaminB12Ug),
      'folateUg': serializer.toJson<double?>(folateUg),
    };
  }

  MealItem copyWith({
    String? id,
    String? mealId,
    int? position,
    String? name,
    double? quantity,
    String? quantityUnit,
    Value<double?> kcal = const Value.absent(),
    Value<double?> proteinG = const Value.absent(),
    Value<double?> carbsG = const Value.absent(),
    Value<double?> fatG = const Value.absent(),
    Value<double?> fibreG = const Value.absent(),
    Value<double?> sodiumMg = const Value.absent(),
    Value<double?> potassiumMg = const Value.absent(),
    Value<double?> calciumMg = const Value.absent(),
    Value<double?> magnesiumMg = const Value.absent(),
    Value<double?> ironMg = const Value.absent(),
    Value<double?> vitaminAUg = const Value.absent(),
    Value<double?> vitaminCMg = const Value.absent(),
    Value<double?> vitaminDUg = const Value.absent(),
    Value<double?> vitaminEMg = const Value.absent(),
    Value<double?> vitaminKUg = const Value.absent(),
    Value<double?> vitaminB6Mg = const Value.absent(),
    Value<double?> vitaminB12Ug = const Value.absent(),
    Value<double?> folateUg = const Value.absent(),
  }) => MealItem(
    id: id ?? this.id,
    mealId: mealId ?? this.mealId,
    position: position ?? this.position,
    name: name ?? this.name,
    quantity: quantity ?? this.quantity,
    quantityUnit: quantityUnit ?? this.quantityUnit,
    kcal: kcal.present ? kcal.value : this.kcal,
    proteinG: proteinG.present ? proteinG.value : this.proteinG,
    carbsG: carbsG.present ? carbsG.value : this.carbsG,
    fatG: fatG.present ? fatG.value : this.fatG,
    fibreG: fibreG.present ? fibreG.value : this.fibreG,
    sodiumMg: sodiumMg.present ? sodiumMg.value : this.sodiumMg,
    potassiumMg: potassiumMg.present ? potassiumMg.value : this.potassiumMg,
    calciumMg: calciumMg.present ? calciumMg.value : this.calciumMg,
    magnesiumMg: magnesiumMg.present ? magnesiumMg.value : this.magnesiumMg,
    ironMg: ironMg.present ? ironMg.value : this.ironMg,
    vitaminAUg: vitaminAUg.present ? vitaminAUg.value : this.vitaminAUg,
    vitaminCMg: vitaminCMg.present ? vitaminCMg.value : this.vitaminCMg,
    vitaminDUg: vitaminDUg.present ? vitaminDUg.value : this.vitaminDUg,
    vitaminEMg: vitaminEMg.present ? vitaminEMg.value : this.vitaminEMg,
    vitaminKUg: vitaminKUg.present ? vitaminKUg.value : this.vitaminKUg,
    vitaminB6Mg: vitaminB6Mg.present ? vitaminB6Mg.value : this.vitaminB6Mg,
    vitaminB12Ug: vitaminB12Ug.present ? vitaminB12Ug.value : this.vitaminB12Ug,
    folateUg: folateUg.present ? folateUg.value : this.folateUg,
  );
  MealItem copyWithCompanion(MealItemsCompanion data) {
    return MealItem(
      id: data.id.present ? data.id.value : this.id,
      mealId: data.mealId.present ? data.mealId.value : this.mealId,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      quantityUnit: data.quantityUnit.present
          ? data.quantityUnit.value
          : this.quantityUnit,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbsG: data.carbsG.present ? data.carbsG.value : this.carbsG,
      fatG: data.fatG.present ? data.fatG.value : this.fatG,
      fibreG: data.fibreG.present ? data.fibreG.value : this.fibreG,
      sodiumMg: data.sodiumMg.present ? data.sodiumMg.value : this.sodiumMg,
      potassiumMg: data.potassiumMg.present
          ? data.potassiumMg.value
          : this.potassiumMg,
      calciumMg: data.calciumMg.present ? data.calciumMg.value : this.calciumMg,
      magnesiumMg: data.magnesiumMg.present
          ? data.magnesiumMg.value
          : this.magnesiumMg,
      ironMg: data.ironMg.present ? data.ironMg.value : this.ironMg,
      vitaminAUg: data.vitaminAUg.present
          ? data.vitaminAUg.value
          : this.vitaminAUg,
      vitaminCMg: data.vitaminCMg.present
          ? data.vitaminCMg.value
          : this.vitaminCMg,
      vitaminDUg: data.vitaminDUg.present
          ? data.vitaminDUg.value
          : this.vitaminDUg,
      vitaminEMg: data.vitaminEMg.present
          ? data.vitaminEMg.value
          : this.vitaminEMg,
      vitaminKUg: data.vitaminKUg.present
          ? data.vitaminKUg.value
          : this.vitaminKUg,
      vitaminB6Mg: data.vitaminB6Mg.present
          ? data.vitaminB6Mg.value
          : this.vitaminB6Mg,
      vitaminB12Ug: data.vitaminB12Ug.present
          ? data.vitaminB12Ug.value
          : this.vitaminB12Ug,
      folateUg: data.folateUg.present ? data.folateUg.value : this.folateUg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('MealItem(')
          ..write('id: $id, ')
          ..write('mealId: $mealId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('kcal: $kcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('fibreG: $fibreG, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('calciumMg: $calciumMg, ')
          ..write('magnesiumMg: $magnesiumMg, ')
          ..write('ironMg: $ironMg, ')
          ..write('vitaminAUg: $vitaminAUg, ')
          ..write('vitaminCMg: $vitaminCMg, ')
          ..write('vitaminDUg: $vitaminDUg, ')
          ..write('vitaminEMg: $vitaminEMg, ')
          ..write('vitaminKUg: $vitaminKUg, ')
          ..write('vitaminB6Mg: $vitaminB6Mg, ')
          ..write('vitaminB12Ug: $vitaminB12Ug, ')
          ..write('folateUg: $folateUg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    mealId,
    position,
    name,
    quantity,
    quantityUnit,
    kcal,
    proteinG,
    carbsG,
    fatG,
    fibreG,
    sodiumMg,
    potassiumMg,
    calciumMg,
    magnesiumMg,
    ironMg,
    vitaminAUg,
    vitaminCMg,
    vitaminDUg,
    vitaminEMg,
    vitaminKUg,
    vitaminB6Mg,
    vitaminB12Ug,
    folateUg,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is MealItem &&
          other.id == this.id &&
          other.mealId == this.mealId &&
          other.position == this.position &&
          other.name == this.name &&
          other.quantity == this.quantity &&
          other.quantityUnit == this.quantityUnit &&
          other.kcal == this.kcal &&
          other.proteinG == this.proteinG &&
          other.carbsG == this.carbsG &&
          other.fatG == this.fatG &&
          other.fibreG == this.fibreG &&
          other.sodiumMg == this.sodiumMg &&
          other.potassiumMg == this.potassiumMg &&
          other.calciumMg == this.calciumMg &&
          other.magnesiumMg == this.magnesiumMg &&
          other.ironMg == this.ironMg &&
          other.vitaminAUg == this.vitaminAUg &&
          other.vitaminCMg == this.vitaminCMg &&
          other.vitaminDUg == this.vitaminDUg &&
          other.vitaminEMg == this.vitaminEMg &&
          other.vitaminKUg == this.vitaminKUg &&
          other.vitaminB6Mg == this.vitaminB6Mg &&
          other.vitaminB12Ug == this.vitaminB12Ug &&
          other.folateUg == this.folateUg);
}

class MealItemsCompanion extends UpdateCompanion<MealItem> {
  final Value<String> id;
  final Value<String> mealId;
  final Value<int> position;
  final Value<String> name;
  final Value<double> quantity;
  final Value<String> quantityUnit;
  final Value<double?> kcal;
  final Value<double?> proteinG;
  final Value<double?> carbsG;
  final Value<double?> fatG;
  final Value<double?> fibreG;
  final Value<double?> sodiumMg;
  final Value<double?> potassiumMg;
  final Value<double?> calciumMg;
  final Value<double?> magnesiumMg;
  final Value<double?> ironMg;
  final Value<double?> vitaminAUg;
  final Value<double?> vitaminCMg;
  final Value<double?> vitaminDUg;
  final Value<double?> vitaminEMg;
  final Value<double?> vitaminKUg;
  final Value<double?> vitaminB6Mg;
  final Value<double?> vitaminB12Ug;
  final Value<double?> folateUg;
  final Value<int> rowid;
  const MealItemsCompanion({
    this.id = const Value.absent(),
    this.mealId = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    this.kcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.fibreG = const Value.absent(),
    this.sodiumMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.calciumMg = const Value.absent(),
    this.magnesiumMg = const Value.absent(),
    this.ironMg = const Value.absent(),
    this.vitaminAUg = const Value.absent(),
    this.vitaminCMg = const Value.absent(),
    this.vitaminDUg = const Value.absent(),
    this.vitaminEMg = const Value.absent(),
    this.vitaminKUg = const Value.absent(),
    this.vitaminB6Mg = const Value.absent(),
    this.vitaminB12Ug = const Value.absent(),
    this.folateUg = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  MealItemsCompanion.insert({
    required String id,
    required String mealId,
    required int position,
    required String name,
    required double quantity,
    required String quantityUnit,
    this.kcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.fibreG = const Value.absent(),
    this.sodiumMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.calciumMg = const Value.absent(),
    this.magnesiumMg = const Value.absent(),
    this.ironMg = const Value.absent(),
    this.vitaminAUg = const Value.absent(),
    this.vitaminCMg = const Value.absent(),
    this.vitaminDUg = const Value.absent(),
    this.vitaminEMg = const Value.absent(),
    this.vitaminKUg = const Value.absent(),
    this.vitaminB6Mg = const Value.absent(),
    this.vitaminB12Ug = const Value.absent(),
    this.folateUg = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       mealId = Value(mealId),
       position = Value(position),
       name = Value(name),
       quantity = Value(quantity),
       quantityUnit = Value(quantityUnit);
  static Insertable<MealItem> custom({
    Expression<String>? id,
    Expression<String>? mealId,
    Expression<int>? position,
    Expression<String>? name,
    Expression<double>? quantity,
    Expression<String>? quantityUnit,
    Expression<double>? kcal,
    Expression<double>? proteinG,
    Expression<double>? carbsG,
    Expression<double>? fatG,
    Expression<double>? fibreG,
    Expression<double>? sodiumMg,
    Expression<double>? potassiumMg,
    Expression<double>? calciumMg,
    Expression<double>? magnesiumMg,
    Expression<double>? ironMg,
    Expression<double>? vitaminAUg,
    Expression<double>? vitaminCMg,
    Expression<double>? vitaminDUg,
    Expression<double>? vitaminEMg,
    Expression<double>? vitaminKUg,
    Expression<double>? vitaminB6Mg,
    Expression<double>? vitaminB12Ug,
    Expression<double>? folateUg,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (mealId != null) 'meal_id': mealId,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (quantityUnit != null) 'quantity_unit': quantityUnit,
      if (kcal != null) 'kcal': kcal,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbsG != null) 'carbs_g': carbsG,
      if (fatG != null) 'fat_g': fatG,
      if (fibreG != null) 'fibre_g': fibreG,
      if (sodiumMg != null) 'sodium_mg': sodiumMg,
      if (potassiumMg != null) 'potassium_mg': potassiumMg,
      if (calciumMg != null) 'calcium_mg': calciumMg,
      if (magnesiumMg != null) 'magnesium_mg': magnesiumMg,
      if (ironMg != null) 'iron_mg': ironMg,
      if (vitaminAUg != null) 'vitamin_a_ug': vitaminAUg,
      if (vitaminCMg != null) 'vitamin_c_mg': vitaminCMg,
      if (vitaminDUg != null) 'vitamin_d_ug': vitaminDUg,
      if (vitaminEMg != null) 'vitamin_e_mg': vitaminEMg,
      if (vitaminKUg != null) 'vitamin_k_ug': vitaminKUg,
      if (vitaminB6Mg != null) 'vitamin_b6_mg': vitaminB6Mg,
      if (vitaminB12Ug != null) 'vitamin_b12_ug': vitaminB12Ug,
      if (folateUg != null) 'folate_ug': folateUg,
      if (rowid != null) 'rowid': rowid,
    });
  }

  MealItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? mealId,
    Value<int>? position,
    Value<String>? name,
    Value<double>? quantity,
    Value<String>? quantityUnit,
    Value<double?>? kcal,
    Value<double?>? proteinG,
    Value<double?>? carbsG,
    Value<double?>? fatG,
    Value<double?>? fibreG,
    Value<double?>? sodiumMg,
    Value<double?>? potassiumMg,
    Value<double?>? calciumMg,
    Value<double?>? magnesiumMg,
    Value<double?>? ironMg,
    Value<double?>? vitaminAUg,
    Value<double?>? vitaminCMg,
    Value<double?>? vitaminDUg,
    Value<double?>? vitaminEMg,
    Value<double?>? vitaminKUg,
    Value<double?>? vitaminB6Mg,
    Value<double?>? vitaminB12Ug,
    Value<double?>? folateUg,
    Value<int>? rowid,
  }) {
    return MealItemsCompanion(
      id: id ?? this.id,
      mealId: mealId ?? this.mealId,
      position: position ?? this.position,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      quantityUnit: quantityUnit ?? this.quantityUnit,
      kcal: kcal ?? this.kcal,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      fibreG: fibreG ?? this.fibreG,
      sodiumMg: sodiumMg ?? this.sodiumMg,
      potassiumMg: potassiumMg ?? this.potassiumMg,
      calciumMg: calciumMg ?? this.calciumMg,
      magnesiumMg: magnesiumMg ?? this.magnesiumMg,
      ironMg: ironMg ?? this.ironMg,
      vitaminAUg: vitaminAUg ?? this.vitaminAUg,
      vitaminCMg: vitaminCMg ?? this.vitaminCMg,
      vitaminDUg: vitaminDUg ?? this.vitaminDUg,
      vitaminEMg: vitaminEMg ?? this.vitaminEMg,
      vitaminKUg: vitaminKUg ?? this.vitaminKUg,
      vitaminB6Mg: vitaminB6Mg ?? this.vitaminB6Mg,
      vitaminB12Ug: vitaminB12Ug ?? this.vitaminB12Ug,
      folateUg: folateUg ?? this.folateUg,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (mealId.present) {
      map['meal_id'] = Variable<String>(mealId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (quantityUnit.present) {
      map['quantity_unit'] = Variable<String>(quantityUnit.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<double>(kcal.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    if (carbsG.present) {
      map['carbs_g'] = Variable<double>(carbsG.value);
    }
    if (fatG.present) {
      map['fat_g'] = Variable<double>(fatG.value);
    }
    if (fibreG.present) {
      map['fibre_g'] = Variable<double>(fibreG.value);
    }
    if (sodiumMg.present) {
      map['sodium_mg'] = Variable<double>(sodiumMg.value);
    }
    if (potassiumMg.present) {
      map['potassium_mg'] = Variable<double>(potassiumMg.value);
    }
    if (calciumMg.present) {
      map['calcium_mg'] = Variable<double>(calciumMg.value);
    }
    if (magnesiumMg.present) {
      map['magnesium_mg'] = Variable<double>(magnesiumMg.value);
    }
    if (ironMg.present) {
      map['iron_mg'] = Variable<double>(ironMg.value);
    }
    if (vitaminAUg.present) {
      map['vitamin_a_ug'] = Variable<double>(vitaminAUg.value);
    }
    if (vitaminCMg.present) {
      map['vitamin_c_mg'] = Variable<double>(vitaminCMg.value);
    }
    if (vitaminDUg.present) {
      map['vitamin_d_ug'] = Variable<double>(vitaminDUg.value);
    }
    if (vitaminEMg.present) {
      map['vitamin_e_mg'] = Variable<double>(vitaminEMg.value);
    }
    if (vitaminKUg.present) {
      map['vitamin_k_ug'] = Variable<double>(vitaminKUg.value);
    }
    if (vitaminB6Mg.present) {
      map['vitamin_b6_mg'] = Variable<double>(vitaminB6Mg.value);
    }
    if (vitaminB12Ug.present) {
      map['vitamin_b12_ug'] = Variable<double>(vitaminB12Ug.value);
    }
    if (folateUg.present) {
      map['folate_ug'] = Variable<double>(folateUg.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('MealItemsCompanion(')
          ..write('id: $id, ')
          ..write('mealId: $mealId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('kcal: $kcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('fibreG: $fibreG, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('calciumMg: $calciumMg, ')
          ..write('magnesiumMg: $magnesiumMg, ')
          ..write('ironMg: $ironMg, ')
          ..write('vitaminAUg: $vitaminAUg, ')
          ..write('vitaminCMg: $vitaminCMg, ')
          ..write('vitaminDUg: $vitaminDUg, ')
          ..write('vitaminEMg: $vitaminEMg, ')
          ..write('vitaminKUg: $vitaminKUg, ')
          ..write('vitaminB6Mg: $vitaminB6Mg, ')
          ..write('vitaminB12Ug: $vitaminB12Ug, ')
          ..write('folateUg: $folateUg, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedMealsTable extends SavedMeals
    with TableInfo<$SavedMealsTable, SavedMeal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedMealsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  @override
  List<GeneratedColumn> get $columns => [id, name, createdAtUtc, updatedAtUtc];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_meals';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedMeal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedMeal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedMeal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
    );
  }

  @override
  $SavedMealsTable createAlias(String alias) {
    return $SavedMealsTable(attachedDatabase, alias);
  }
}

class SavedMeal extends DataClass implements Insertable<SavedMeal> {
  /// UUID version 4.
  final String id;
  final String name;
  final int createdAtUtc;
  final int updatedAtUtc;
  const SavedMeal({
    required this.id,
    required this.name,
    required this.createdAtUtc,
    required this.updatedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    return map;
  }

  SavedMealsCompanion toCompanion(bool nullToAbsent) {
    return SavedMealsCompanion(
      id: Value(id),
      name: Value(name),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory SavedMeal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedMeal(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
    };
  }

  SavedMeal copyWith({
    String? id,
    String? name,
    int? createdAtUtc,
    int? updatedAtUtc,
  }) => SavedMeal(
    id: id ?? this.id,
    name: name ?? this.name,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
  );
  SavedMeal copyWithCompanion(SavedMealsCompanion data) {
    return SavedMeal(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedMeal(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(id, name, createdAtUtc, updatedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedMeal &&
          other.id == this.id &&
          other.name == this.name &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class SavedMealsCompanion extends UpdateCompanion<SavedMeal> {
  final Value<String> id;
  final Value<String> name;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> rowid;
  const SavedMealsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedMealsCompanion.insert({
    required String id,
    required String name,
    required int createdAtUtc,
    required int updatedAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc);
  static Insertable<SavedMeal> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedMealsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? rowid,
  }) {
    return SavedMealsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedMealsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedMealItemsTable extends SavedMealItems
    with TableInfo<$SavedMealItemsTable, SavedMealItem> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedMealItemsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedMealIdMeta = const VerificationMeta(
    'savedMealId',
  );
  @override
  late final GeneratedColumn<String> savedMealId = GeneratedColumn<String>(
    'saved_meal_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'REFERENCES saved_meals (id) ON DELETE CASCADE',
    ),
  );
  static const VerificationMeta _positionMeta = const VerificationMeta(
    'position',
  );
  @override
  late final GeneratedColumn<int> position = GeneratedColumn<int>(
    'position',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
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
  static const VerificationMeta _quantityMeta = const VerificationMeta(
    'quantity',
  );
  @override
  late final GeneratedColumn<double> quantity = GeneratedColumn<double>(
    'quantity',
    aliasedName,
    false,
    check: () => ComparableExpr(quantity).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _quantityUnitMeta = const VerificationMeta(
    'quantityUnit',
  );
  @override
  late final GeneratedColumn<String> quantityUnit = GeneratedColumn<String>(
    'quantity_unit',
    aliasedName,
    false,
    check: () => ComparableExpr(quantityUnit.length).isSmallerOrEqualValue(20),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _kcalMeta = const VerificationMeta('kcal');
  @override
  late final GeneratedColumn<double> kcal = GeneratedColumn<double>(
    'kcal',
    aliasedName,
    true,
    check: () => ComparableExpr(kcal).isBetweenValues(0, 5000),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
    'protein_g',
    aliasedName,
    true,
    check: () => ComparableExpr(proteinG).isBetweenValues(0, 1000),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _carbsGMeta = const VerificationMeta('carbsG');
  @override
  late final GeneratedColumn<double> carbsG = GeneratedColumn<double>(
    'carbs_g',
    aliasedName,
    true,
    check: () => ComparableExpr(carbsG).isBetweenValues(0, 1000),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fatGMeta = const VerificationMeta('fatG');
  @override
  late final GeneratedColumn<double> fatG = GeneratedColumn<double>(
    'fat_g',
    aliasedName,
    true,
    check: () => ComparableExpr(fatG).isBetweenValues(0, 1000),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fibreGMeta = const VerificationMeta('fibreG');
  @override
  late final GeneratedColumn<double> fibreG = GeneratedColumn<double>(
    'fibre_g',
    aliasedName,
    true,
    check: () => ComparableExpr(fibreG).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sodiumMgMeta = const VerificationMeta(
    'sodiumMg',
  );
  @override
  late final GeneratedColumn<double> sodiumMg = GeneratedColumn<double>(
    'sodium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(sodiumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _potassiumMgMeta = const VerificationMeta(
    'potassiumMg',
  );
  @override
  late final GeneratedColumn<double> potassiumMg = GeneratedColumn<double>(
    'potassium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(potassiumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calciumMgMeta = const VerificationMeta(
    'calciumMg',
  );
  @override
  late final GeneratedColumn<double> calciumMg = GeneratedColumn<double>(
    'calcium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(calciumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _magnesiumMgMeta = const VerificationMeta(
    'magnesiumMg',
  );
  @override
  late final GeneratedColumn<double> magnesiumMg = GeneratedColumn<double>(
    'magnesium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(magnesiumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ironMgMeta = const VerificationMeta('ironMg');
  @override
  late final GeneratedColumn<double> ironMg = GeneratedColumn<double>(
    'iron_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(ironMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminAUgMeta = const VerificationMeta(
    'vitaminAUg',
  );
  @override
  late final GeneratedColumn<double> vitaminAUg = GeneratedColumn<double>(
    'vitamin_a_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminAUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminCMgMeta = const VerificationMeta(
    'vitaminCMg',
  );
  @override
  late final GeneratedColumn<double> vitaminCMg = GeneratedColumn<double>(
    'vitamin_c_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminCMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminDUgMeta = const VerificationMeta(
    'vitaminDUg',
  );
  @override
  late final GeneratedColumn<double> vitaminDUg = GeneratedColumn<double>(
    'vitamin_d_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminDUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminEMgMeta = const VerificationMeta(
    'vitaminEMg',
  );
  @override
  late final GeneratedColumn<double> vitaminEMg = GeneratedColumn<double>(
    'vitamin_e_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminEMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminKUgMeta = const VerificationMeta(
    'vitaminKUg',
  );
  @override
  late final GeneratedColumn<double> vitaminKUg = GeneratedColumn<double>(
    'vitamin_k_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminKUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminB6MgMeta = const VerificationMeta(
    'vitaminB6Mg',
  );
  @override
  late final GeneratedColumn<double> vitaminB6Mg = GeneratedColumn<double>(
    'vitamin_b6_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminB6Mg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminB12UgMeta = const VerificationMeta(
    'vitaminB12Ug',
  );
  @override
  late final GeneratedColumn<double> vitaminB12Ug = GeneratedColumn<double>(
    'vitamin_b12_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminB12Ug).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _folateUgMeta = const VerificationMeta(
    'folateUg',
  );
  @override
  late final GeneratedColumn<double> folateUg = GeneratedColumn<double>(
    'folate_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(folateUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    savedMealId,
    position,
    name,
    quantity,
    quantityUnit,
    kcal,
    proteinG,
    carbsG,
    fatG,
    fibreG,
    sodiumMg,
    potassiumMg,
    calciumMg,
    magnesiumMg,
    ironMg,
    vitaminAUg,
    vitaminCMg,
    vitaminDUg,
    vitaminEMg,
    vitaminKUg,
    vitaminB6Mg,
    vitaminB12Ug,
    folateUg,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_meal_items';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedMealItem> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('saved_meal_id')) {
      context.handle(
        _savedMealIdMeta,
        savedMealId.isAcceptableOrUnknown(
          data['saved_meal_id']!,
          _savedMealIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_savedMealIdMeta);
    }
    if (data.containsKey('position')) {
      context.handle(
        _positionMeta,
        position.isAcceptableOrUnknown(data['position']!, _positionMeta),
      );
    } else if (isInserting) {
      context.missing(_positionMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('quantity')) {
      context.handle(
        _quantityMeta,
        quantity.isAcceptableOrUnknown(data['quantity']!, _quantityMeta),
      );
    } else if (isInserting) {
      context.missing(_quantityMeta);
    }
    if (data.containsKey('quantity_unit')) {
      context.handle(
        _quantityUnitMeta,
        quantityUnit.isAcceptableOrUnknown(
          data['quantity_unit']!,
          _quantityUnitMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_quantityUnitMeta);
    }
    if (data.containsKey('kcal')) {
      context.handle(
        _kcalMeta,
        kcal.isAcceptableOrUnknown(data['kcal']!, _kcalMeta),
      );
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    }
    if (data.containsKey('carbs_g')) {
      context.handle(
        _carbsGMeta,
        carbsG.isAcceptableOrUnknown(data['carbs_g']!, _carbsGMeta),
      );
    }
    if (data.containsKey('fat_g')) {
      context.handle(
        _fatGMeta,
        fatG.isAcceptableOrUnknown(data['fat_g']!, _fatGMeta),
      );
    }
    if (data.containsKey('fibre_g')) {
      context.handle(
        _fibreGMeta,
        fibreG.isAcceptableOrUnknown(data['fibre_g']!, _fibreGMeta),
      );
    }
    if (data.containsKey('sodium_mg')) {
      context.handle(
        _sodiumMgMeta,
        sodiumMg.isAcceptableOrUnknown(data['sodium_mg']!, _sodiumMgMeta),
      );
    }
    if (data.containsKey('potassium_mg')) {
      context.handle(
        _potassiumMgMeta,
        potassiumMg.isAcceptableOrUnknown(
          data['potassium_mg']!,
          _potassiumMgMeta,
        ),
      );
    }
    if (data.containsKey('calcium_mg')) {
      context.handle(
        _calciumMgMeta,
        calciumMg.isAcceptableOrUnknown(data['calcium_mg']!, _calciumMgMeta),
      );
    }
    if (data.containsKey('magnesium_mg')) {
      context.handle(
        _magnesiumMgMeta,
        magnesiumMg.isAcceptableOrUnknown(
          data['magnesium_mg']!,
          _magnesiumMgMeta,
        ),
      );
    }
    if (data.containsKey('iron_mg')) {
      context.handle(
        _ironMgMeta,
        ironMg.isAcceptableOrUnknown(data['iron_mg']!, _ironMgMeta),
      );
    }
    if (data.containsKey('vitamin_a_ug')) {
      context.handle(
        _vitaminAUgMeta,
        vitaminAUg.isAcceptableOrUnknown(
          data['vitamin_a_ug']!,
          _vitaminAUgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_c_mg')) {
      context.handle(
        _vitaminCMgMeta,
        vitaminCMg.isAcceptableOrUnknown(
          data['vitamin_c_mg']!,
          _vitaminCMgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_d_ug')) {
      context.handle(
        _vitaminDUgMeta,
        vitaminDUg.isAcceptableOrUnknown(
          data['vitamin_d_ug']!,
          _vitaminDUgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_e_mg')) {
      context.handle(
        _vitaminEMgMeta,
        vitaminEMg.isAcceptableOrUnknown(
          data['vitamin_e_mg']!,
          _vitaminEMgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_k_ug')) {
      context.handle(
        _vitaminKUgMeta,
        vitaminKUg.isAcceptableOrUnknown(
          data['vitamin_k_ug']!,
          _vitaminKUgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_b6_mg')) {
      context.handle(
        _vitaminB6MgMeta,
        vitaminB6Mg.isAcceptableOrUnknown(
          data['vitamin_b6_mg']!,
          _vitaminB6MgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_b12_ug')) {
      context.handle(
        _vitaminB12UgMeta,
        vitaminB12Ug.isAcceptableOrUnknown(
          data['vitamin_b12_ug']!,
          _vitaminB12UgMeta,
        ),
      );
    }
    if (data.containsKey('folate_ug')) {
      context.handle(
        _folateUgMeta,
        folateUg.isAcceptableOrUnknown(data['folate_ug']!, _folateUgMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedMealItem map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedMealItem(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      savedMealId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_meal_id'],
      )!,
      position: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}position'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      quantity: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}quantity'],
      )!,
      quantityUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}quantity_unit'],
      )!,
      kcal: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}kcal'],
      ),
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g'],
      ),
      carbsG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs_g'],
      ),
      fatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_g'],
      ),
      fibreG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fibre_g'],
      ),
      sodiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sodium_mg'],
      ),
      potassiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}potassium_mg'],
      ),
      calciumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calcium_mg'],
      ),
      magnesiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}magnesium_mg'],
      ),
      ironMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}iron_mg'],
      ),
      vitaminAUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_a_ug'],
      ),
      vitaminCMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_c_mg'],
      ),
      vitaminDUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_d_ug'],
      ),
      vitaminEMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_e_mg'],
      ),
      vitaminKUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_k_ug'],
      ),
      vitaminB6Mg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_b6_mg'],
      ),
      vitaminB12Ug: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_b12_ug'],
      ),
      folateUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}folate_ug'],
      ),
    );
  }

  @override
  $SavedMealItemsTable createAlias(String alias) {
    return $SavedMealItemsTable(attachedDatabase, alias);
  }
}

class SavedMealItem extends DataClass implements Insertable<SavedMealItem> {
  /// UUID version 4.
  final String id;
  final String savedMealId;

  /// The display order, from 0.
  final int position;
  final String name;
  final double quantity;
  final String quantityUnit;
  final double? kcal;
  final double? proteinG;
  final double? carbsG;
  final double? fatG;
  final double? fibreG;
  final double? sodiumMg;
  final double? potassiumMg;
  final double? calciumMg;
  final double? magnesiumMg;
  final double? ironMg;
  final double? vitaminAUg;
  final double? vitaminCMg;
  final double? vitaminDUg;
  final double? vitaminEMg;
  final double? vitaminKUg;
  final double? vitaminB6Mg;
  final double? vitaminB12Ug;
  final double? folateUg;
  const SavedMealItem({
    required this.id,
    required this.savedMealId,
    required this.position,
    required this.name,
    required this.quantity,
    required this.quantityUnit,
    this.kcal,
    this.proteinG,
    this.carbsG,
    this.fatG,
    this.fibreG,
    this.sodiumMg,
    this.potassiumMg,
    this.calciumMg,
    this.magnesiumMg,
    this.ironMg,
    this.vitaminAUg,
    this.vitaminCMg,
    this.vitaminDUg,
    this.vitaminEMg,
    this.vitaminKUg,
    this.vitaminB6Mg,
    this.vitaminB12Ug,
    this.folateUg,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['saved_meal_id'] = Variable<String>(savedMealId);
    map['position'] = Variable<int>(position);
    map['name'] = Variable<String>(name);
    map['quantity'] = Variable<double>(quantity);
    map['quantity_unit'] = Variable<String>(quantityUnit);
    if (!nullToAbsent || kcal != null) {
      map['kcal'] = Variable<double>(kcal);
    }
    if (!nullToAbsent || proteinG != null) {
      map['protein_g'] = Variable<double>(proteinG);
    }
    if (!nullToAbsent || carbsG != null) {
      map['carbs_g'] = Variable<double>(carbsG);
    }
    if (!nullToAbsent || fatG != null) {
      map['fat_g'] = Variable<double>(fatG);
    }
    if (!nullToAbsent || fibreG != null) {
      map['fibre_g'] = Variable<double>(fibreG);
    }
    if (!nullToAbsent || sodiumMg != null) {
      map['sodium_mg'] = Variable<double>(sodiumMg);
    }
    if (!nullToAbsent || potassiumMg != null) {
      map['potassium_mg'] = Variable<double>(potassiumMg);
    }
    if (!nullToAbsent || calciumMg != null) {
      map['calcium_mg'] = Variable<double>(calciumMg);
    }
    if (!nullToAbsent || magnesiumMg != null) {
      map['magnesium_mg'] = Variable<double>(magnesiumMg);
    }
    if (!nullToAbsent || ironMg != null) {
      map['iron_mg'] = Variable<double>(ironMg);
    }
    if (!nullToAbsent || vitaminAUg != null) {
      map['vitamin_a_ug'] = Variable<double>(vitaminAUg);
    }
    if (!nullToAbsent || vitaminCMg != null) {
      map['vitamin_c_mg'] = Variable<double>(vitaminCMg);
    }
    if (!nullToAbsent || vitaminDUg != null) {
      map['vitamin_d_ug'] = Variable<double>(vitaminDUg);
    }
    if (!nullToAbsent || vitaminEMg != null) {
      map['vitamin_e_mg'] = Variable<double>(vitaminEMg);
    }
    if (!nullToAbsent || vitaminKUg != null) {
      map['vitamin_k_ug'] = Variable<double>(vitaminKUg);
    }
    if (!nullToAbsent || vitaminB6Mg != null) {
      map['vitamin_b6_mg'] = Variable<double>(vitaminB6Mg);
    }
    if (!nullToAbsent || vitaminB12Ug != null) {
      map['vitamin_b12_ug'] = Variable<double>(vitaminB12Ug);
    }
    if (!nullToAbsent || folateUg != null) {
      map['folate_ug'] = Variable<double>(folateUg);
    }
    return map;
  }

  SavedMealItemsCompanion toCompanion(bool nullToAbsent) {
    return SavedMealItemsCompanion(
      id: Value(id),
      savedMealId: Value(savedMealId),
      position: Value(position),
      name: Value(name),
      quantity: Value(quantity),
      quantityUnit: Value(quantityUnit),
      kcal: kcal == null && nullToAbsent ? const Value.absent() : Value(kcal),
      proteinG: proteinG == null && nullToAbsent
          ? const Value.absent()
          : Value(proteinG),
      carbsG: carbsG == null && nullToAbsent
          ? const Value.absent()
          : Value(carbsG),
      fatG: fatG == null && nullToAbsent ? const Value.absent() : Value(fatG),
      fibreG: fibreG == null && nullToAbsent
          ? const Value.absent()
          : Value(fibreG),
      sodiumMg: sodiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(sodiumMg),
      potassiumMg: potassiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(potassiumMg),
      calciumMg: calciumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(calciumMg),
      magnesiumMg: magnesiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(magnesiumMg),
      ironMg: ironMg == null && nullToAbsent
          ? const Value.absent()
          : Value(ironMg),
      vitaminAUg: vitaminAUg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminAUg),
      vitaminCMg: vitaminCMg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminCMg),
      vitaminDUg: vitaminDUg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminDUg),
      vitaminEMg: vitaminEMg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminEMg),
      vitaminKUg: vitaminKUg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminKUg),
      vitaminB6Mg: vitaminB6Mg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminB6Mg),
      vitaminB12Ug: vitaminB12Ug == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminB12Ug),
      folateUg: folateUg == null && nullToAbsent
          ? const Value.absent()
          : Value(folateUg),
    );
  }

  factory SavedMealItem.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedMealItem(
      id: serializer.fromJson<String>(json['id']),
      savedMealId: serializer.fromJson<String>(json['savedMealId']),
      position: serializer.fromJson<int>(json['position']),
      name: serializer.fromJson<String>(json['name']),
      quantity: serializer.fromJson<double>(json['quantity']),
      quantityUnit: serializer.fromJson<String>(json['quantityUnit']),
      kcal: serializer.fromJson<double?>(json['kcal']),
      proteinG: serializer.fromJson<double?>(json['proteinG']),
      carbsG: serializer.fromJson<double?>(json['carbsG']),
      fatG: serializer.fromJson<double?>(json['fatG']),
      fibreG: serializer.fromJson<double?>(json['fibreG']),
      sodiumMg: serializer.fromJson<double?>(json['sodiumMg']),
      potassiumMg: serializer.fromJson<double?>(json['potassiumMg']),
      calciumMg: serializer.fromJson<double?>(json['calciumMg']),
      magnesiumMg: serializer.fromJson<double?>(json['magnesiumMg']),
      ironMg: serializer.fromJson<double?>(json['ironMg']),
      vitaminAUg: serializer.fromJson<double?>(json['vitaminAUg']),
      vitaminCMg: serializer.fromJson<double?>(json['vitaminCMg']),
      vitaminDUg: serializer.fromJson<double?>(json['vitaminDUg']),
      vitaminEMg: serializer.fromJson<double?>(json['vitaminEMg']),
      vitaminKUg: serializer.fromJson<double?>(json['vitaminKUg']),
      vitaminB6Mg: serializer.fromJson<double?>(json['vitaminB6Mg']),
      vitaminB12Ug: serializer.fromJson<double?>(json['vitaminB12Ug']),
      folateUg: serializer.fromJson<double?>(json['folateUg']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'savedMealId': serializer.toJson<String>(savedMealId),
      'position': serializer.toJson<int>(position),
      'name': serializer.toJson<String>(name),
      'quantity': serializer.toJson<double>(quantity),
      'quantityUnit': serializer.toJson<String>(quantityUnit),
      'kcal': serializer.toJson<double?>(kcal),
      'proteinG': serializer.toJson<double?>(proteinG),
      'carbsG': serializer.toJson<double?>(carbsG),
      'fatG': serializer.toJson<double?>(fatG),
      'fibreG': serializer.toJson<double?>(fibreG),
      'sodiumMg': serializer.toJson<double?>(sodiumMg),
      'potassiumMg': serializer.toJson<double?>(potassiumMg),
      'calciumMg': serializer.toJson<double?>(calciumMg),
      'magnesiumMg': serializer.toJson<double?>(magnesiumMg),
      'ironMg': serializer.toJson<double?>(ironMg),
      'vitaminAUg': serializer.toJson<double?>(vitaminAUg),
      'vitaminCMg': serializer.toJson<double?>(vitaminCMg),
      'vitaminDUg': serializer.toJson<double?>(vitaminDUg),
      'vitaminEMg': serializer.toJson<double?>(vitaminEMg),
      'vitaminKUg': serializer.toJson<double?>(vitaminKUg),
      'vitaminB6Mg': serializer.toJson<double?>(vitaminB6Mg),
      'vitaminB12Ug': serializer.toJson<double?>(vitaminB12Ug),
      'folateUg': serializer.toJson<double?>(folateUg),
    };
  }

  SavedMealItem copyWith({
    String? id,
    String? savedMealId,
    int? position,
    String? name,
    double? quantity,
    String? quantityUnit,
    Value<double?> kcal = const Value.absent(),
    Value<double?> proteinG = const Value.absent(),
    Value<double?> carbsG = const Value.absent(),
    Value<double?> fatG = const Value.absent(),
    Value<double?> fibreG = const Value.absent(),
    Value<double?> sodiumMg = const Value.absent(),
    Value<double?> potassiumMg = const Value.absent(),
    Value<double?> calciumMg = const Value.absent(),
    Value<double?> magnesiumMg = const Value.absent(),
    Value<double?> ironMg = const Value.absent(),
    Value<double?> vitaminAUg = const Value.absent(),
    Value<double?> vitaminCMg = const Value.absent(),
    Value<double?> vitaminDUg = const Value.absent(),
    Value<double?> vitaminEMg = const Value.absent(),
    Value<double?> vitaminKUg = const Value.absent(),
    Value<double?> vitaminB6Mg = const Value.absent(),
    Value<double?> vitaminB12Ug = const Value.absent(),
    Value<double?> folateUg = const Value.absent(),
  }) => SavedMealItem(
    id: id ?? this.id,
    savedMealId: savedMealId ?? this.savedMealId,
    position: position ?? this.position,
    name: name ?? this.name,
    quantity: quantity ?? this.quantity,
    quantityUnit: quantityUnit ?? this.quantityUnit,
    kcal: kcal.present ? kcal.value : this.kcal,
    proteinG: proteinG.present ? proteinG.value : this.proteinG,
    carbsG: carbsG.present ? carbsG.value : this.carbsG,
    fatG: fatG.present ? fatG.value : this.fatG,
    fibreG: fibreG.present ? fibreG.value : this.fibreG,
    sodiumMg: sodiumMg.present ? sodiumMg.value : this.sodiumMg,
    potassiumMg: potassiumMg.present ? potassiumMg.value : this.potassiumMg,
    calciumMg: calciumMg.present ? calciumMg.value : this.calciumMg,
    magnesiumMg: magnesiumMg.present ? magnesiumMg.value : this.magnesiumMg,
    ironMg: ironMg.present ? ironMg.value : this.ironMg,
    vitaminAUg: vitaminAUg.present ? vitaminAUg.value : this.vitaminAUg,
    vitaminCMg: vitaminCMg.present ? vitaminCMg.value : this.vitaminCMg,
    vitaminDUg: vitaminDUg.present ? vitaminDUg.value : this.vitaminDUg,
    vitaminEMg: vitaminEMg.present ? vitaminEMg.value : this.vitaminEMg,
    vitaminKUg: vitaminKUg.present ? vitaminKUg.value : this.vitaminKUg,
    vitaminB6Mg: vitaminB6Mg.present ? vitaminB6Mg.value : this.vitaminB6Mg,
    vitaminB12Ug: vitaminB12Ug.present ? vitaminB12Ug.value : this.vitaminB12Ug,
    folateUg: folateUg.present ? folateUg.value : this.folateUg,
  );
  SavedMealItem copyWithCompanion(SavedMealItemsCompanion data) {
    return SavedMealItem(
      id: data.id.present ? data.id.value : this.id,
      savedMealId: data.savedMealId.present
          ? data.savedMealId.value
          : this.savedMealId,
      position: data.position.present ? data.position.value : this.position,
      name: data.name.present ? data.name.value : this.name,
      quantity: data.quantity.present ? data.quantity.value : this.quantity,
      quantityUnit: data.quantityUnit.present
          ? data.quantityUnit.value
          : this.quantityUnit,
      kcal: data.kcal.present ? data.kcal.value : this.kcal,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbsG: data.carbsG.present ? data.carbsG.value : this.carbsG,
      fatG: data.fatG.present ? data.fatG.value : this.fatG,
      fibreG: data.fibreG.present ? data.fibreG.value : this.fibreG,
      sodiumMg: data.sodiumMg.present ? data.sodiumMg.value : this.sodiumMg,
      potassiumMg: data.potassiumMg.present
          ? data.potassiumMg.value
          : this.potassiumMg,
      calciumMg: data.calciumMg.present ? data.calciumMg.value : this.calciumMg,
      magnesiumMg: data.magnesiumMg.present
          ? data.magnesiumMg.value
          : this.magnesiumMg,
      ironMg: data.ironMg.present ? data.ironMg.value : this.ironMg,
      vitaminAUg: data.vitaminAUg.present
          ? data.vitaminAUg.value
          : this.vitaminAUg,
      vitaminCMg: data.vitaminCMg.present
          ? data.vitaminCMg.value
          : this.vitaminCMg,
      vitaminDUg: data.vitaminDUg.present
          ? data.vitaminDUg.value
          : this.vitaminDUg,
      vitaminEMg: data.vitaminEMg.present
          ? data.vitaminEMg.value
          : this.vitaminEMg,
      vitaminKUg: data.vitaminKUg.present
          ? data.vitaminKUg.value
          : this.vitaminKUg,
      vitaminB6Mg: data.vitaminB6Mg.present
          ? data.vitaminB6Mg.value
          : this.vitaminB6Mg,
      vitaminB12Ug: data.vitaminB12Ug.present
          ? data.vitaminB12Ug.value
          : this.vitaminB12Ug,
      folateUg: data.folateUg.present ? data.folateUg.value : this.folateUg,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedMealItem(')
          ..write('id: $id, ')
          ..write('savedMealId: $savedMealId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('kcal: $kcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('fibreG: $fibreG, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('calciumMg: $calciumMg, ')
          ..write('magnesiumMg: $magnesiumMg, ')
          ..write('ironMg: $ironMg, ')
          ..write('vitaminAUg: $vitaminAUg, ')
          ..write('vitaminCMg: $vitaminCMg, ')
          ..write('vitaminDUg: $vitaminDUg, ')
          ..write('vitaminEMg: $vitaminEMg, ')
          ..write('vitaminKUg: $vitaminKUg, ')
          ..write('vitaminB6Mg: $vitaminB6Mg, ')
          ..write('vitaminB12Ug: $vitaminB12Ug, ')
          ..write('folateUg: $folateUg')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    savedMealId,
    position,
    name,
    quantity,
    quantityUnit,
    kcal,
    proteinG,
    carbsG,
    fatG,
    fibreG,
    sodiumMg,
    potassiumMg,
    calciumMg,
    magnesiumMg,
    ironMg,
    vitaminAUg,
    vitaminCMg,
    vitaminDUg,
    vitaminEMg,
    vitaminKUg,
    vitaminB6Mg,
    vitaminB12Ug,
    folateUg,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedMealItem &&
          other.id == this.id &&
          other.savedMealId == this.savedMealId &&
          other.position == this.position &&
          other.name == this.name &&
          other.quantity == this.quantity &&
          other.quantityUnit == this.quantityUnit &&
          other.kcal == this.kcal &&
          other.proteinG == this.proteinG &&
          other.carbsG == this.carbsG &&
          other.fatG == this.fatG &&
          other.fibreG == this.fibreG &&
          other.sodiumMg == this.sodiumMg &&
          other.potassiumMg == this.potassiumMg &&
          other.calciumMg == this.calciumMg &&
          other.magnesiumMg == this.magnesiumMg &&
          other.ironMg == this.ironMg &&
          other.vitaminAUg == this.vitaminAUg &&
          other.vitaminCMg == this.vitaminCMg &&
          other.vitaminDUg == this.vitaminDUg &&
          other.vitaminEMg == this.vitaminEMg &&
          other.vitaminKUg == this.vitaminKUg &&
          other.vitaminB6Mg == this.vitaminB6Mg &&
          other.vitaminB12Ug == this.vitaminB12Ug &&
          other.folateUg == this.folateUg);
}

class SavedMealItemsCompanion extends UpdateCompanion<SavedMealItem> {
  final Value<String> id;
  final Value<String> savedMealId;
  final Value<int> position;
  final Value<String> name;
  final Value<double> quantity;
  final Value<String> quantityUnit;
  final Value<double?> kcal;
  final Value<double?> proteinG;
  final Value<double?> carbsG;
  final Value<double?> fatG;
  final Value<double?> fibreG;
  final Value<double?> sodiumMg;
  final Value<double?> potassiumMg;
  final Value<double?> calciumMg;
  final Value<double?> magnesiumMg;
  final Value<double?> ironMg;
  final Value<double?> vitaminAUg;
  final Value<double?> vitaminCMg;
  final Value<double?> vitaminDUg;
  final Value<double?> vitaminEMg;
  final Value<double?> vitaminKUg;
  final Value<double?> vitaminB6Mg;
  final Value<double?> vitaminB12Ug;
  final Value<double?> folateUg;
  final Value<int> rowid;
  const SavedMealItemsCompanion({
    this.id = const Value.absent(),
    this.savedMealId = const Value.absent(),
    this.position = const Value.absent(),
    this.name = const Value.absent(),
    this.quantity = const Value.absent(),
    this.quantityUnit = const Value.absent(),
    this.kcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.fibreG = const Value.absent(),
    this.sodiumMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.calciumMg = const Value.absent(),
    this.magnesiumMg = const Value.absent(),
    this.ironMg = const Value.absent(),
    this.vitaminAUg = const Value.absent(),
    this.vitaminCMg = const Value.absent(),
    this.vitaminDUg = const Value.absent(),
    this.vitaminEMg = const Value.absent(),
    this.vitaminKUg = const Value.absent(),
    this.vitaminB6Mg = const Value.absent(),
    this.vitaminB12Ug = const Value.absent(),
    this.folateUg = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedMealItemsCompanion.insert({
    required String id,
    required String savedMealId,
    required int position,
    required String name,
    required double quantity,
    required String quantityUnit,
    this.kcal = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.fibreG = const Value.absent(),
    this.sodiumMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.calciumMg = const Value.absent(),
    this.magnesiumMg = const Value.absent(),
    this.ironMg = const Value.absent(),
    this.vitaminAUg = const Value.absent(),
    this.vitaminCMg = const Value.absent(),
    this.vitaminDUg = const Value.absent(),
    this.vitaminEMg = const Value.absent(),
    this.vitaminKUg = const Value.absent(),
    this.vitaminB6Mg = const Value.absent(),
    this.vitaminB12Ug = const Value.absent(),
    this.folateUg = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       savedMealId = Value(savedMealId),
       position = Value(position),
       name = Value(name),
       quantity = Value(quantity),
       quantityUnit = Value(quantityUnit);
  static Insertable<SavedMealItem> custom({
    Expression<String>? id,
    Expression<String>? savedMealId,
    Expression<int>? position,
    Expression<String>? name,
    Expression<double>? quantity,
    Expression<String>? quantityUnit,
    Expression<double>? kcal,
    Expression<double>? proteinG,
    Expression<double>? carbsG,
    Expression<double>? fatG,
    Expression<double>? fibreG,
    Expression<double>? sodiumMg,
    Expression<double>? potassiumMg,
    Expression<double>? calciumMg,
    Expression<double>? magnesiumMg,
    Expression<double>? ironMg,
    Expression<double>? vitaminAUg,
    Expression<double>? vitaminCMg,
    Expression<double>? vitaminDUg,
    Expression<double>? vitaminEMg,
    Expression<double>? vitaminKUg,
    Expression<double>? vitaminB6Mg,
    Expression<double>? vitaminB12Ug,
    Expression<double>? folateUg,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (savedMealId != null) 'saved_meal_id': savedMealId,
      if (position != null) 'position': position,
      if (name != null) 'name': name,
      if (quantity != null) 'quantity': quantity,
      if (quantityUnit != null) 'quantity_unit': quantityUnit,
      if (kcal != null) 'kcal': kcal,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbsG != null) 'carbs_g': carbsG,
      if (fatG != null) 'fat_g': fatG,
      if (fibreG != null) 'fibre_g': fibreG,
      if (sodiumMg != null) 'sodium_mg': sodiumMg,
      if (potassiumMg != null) 'potassium_mg': potassiumMg,
      if (calciumMg != null) 'calcium_mg': calciumMg,
      if (magnesiumMg != null) 'magnesium_mg': magnesiumMg,
      if (ironMg != null) 'iron_mg': ironMg,
      if (vitaminAUg != null) 'vitamin_a_ug': vitaminAUg,
      if (vitaminCMg != null) 'vitamin_c_mg': vitaminCMg,
      if (vitaminDUg != null) 'vitamin_d_ug': vitaminDUg,
      if (vitaminEMg != null) 'vitamin_e_mg': vitaminEMg,
      if (vitaminKUg != null) 'vitamin_k_ug': vitaminKUg,
      if (vitaminB6Mg != null) 'vitamin_b6_mg': vitaminB6Mg,
      if (vitaminB12Ug != null) 'vitamin_b12_ug': vitaminB12Ug,
      if (folateUg != null) 'folate_ug': folateUg,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedMealItemsCompanion copyWith({
    Value<String>? id,
    Value<String>? savedMealId,
    Value<int>? position,
    Value<String>? name,
    Value<double>? quantity,
    Value<String>? quantityUnit,
    Value<double?>? kcal,
    Value<double?>? proteinG,
    Value<double?>? carbsG,
    Value<double?>? fatG,
    Value<double?>? fibreG,
    Value<double?>? sodiumMg,
    Value<double?>? potassiumMg,
    Value<double?>? calciumMg,
    Value<double?>? magnesiumMg,
    Value<double?>? ironMg,
    Value<double?>? vitaminAUg,
    Value<double?>? vitaminCMg,
    Value<double?>? vitaminDUg,
    Value<double?>? vitaminEMg,
    Value<double?>? vitaminKUg,
    Value<double?>? vitaminB6Mg,
    Value<double?>? vitaminB12Ug,
    Value<double?>? folateUg,
    Value<int>? rowid,
  }) {
    return SavedMealItemsCompanion(
      id: id ?? this.id,
      savedMealId: savedMealId ?? this.savedMealId,
      position: position ?? this.position,
      name: name ?? this.name,
      quantity: quantity ?? this.quantity,
      quantityUnit: quantityUnit ?? this.quantityUnit,
      kcal: kcal ?? this.kcal,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      fibreG: fibreG ?? this.fibreG,
      sodiumMg: sodiumMg ?? this.sodiumMg,
      potassiumMg: potassiumMg ?? this.potassiumMg,
      calciumMg: calciumMg ?? this.calciumMg,
      magnesiumMg: magnesiumMg ?? this.magnesiumMg,
      ironMg: ironMg ?? this.ironMg,
      vitaminAUg: vitaminAUg ?? this.vitaminAUg,
      vitaminCMg: vitaminCMg ?? this.vitaminCMg,
      vitaminDUg: vitaminDUg ?? this.vitaminDUg,
      vitaminEMg: vitaminEMg ?? this.vitaminEMg,
      vitaminKUg: vitaminKUg ?? this.vitaminKUg,
      vitaminB6Mg: vitaminB6Mg ?? this.vitaminB6Mg,
      vitaminB12Ug: vitaminB12Ug ?? this.vitaminB12Ug,
      folateUg: folateUg ?? this.folateUg,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (savedMealId.present) {
      map['saved_meal_id'] = Variable<String>(savedMealId.value);
    }
    if (position.present) {
      map['position'] = Variable<int>(position.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (quantity.present) {
      map['quantity'] = Variable<double>(quantity.value);
    }
    if (quantityUnit.present) {
      map['quantity_unit'] = Variable<String>(quantityUnit.value);
    }
    if (kcal.present) {
      map['kcal'] = Variable<double>(kcal.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    if (carbsG.present) {
      map['carbs_g'] = Variable<double>(carbsG.value);
    }
    if (fatG.present) {
      map['fat_g'] = Variable<double>(fatG.value);
    }
    if (fibreG.present) {
      map['fibre_g'] = Variable<double>(fibreG.value);
    }
    if (sodiumMg.present) {
      map['sodium_mg'] = Variable<double>(sodiumMg.value);
    }
    if (potassiumMg.present) {
      map['potassium_mg'] = Variable<double>(potassiumMg.value);
    }
    if (calciumMg.present) {
      map['calcium_mg'] = Variable<double>(calciumMg.value);
    }
    if (magnesiumMg.present) {
      map['magnesium_mg'] = Variable<double>(magnesiumMg.value);
    }
    if (ironMg.present) {
      map['iron_mg'] = Variable<double>(ironMg.value);
    }
    if (vitaminAUg.present) {
      map['vitamin_a_ug'] = Variable<double>(vitaminAUg.value);
    }
    if (vitaminCMg.present) {
      map['vitamin_c_mg'] = Variable<double>(vitaminCMg.value);
    }
    if (vitaminDUg.present) {
      map['vitamin_d_ug'] = Variable<double>(vitaminDUg.value);
    }
    if (vitaminEMg.present) {
      map['vitamin_e_mg'] = Variable<double>(vitaminEMg.value);
    }
    if (vitaminKUg.present) {
      map['vitamin_k_ug'] = Variable<double>(vitaminKUg.value);
    }
    if (vitaminB6Mg.present) {
      map['vitamin_b6_mg'] = Variable<double>(vitaminB6Mg.value);
    }
    if (vitaminB12Ug.present) {
      map['vitamin_b12_ug'] = Variable<double>(vitaminB12Ug.value);
    }
    if (folateUg.present) {
      map['folate_ug'] = Variable<double>(folateUg.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedMealItemsCompanion(')
          ..write('id: $id, ')
          ..write('savedMealId: $savedMealId, ')
          ..write('position: $position, ')
          ..write('name: $name, ')
          ..write('quantity: $quantity, ')
          ..write('quantityUnit: $quantityUnit, ')
          ..write('kcal: $kcal, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('fibreG: $fibreG, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('calciumMg: $calciumMg, ')
          ..write('magnesiumMg: $magnesiumMg, ')
          ..write('ironMg: $ironMg, ')
          ..write('vitaminAUg: $vitaminAUg, ')
          ..write('vitaminCMg: $vitaminCMg, ')
          ..write('vitaminDUg: $vitaminDUg, ')
          ..write('vitaminEMg: $vitaminEMg, ')
          ..write('vitaminKUg: $vitaminKUg, ')
          ..write('vitaminB6Mg: $vitaminB6Mg, ')
          ..write('vitaminB12Ug: $vitaminB12Ug, ')
          ..write('folateUg: $folateUg, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $NutritionTargetsTable extends NutritionTargets
    with TableInfo<$NutritionTargetsTable, NutritionTarget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $NutritionTargetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _measureMeta = const VerificationMeta(
    'measure',
  );
  @override
  late final GeneratedColumn<String> measure = GeneratedColumn<String>(
    'measure',
    aliasedName,
    false,
    check: () => measure.isIn(TargetMeasure.all),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyAmountMeta = const VerificationMeta(
    'dailyAmount',
  );
  @override
  late final GeneratedColumn<double> dailyAmount = GeneratedColumn<double>(
    'daily_amount',
    aliasedName,
    true,
    check: () => ComparableExpr(dailyAmount).isBiggerThanValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _effectiveFromMeta = const VerificationMeta(
    'effectiveFrom',
  );
  @override
  late final GeneratedColumn<String> effectiveFrom = GeneratedColumn<String>(
    'effective_from',
    aliasedName,
    false,
    type: DriftSqlType.string,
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    measure,
    dailyAmount,
    effectiveFrom,
    updatedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'nutrition_targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<NutritionTarget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('measure')) {
      context.handle(
        _measureMeta,
        measure.isAcceptableOrUnknown(data['measure']!, _measureMeta),
      );
    } else if (isInserting) {
      context.missing(_measureMeta);
    }
    if (data.containsKey('daily_amount')) {
      context.handle(
        _dailyAmountMeta,
        dailyAmount.isAcceptableOrUnknown(
          data['daily_amount']!,
          _dailyAmountMeta,
        ),
      );
    }
    if (data.containsKey('effective_from')) {
      context.handle(
        _effectiveFromMeta,
        effectiveFrom.isAcceptableOrUnknown(
          data['effective_from']!,
          _effectiveFromMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveFromMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  List<Set<GeneratedColumn>> get uniqueKeys => [
    {measure, effectiveFrom},
  ];
  @override
  NutritionTarget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return NutritionTarget(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      measure: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}measure'],
      )!,
      dailyAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}daily_amount'],
      ),
      effectiveFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_from'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
    );
  }

  @override
  $NutritionTargetsTable createAlias(String alias) {
    return $NutritionTargetsTable(attachedDatabase, alias);
  }
}

class NutritionTarget extends DataClass implements Insertable<NutritionTarget> {
  /// UUID version 4.
  final String id;
  final String measure;

  /// In the unit of the measure. Empty means "no target from this date on".
  final double? dailyAmount;

  /// `YYYY-MM-DD`.
  final String effectiveFrom;
  final int updatedAtUtc;
  const NutritionTarget({
    required this.id,
    required this.measure,
    this.dailyAmount,
    required this.effectiveFrom,
    required this.updatedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['measure'] = Variable<String>(measure);
    if (!nullToAbsent || dailyAmount != null) {
      map['daily_amount'] = Variable<double>(dailyAmount);
    }
    map['effective_from'] = Variable<String>(effectiveFrom);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    return map;
  }

  NutritionTargetsCompanion toCompanion(bool nullToAbsent) {
    return NutritionTargetsCompanion(
      id: Value(id),
      measure: Value(measure),
      dailyAmount: dailyAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyAmount),
      effectiveFrom: Value(effectiveFrom),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory NutritionTarget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return NutritionTarget(
      id: serializer.fromJson<String>(json['id']),
      measure: serializer.fromJson<String>(json['measure']),
      dailyAmount: serializer.fromJson<double?>(json['dailyAmount']),
      effectiveFrom: serializer.fromJson<String>(json['effectiveFrom']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'measure': serializer.toJson<String>(measure),
      'dailyAmount': serializer.toJson<double?>(dailyAmount),
      'effectiveFrom': serializer.toJson<String>(effectiveFrom),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
    };
  }

  NutritionTarget copyWith({
    String? id,
    String? measure,
    Value<double?> dailyAmount = const Value.absent(),
    String? effectiveFrom,
    int? updatedAtUtc,
  }) => NutritionTarget(
    id: id ?? this.id,
    measure: measure ?? this.measure,
    dailyAmount: dailyAmount.present ? dailyAmount.value : this.dailyAmount,
    effectiveFrom: effectiveFrom ?? this.effectiveFrom,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
  );
  NutritionTarget copyWithCompanion(NutritionTargetsCompanion data) {
    return NutritionTarget(
      id: data.id.present ? data.id.value : this.id,
      measure: data.measure.present ? data.measure.value : this.measure,
      dailyAmount: data.dailyAmount.present
          ? data.dailyAmount.value
          : this.dailyAmount,
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('NutritionTarget(')
          ..write('id: $id, ')
          ..write('measure: $measure, ')
          ..write('dailyAmount: $dailyAmount, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, measure, dailyAmount, effectiveFrom, updatedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is NutritionTarget &&
          other.id == this.id &&
          other.measure == this.measure &&
          other.dailyAmount == this.dailyAmount &&
          other.effectiveFrom == this.effectiveFrom &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class NutritionTargetsCompanion extends UpdateCompanion<NutritionTarget> {
  final Value<String> id;
  final Value<String> measure;
  final Value<double?> dailyAmount;
  final Value<String> effectiveFrom;
  final Value<int> updatedAtUtc;
  final Value<int> rowid;
  const NutritionTargetsCompanion({
    this.id = const Value.absent(),
    this.measure = const Value.absent(),
    this.dailyAmount = const Value.absent(),
    this.effectiveFrom = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  NutritionTargetsCompanion.insert({
    required String id,
    required String measure,
    this.dailyAmount = const Value.absent(),
    required String effectiveFrom,
    required int updatedAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       measure = Value(measure),
       effectiveFrom = Value(effectiveFrom),
       updatedAtUtc = Value(updatedAtUtc);
  static Insertable<NutritionTarget> custom({
    Expression<String>? id,
    Expression<String>? measure,
    Expression<double>? dailyAmount,
    Expression<String>? effectiveFrom,
    Expression<int>? updatedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (measure != null) 'measure': measure,
      if (dailyAmount != null) 'daily_amount': dailyAmount,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  NutritionTargetsCompanion copyWith({
    Value<String>? id,
    Value<String>? measure,
    Value<double?>? dailyAmount,
    Value<String>? effectiveFrom,
    Value<int>? updatedAtUtc,
    Value<int>? rowid,
  }) {
    return NutritionTargetsCompanion(
      id: id ?? this.id,
      measure: measure ?? this.measure,
      dailyAmount: dailyAmount ?? this.dailyAmount,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (measure.present) {
      map['measure'] = Variable<String>(measure.value);
    }
    if (dailyAmount.present) {
      map['daily_amount'] = Variable<double>(dailyAmount.value);
    }
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<String>(effectiveFrom.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('NutritionTargetsCompanion(')
          ..write('id: $id, ')
          ..write('measure: $measure, ')
          ..write('dailyAmount: $dailyAmount, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $WaterTargetsTable extends WaterTargets
    with TableInfo<$WaterTargetsTable, WaterTarget> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $WaterTargetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _dailyAmountMlMeta = const VerificationMeta(
    'dailyAmountMl',
  );
  @override
  late final GeneratedColumn<int> dailyAmountMl = GeneratedColumn<int>(
    'daily_amount_ml',
    aliasedName,
    true,
    check: () => ComparableExpr(dailyAmountMl).isBiggerThanValue(0),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _effectiveFromMeta = const VerificationMeta(
    'effectiveFrom',
  );
  @override
  late final GeneratedColumn<String> effectiveFrom = GeneratedColumn<String>(
    'effective_from',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    dailyAmountMl,
    effectiveFrom,
    updatedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'water_targets';
  @override
  VerificationContext validateIntegrity(
    Insertable<WaterTarget> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('daily_amount_ml')) {
      context.handle(
        _dailyAmountMlMeta,
        dailyAmountMl.isAcceptableOrUnknown(
          data['daily_amount_ml']!,
          _dailyAmountMlMeta,
        ),
      );
    }
    if (data.containsKey('effective_from')) {
      context.handle(
        _effectiveFromMeta,
        effectiveFrom.isAcceptableOrUnknown(
          data['effective_from']!,
          _effectiveFromMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_effectiveFromMeta);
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  WaterTarget map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return WaterTarget(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      dailyAmountMl: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_amount_ml'],
      ),
      effectiveFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}effective_from'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
    );
  }

  @override
  $WaterTargetsTable createAlias(String alias) {
    return $WaterTargetsTable(attachedDatabase, alias);
  }
}

class WaterTarget extends DataClass implements Insertable<WaterTarget> {
  /// UUID version 4.
  final String id;

  /// Empty means "no target from this date on".
  final int? dailyAmountMl;

  /// `YYYY-MM-DD`.
  final String effectiveFrom;
  final int updatedAtUtc;
  const WaterTarget({
    required this.id,
    this.dailyAmountMl,
    required this.effectiveFrom,
    required this.updatedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || dailyAmountMl != null) {
      map['daily_amount_ml'] = Variable<int>(dailyAmountMl);
    }
    map['effective_from'] = Variable<String>(effectiveFrom);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    return map;
  }

  WaterTargetsCompanion toCompanion(bool nullToAbsent) {
    return WaterTargetsCompanion(
      id: Value(id),
      dailyAmountMl: dailyAmountMl == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyAmountMl),
      effectiveFrom: Value(effectiveFrom),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory WaterTarget.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return WaterTarget(
      id: serializer.fromJson<String>(json['id']),
      dailyAmountMl: serializer.fromJson<int?>(json['dailyAmountMl']),
      effectiveFrom: serializer.fromJson<String>(json['effectiveFrom']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'dailyAmountMl': serializer.toJson<int?>(dailyAmountMl),
      'effectiveFrom': serializer.toJson<String>(effectiveFrom),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
    };
  }

  WaterTarget copyWith({
    String? id,
    Value<int?> dailyAmountMl = const Value.absent(),
    String? effectiveFrom,
    int? updatedAtUtc,
  }) => WaterTarget(
    id: id ?? this.id,
    dailyAmountMl: dailyAmountMl.present
        ? dailyAmountMl.value
        : this.dailyAmountMl,
    effectiveFrom: effectiveFrom ?? this.effectiveFrom,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
  );
  WaterTarget copyWithCompanion(WaterTargetsCompanion data) {
    return WaterTarget(
      id: data.id.present ? data.id.value : this.id,
      dailyAmountMl: data.dailyAmountMl.present
          ? data.dailyAmountMl.value
          : this.dailyAmountMl,
      effectiveFrom: data.effectiveFrom.present
          ? data.effectiveFrom.value
          : this.effectiveFrom,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('WaterTarget(')
          ..write('id: $id, ')
          ..write('dailyAmountMl: $dailyAmountMl, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, dailyAmountMl, effectiveFrom, updatedAtUtc);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is WaterTarget &&
          other.id == this.id &&
          other.dailyAmountMl == this.dailyAmountMl &&
          other.effectiveFrom == this.effectiveFrom &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class WaterTargetsCompanion extends UpdateCompanion<WaterTarget> {
  final Value<String> id;
  final Value<int?> dailyAmountMl;
  final Value<String> effectiveFrom;
  final Value<int> updatedAtUtc;
  final Value<int> rowid;
  const WaterTargetsCompanion({
    this.id = const Value.absent(),
    this.dailyAmountMl = const Value.absent(),
    this.effectiveFrom = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  WaterTargetsCompanion.insert({
    required String id,
    this.dailyAmountMl = const Value.absent(),
    required String effectiveFrom,
    required int updatedAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       effectiveFrom = Value(effectiveFrom),
       updatedAtUtc = Value(updatedAtUtc);
  static Insertable<WaterTarget> custom({
    Expression<String>? id,
    Expression<int>? dailyAmountMl,
    Expression<String>? effectiveFrom,
    Expression<int>? updatedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (dailyAmountMl != null) 'daily_amount_ml': dailyAmountMl,
      if (effectiveFrom != null) 'effective_from': effectiveFrom,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  WaterTargetsCompanion copyWith({
    Value<String>? id,
    Value<int?>? dailyAmountMl,
    Value<String>? effectiveFrom,
    Value<int>? updatedAtUtc,
    Value<int>? rowid,
  }) {
    return WaterTargetsCompanion(
      id: id ?? this.id,
      dailyAmountMl: dailyAmountMl ?? this.dailyAmountMl,
      effectiveFrom: effectiveFrom ?? this.effectiveFrom,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (dailyAmountMl.present) {
      map['daily_amount_ml'] = Variable<int>(dailyAmountMl.value);
    }
    if (effectiveFrom.present) {
      map['effective_from'] = Variable<String>(effectiveFrom.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('WaterTargetsCompanion(')
          ..write('id: $id, ')
          ..write('dailyAmountMl: $dailyAmountMl, ')
          ..write('effectiveFrom: $effectiveFrom, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GlucoseReadingsTable extends GlucoseReadings
    with TableInfo<$GlucoseReadingsTable, GlucoseReading> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GlucoseReadingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _healthkitUuidMeta = const VerificationMeta(
    'healthkitUuid',
  );
  @override
  late final GeneratedColumn<String> healthkitUuid = GeneratedColumn<String>(
    'healthkit_uuid',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways('UNIQUE'),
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
  static const VerificationMeta _valueMgDlMeta = const VerificationMeta(
    'valueMgDl',
  );
  @override
  late final GeneratedColumn<double> valueMgDl = GeneratedColumn<double>(
    'value_mg_dl',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceNameMeta = const VerificationMeta(
    'sourceName',
  );
  @override
  late final GeneratedColumn<String> sourceName = GeneratedColumn<String>(
    'source_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    check: () => source.equals(RecordSource.appleHealth),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _importedAtUtcMeta = const VerificationMeta(
    'importedAtUtc',
  );
  @override
  late final GeneratedColumn<int> importedAtUtc = GeneratedColumn<int>(
    'imported_at_utc',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    healthkitUuid,
    occurredAtUtc,
    utcOffsetMin,
    timeZone,
    localDate,
    valueMgDl,
    sourceName,
    source,
    importedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'glucose_readings';
  @override
  VerificationContext validateIntegrity(
    Insertable<GlucoseReading> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('healthkit_uuid')) {
      context.handle(
        _healthkitUuidMeta,
        healthkitUuid.isAcceptableOrUnknown(
          data['healthkit_uuid']!,
          _healthkitUuidMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_healthkitUuidMeta);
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
    if (data.containsKey('value_mg_dl')) {
      context.handle(
        _valueMgDlMeta,
        valueMgDl.isAcceptableOrUnknown(data['value_mg_dl']!, _valueMgDlMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMgDlMeta);
    }
    if (data.containsKey('source_name')) {
      context.handle(
        _sourceNameMeta,
        sourceName.isAcceptableOrUnknown(data['source_name']!, _sourceNameMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceNameMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    } else if (isInserting) {
      context.missing(_sourceMeta);
    }
    if (data.containsKey('imported_at_utc')) {
      context.handle(
        _importedAtUtcMeta,
        importedAtUtc.isAcceptableOrUnknown(
          data['imported_at_utc']!,
          _importedAtUtcMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_importedAtUtcMeta);
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GlucoseReading map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GlucoseReading(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      healthkitUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}healthkit_uuid'],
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
      valueMgDl: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}value_mg_dl'],
      )!,
      sourceName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_name'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      importedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}imported_at_utc'],
      )!,
    );
  }

  @override
  $GlucoseReadingsTable createAlias(String alias) {
    return $GlucoseReadingsTable(attachedDatabase, alias);
  }
}

class GlucoseReading extends DataClass implements Insertable<GlucoseReading> {
  /// UUID version 4.
  final String id;

  /// Apple Health's identifier of the reading. Being unique is what makes
  /// duplicates impossible (FR-15).
  final String healthkitUuid;

  /// When the reading was taken, in milliseconds since 1970-01-01 00:00 UTC.
  final int occurredAtUtc;
  final int utcOffsetMin;
  final String timeZone;

  /// The calendar day the reading belongs to, `YYYY-MM-DD`.
  final String localDate;
  final double valueMgDl;

  /// The app or device that wrote the reading to Apple Health.
  final String sourceName;
  final String source;
  final int importedAtUtc;
  const GlucoseReading({
    required this.id,
    required this.healthkitUuid,
    required this.occurredAtUtc,
    required this.utcOffsetMin,
    required this.timeZone,
    required this.localDate,
    required this.valueMgDl,
    required this.sourceName,
    required this.source,
    required this.importedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['healthkit_uuid'] = Variable<String>(healthkitUuid);
    map['occurred_at_utc'] = Variable<int>(occurredAtUtc);
    map['utc_offset_min'] = Variable<int>(utcOffsetMin);
    map['time_zone'] = Variable<String>(timeZone);
    map['local_date'] = Variable<String>(localDate);
    map['value_mg_dl'] = Variable<double>(valueMgDl);
    map['source_name'] = Variable<String>(sourceName);
    map['source'] = Variable<String>(source);
    map['imported_at_utc'] = Variable<int>(importedAtUtc);
    return map;
  }

  GlucoseReadingsCompanion toCompanion(bool nullToAbsent) {
    return GlucoseReadingsCompanion(
      id: Value(id),
      healthkitUuid: Value(healthkitUuid),
      occurredAtUtc: Value(occurredAtUtc),
      utcOffsetMin: Value(utcOffsetMin),
      timeZone: Value(timeZone),
      localDate: Value(localDate),
      valueMgDl: Value(valueMgDl),
      sourceName: Value(sourceName),
      source: Value(source),
      importedAtUtc: Value(importedAtUtc),
    );
  }

  factory GlucoseReading.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GlucoseReading(
      id: serializer.fromJson<String>(json['id']),
      healthkitUuid: serializer.fromJson<String>(json['healthkitUuid']),
      occurredAtUtc: serializer.fromJson<int>(json['occurredAtUtc']),
      utcOffsetMin: serializer.fromJson<int>(json['utcOffsetMin']),
      timeZone: serializer.fromJson<String>(json['timeZone']),
      localDate: serializer.fromJson<String>(json['localDate']),
      valueMgDl: serializer.fromJson<double>(json['valueMgDl']),
      sourceName: serializer.fromJson<String>(json['sourceName']),
      source: serializer.fromJson<String>(json['source']),
      importedAtUtc: serializer.fromJson<int>(json['importedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'healthkitUuid': serializer.toJson<String>(healthkitUuid),
      'occurredAtUtc': serializer.toJson<int>(occurredAtUtc),
      'utcOffsetMin': serializer.toJson<int>(utcOffsetMin),
      'timeZone': serializer.toJson<String>(timeZone),
      'localDate': serializer.toJson<String>(localDate),
      'valueMgDl': serializer.toJson<double>(valueMgDl),
      'sourceName': serializer.toJson<String>(sourceName),
      'source': serializer.toJson<String>(source),
      'importedAtUtc': serializer.toJson<int>(importedAtUtc),
    };
  }

  GlucoseReading copyWith({
    String? id,
    String? healthkitUuid,
    int? occurredAtUtc,
    int? utcOffsetMin,
    String? timeZone,
    String? localDate,
    double? valueMgDl,
    String? sourceName,
    String? source,
    int? importedAtUtc,
  }) => GlucoseReading(
    id: id ?? this.id,
    healthkitUuid: healthkitUuid ?? this.healthkitUuid,
    occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
    utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
    timeZone: timeZone ?? this.timeZone,
    localDate: localDate ?? this.localDate,
    valueMgDl: valueMgDl ?? this.valueMgDl,
    sourceName: sourceName ?? this.sourceName,
    source: source ?? this.source,
    importedAtUtc: importedAtUtc ?? this.importedAtUtc,
  );
  GlucoseReading copyWithCompanion(GlucoseReadingsCompanion data) {
    return GlucoseReading(
      id: data.id.present ? data.id.value : this.id,
      healthkitUuid: data.healthkitUuid.present
          ? data.healthkitUuid.value
          : this.healthkitUuid,
      occurredAtUtc: data.occurredAtUtc.present
          ? data.occurredAtUtc.value
          : this.occurredAtUtc,
      utcOffsetMin: data.utcOffsetMin.present
          ? data.utcOffsetMin.value
          : this.utcOffsetMin,
      timeZone: data.timeZone.present ? data.timeZone.value : this.timeZone,
      localDate: data.localDate.present ? data.localDate.value : this.localDate,
      valueMgDl: data.valueMgDl.present ? data.valueMgDl.value : this.valueMgDl,
      sourceName: data.sourceName.present
          ? data.sourceName.value
          : this.sourceName,
      source: data.source.present ? data.source.value : this.source,
      importedAtUtc: data.importedAtUtc.present
          ? data.importedAtUtc.value
          : this.importedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GlucoseReading(')
          ..write('id: $id, ')
          ..write('healthkitUuid: $healthkitUuid, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('valueMgDl: $valueMgDl, ')
          ..write('sourceName: $sourceName, ')
          ..write('source: $source, ')
          ..write('importedAtUtc: $importedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    healthkitUuid,
    occurredAtUtc,
    utcOffsetMin,
    timeZone,
    localDate,
    valueMgDl,
    sourceName,
    source,
    importedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GlucoseReading &&
          other.id == this.id &&
          other.healthkitUuid == this.healthkitUuid &&
          other.occurredAtUtc == this.occurredAtUtc &&
          other.utcOffsetMin == this.utcOffsetMin &&
          other.timeZone == this.timeZone &&
          other.localDate == this.localDate &&
          other.valueMgDl == this.valueMgDl &&
          other.sourceName == this.sourceName &&
          other.source == this.source &&
          other.importedAtUtc == this.importedAtUtc);
}

class GlucoseReadingsCompanion extends UpdateCompanion<GlucoseReading> {
  final Value<String> id;
  final Value<String> healthkitUuid;
  final Value<int> occurredAtUtc;
  final Value<int> utcOffsetMin;
  final Value<String> timeZone;
  final Value<String> localDate;
  final Value<double> valueMgDl;
  final Value<String> sourceName;
  final Value<String> source;
  final Value<int> importedAtUtc;
  final Value<int> rowid;
  const GlucoseReadingsCompanion({
    this.id = const Value.absent(),
    this.healthkitUuid = const Value.absent(),
    this.occurredAtUtc = const Value.absent(),
    this.utcOffsetMin = const Value.absent(),
    this.timeZone = const Value.absent(),
    this.localDate = const Value.absent(),
    this.valueMgDl = const Value.absent(),
    this.sourceName = const Value.absent(),
    this.source = const Value.absent(),
    this.importedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  GlucoseReadingsCompanion.insert({
    required String id,
    required String healthkitUuid,
    required int occurredAtUtc,
    required int utcOffsetMin,
    required String timeZone,
    required String localDate,
    required double valueMgDl,
    required String sourceName,
    required String source,
    required int importedAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       healthkitUuid = Value(healthkitUuid),
       occurredAtUtc = Value(occurredAtUtc),
       utcOffsetMin = Value(utcOffsetMin),
       timeZone = Value(timeZone),
       localDate = Value(localDate),
       valueMgDl = Value(valueMgDl),
       sourceName = Value(sourceName),
       source = Value(source),
       importedAtUtc = Value(importedAtUtc);
  static Insertable<GlucoseReading> custom({
    Expression<String>? id,
    Expression<String>? healthkitUuid,
    Expression<int>? occurredAtUtc,
    Expression<int>? utcOffsetMin,
    Expression<String>? timeZone,
    Expression<String>? localDate,
    Expression<double>? valueMgDl,
    Expression<String>? sourceName,
    Expression<String>? source,
    Expression<int>? importedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (healthkitUuid != null) 'healthkit_uuid': healthkitUuid,
      if (occurredAtUtc != null) 'occurred_at_utc': occurredAtUtc,
      if (utcOffsetMin != null) 'utc_offset_min': utcOffsetMin,
      if (timeZone != null) 'time_zone': timeZone,
      if (localDate != null) 'local_date': localDate,
      if (valueMgDl != null) 'value_mg_dl': valueMgDl,
      if (sourceName != null) 'source_name': sourceName,
      if (source != null) 'source': source,
      if (importedAtUtc != null) 'imported_at_utc': importedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  GlucoseReadingsCompanion copyWith({
    Value<String>? id,
    Value<String>? healthkitUuid,
    Value<int>? occurredAtUtc,
    Value<int>? utcOffsetMin,
    Value<String>? timeZone,
    Value<String>? localDate,
    Value<double>? valueMgDl,
    Value<String>? sourceName,
    Value<String>? source,
    Value<int>? importedAtUtc,
    Value<int>? rowid,
  }) {
    return GlucoseReadingsCompanion(
      id: id ?? this.id,
      healthkitUuid: healthkitUuid ?? this.healthkitUuid,
      occurredAtUtc: occurredAtUtc ?? this.occurredAtUtc,
      utcOffsetMin: utcOffsetMin ?? this.utcOffsetMin,
      timeZone: timeZone ?? this.timeZone,
      localDate: localDate ?? this.localDate,
      valueMgDl: valueMgDl ?? this.valueMgDl,
      sourceName: sourceName ?? this.sourceName,
      source: source ?? this.source,
      importedAtUtc: importedAtUtc ?? this.importedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (healthkitUuid.present) {
      map['healthkit_uuid'] = Variable<String>(healthkitUuid.value);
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
    if (valueMgDl.present) {
      map['value_mg_dl'] = Variable<double>(valueMgDl.value);
    }
    if (sourceName.present) {
      map['source_name'] = Variable<String>(sourceName.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (importedAtUtc.present) {
      map['imported_at_utc'] = Variable<int>(importedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GlucoseReadingsCompanion(')
          ..write('id: $id, ')
          ..write('healthkitUuid: $healthkitUuid, ')
          ..write('occurredAtUtc: $occurredAtUtc, ')
          ..write('utcOffsetMin: $utcOffsetMin, ')
          ..write('timeZone: $timeZone, ')
          ..write('localDate: $localDate, ')
          ..write('valueMgDl: $valueMgDl, ')
          ..write('sourceName: $sourceName, ')
          ..write('source: $source, ')
          ..write('importedAtUtc: $importedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $GlucoseSyncStateTable extends GlucoseSyncState
    with TableInfo<$GlucoseSyncStateTable, GlucoseSyncStateRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $GlucoseSyncStateTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<int> id = GeneratedColumn<int>(
    'id',
    aliasedName,
    false,
    check: () => id.equals(GlucoseSyncState.onlyRowId),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastAttemptAtUtcMeta = const VerificationMeta(
    'lastAttemptAtUtc',
  );
  @override
  late final GeneratedColumn<int> lastAttemptAtUtc = GeneratedColumn<int>(
    'last_attempt_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastSuccessAtUtcMeta = const VerificationMeta(
    'lastSuccessAtUtc',
  );
  @override
  late final GeneratedColumn<int> lastSuccessAtUtc = GeneratedColumn<int>(
    'last_success_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _newestReadingAtUtcMeta =
      const VerificationMeta('newestReadingAtUtc');
  @override
  late final GeneratedColumn<int> newestReadingAtUtc = GeneratedColumn<int>(
    'newest_reading_at_utc',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _lastErrorMeta = const VerificationMeta(
    'lastError',
  );
  @override
  late final GeneratedColumn<String> lastError = GeneratedColumn<String>(
    'last_error',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    lastAttemptAtUtc,
    lastSuccessAtUtc,
    newestReadingAtUtc,
    lastError,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'glucose_sync_state';
  @override
  VerificationContext validateIntegrity(
    Insertable<GlucoseSyncStateRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    }
    if (data.containsKey('last_attempt_at_utc')) {
      context.handle(
        _lastAttemptAtUtcMeta,
        lastAttemptAtUtc.isAcceptableOrUnknown(
          data['last_attempt_at_utc']!,
          _lastAttemptAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('last_success_at_utc')) {
      context.handle(
        _lastSuccessAtUtcMeta,
        lastSuccessAtUtc.isAcceptableOrUnknown(
          data['last_success_at_utc']!,
          _lastSuccessAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('newest_reading_at_utc')) {
      context.handle(
        _newestReadingAtUtcMeta,
        newestReadingAtUtc.isAcceptableOrUnknown(
          data['newest_reading_at_utc']!,
          _newestReadingAtUtcMeta,
        ),
      );
    }
    if (data.containsKey('last_error')) {
      context.handle(
        _lastErrorMeta,
        lastError.isAcceptableOrUnknown(data['last_error']!, _lastErrorMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  GlucoseSyncStateRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return GlucoseSyncStateRow(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}id'],
      )!,
      lastAttemptAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_attempt_at_utc'],
      ),
      lastSuccessAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}last_success_at_utc'],
      ),
      newestReadingAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}newest_reading_at_utc'],
      ),
      lastError: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}last_error'],
      ),
    );
  }

  @override
  $GlucoseSyncStateTable createAlias(String alias) {
    return $GlucoseSyncStateTable(attachedDatabase, alias);
  }
}

class GlucoseSyncStateRow extends DataClass
    implements Insertable<GlucoseSyncStateRow> {
  final int id;
  final int? lastAttemptAtUtc;
  final int? lastSuccessAtUtc;
  final int? newestReadingAtUtc;

  /// A technical note about the last failed update, empty after a good one.
  final String? lastError;
  const GlucoseSyncStateRow({
    required this.id,
    this.lastAttemptAtUtc,
    this.lastSuccessAtUtc,
    this.newestReadingAtUtc,
    this.lastError,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<int>(id);
    if (!nullToAbsent || lastAttemptAtUtc != null) {
      map['last_attempt_at_utc'] = Variable<int>(lastAttemptAtUtc);
    }
    if (!nullToAbsent || lastSuccessAtUtc != null) {
      map['last_success_at_utc'] = Variable<int>(lastSuccessAtUtc);
    }
    if (!nullToAbsent || newestReadingAtUtc != null) {
      map['newest_reading_at_utc'] = Variable<int>(newestReadingAtUtc);
    }
    if (!nullToAbsent || lastError != null) {
      map['last_error'] = Variable<String>(lastError);
    }
    return map;
  }

  GlucoseSyncStateCompanion toCompanion(bool nullToAbsent) {
    return GlucoseSyncStateCompanion(
      id: Value(id),
      lastAttemptAtUtc: lastAttemptAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastAttemptAtUtc),
      lastSuccessAtUtc: lastSuccessAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(lastSuccessAtUtc),
      newestReadingAtUtc: newestReadingAtUtc == null && nullToAbsent
          ? const Value.absent()
          : Value(newestReadingAtUtc),
      lastError: lastError == null && nullToAbsent
          ? const Value.absent()
          : Value(lastError),
    );
  }

  factory GlucoseSyncStateRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return GlucoseSyncStateRow(
      id: serializer.fromJson<int>(json['id']),
      lastAttemptAtUtc: serializer.fromJson<int?>(json['lastAttemptAtUtc']),
      lastSuccessAtUtc: serializer.fromJson<int?>(json['lastSuccessAtUtc']),
      newestReadingAtUtc: serializer.fromJson<int?>(json['newestReadingAtUtc']),
      lastError: serializer.fromJson<String?>(json['lastError']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<int>(id),
      'lastAttemptAtUtc': serializer.toJson<int?>(lastAttemptAtUtc),
      'lastSuccessAtUtc': serializer.toJson<int?>(lastSuccessAtUtc),
      'newestReadingAtUtc': serializer.toJson<int?>(newestReadingAtUtc),
      'lastError': serializer.toJson<String?>(lastError),
    };
  }

  GlucoseSyncStateRow copyWith({
    int? id,
    Value<int?> lastAttemptAtUtc = const Value.absent(),
    Value<int?> lastSuccessAtUtc = const Value.absent(),
    Value<int?> newestReadingAtUtc = const Value.absent(),
    Value<String?> lastError = const Value.absent(),
  }) => GlucoseSyncStateRow(
    id: id ?? this.id,
    lastAttemptAtUtc: lastAttemptAtUtc.present
        ? lastAttemptAtUtc.value
        : this.lastAttemptAtUtc,
    lastSuccessAtUtc: lastSuccessAtUtc.present
        ? lastSuccessAtUtc.value
        : this.lastSuccessAtUtc,
    newestReadingAtUtc: newestReadingAtUtc.present
        ? newestReadingAtUtc.value
        : this.newestReadingAtUtc,
    lastError: lastError.present ? lastError.value : this.lastError,
  );
  GlucoseSyncStateRow copyWithCompanion(GlucoseSyncStateCompanion data) {
    return GlucoseSyncStateRow(
      id: data.id.present ? data.id.value : this.id,
      lastAttemptAtUtc: data.lastAttemptAtUtc.present
          ? data.lastAttemptAtUtc.value
          : this.lastAttemptAtUtc,
      lastSuccessAtUtc: data.lastSuccessAtUtc.present
          ? data.lastSuccessAtUtc.value
          : this.lastSuccessAtUtc,
      newestReadingAtUtc: data.newestReadingAtUtc.present
          ? data.newestReadingAtUtc.value
          : this.newestReadingAtUtc,
      lastError: data.lastError.present ? data.lastError.value : this.lastError,
    );
  }

  @override
  String toString() {
    return (StringBuffer('GlucoseSyncStateRow(')
          ..write('id: $id, ')
          ..write('lastAttemptAtUtc: $lastAttemptAtUtc, ')
          ..write('lastSuccessAtUtc: $lastSuccessAtUtc, ')
          ..write('newestReadingAtUtc: $newestReadingAtUtc, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    lastAttemptAtUtc,
    lastSuccessAtUtc,
    newestReadingAtUtc,
    lastError,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is GlucoseSyncStateRow &&
          other.id == this.id &&
          other.lastAttemptAtUtc == this.lastAttemptAtUtc &&
          other.lastSuccessAtUtc == this.lastSuccessAtUtc &&
          other.newestReadingAtUtc == this.newestReadingAtUtc &&
          other.lastError == this.lastError);
}

class GlucoseSyncStateCompanion extends UpdateCompanion<GlucoseSyncStateRow> {
  final Value<int> id;
  final Value<int?> lastAttemptAtUtc;
  final Value<int?> lastSuccessAtUtc;
  final Value<int?> newestReadingAtUtc;
  final Value<String?> lastError;
  const GlucoseSyncStateCompanion({
    this.id = const Value.absent(),
    this.lastAttemptAtUtc = const Value.absent(),
    this.lastSuccessAtUtc = const Value.absent(),
    this.newestReadingAtUtc = const Value.absent(),
    this.lastError = const Value.absent(),
  });
  GlucoseSyncStateCompanion.insert({
    this.id = const Value.absent(),
    this.lastAttemptAtUtc = const Value.absent(),
    this.lastSuccessAtUtc = const Value.absent(),
    this.newestReadingAtUtc = const Value.absent(),
    this.lastError = const Value.absent(),
  });
  static Insertable<GlucoseSyncStateRow> custom({
    Expression<int>? id,
    Expression<int>? lastAttemptAtUtc,
    Expression<int>? lastSuccessAtUtc,
    Expression<int>? newestReadingAtUtc,
    Expression<String>? lastError,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (lastAttemptAtUtc != null) 'last_attempt_at_utc': lastAttemptAtUtc,
      if (lastSuccessAtUtc != null) 'last_success_at_utc': lastSuccessAtUtc,
      if (newestReadingAtUtc != null)
        'newest_reading_at_utc': newestReadingAtUtc,
      if (lastError != null) 'last_error': lastError,
    });
  }

  GlucoseSyncStateCompanion copyWith({
    Value<int>? id,
    Value<int?>? lastAttemptAtUtc,
    Value<int?>? lastSuccessAtUtc,
    Value<int?>? newestReadingAtUtc,
    Value<String?>? lastError,
  }) {
    return GlucoseSyncStateCompanion(
      id: id ?? this.id,
      lastAttemptAtUtc: lastAttemptAtUtc ?? this.lastAttemptAtUtc,
      lastSuccessAtUtc: lastSuccessAtUtc ?? this.lastSuccessAtUtc,
      newestReadingAtUtc: newestReadingAtUtc ?? this.newestReadingAtUtc,
      lastError: lastError ?? this.lastError,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<int>(id.value);
    }
    if (lastAttemptAtUtc.present) {
      map['last_attempt_at_utc'] = Variable<int>(lastAttemptAtUtc.value);
    }
    if (lastSuccessAtUtc.present) {
      map['last_success_at_utc'] = Variable<int>(lastSuccessAtUtc.value);
    }
    if (newestReadingAtUtc.present) {
      map['newest_reading_at_utc'] = Variable<int>(newestReadingAtUtc.value);
    }
    if (lastError.present) {
      map['last_error'] = Variable<String>(lastError.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('GlucoseSyncStateCompanion(')
          ..write('id: $id, ')
          ..write('lastAttemptAtUtc: $lastAttemptAtUtc, ')
          ..write('lastSuccessAtUtc: $lastSuccessAtUtc, ')
          ..write('newestReadingAtUtc: $newestReadingAtUtc, ')
          ..write('lastError: $lastError')
          ..write(')'))
        .toString();
  }
}

class $ReminderSettingsTable extends ReminderSettings
    with TableInfo<$ReminderSettingsTable, ReminderSettingsRow> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $ReminderSettingsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _kindMeta = const VerificationMeta('kind');
  @override
  late final GeneratedColumn<String> kind = GeneratedColumn<String>(
    'kind',
    aliasedName,
    false,
    check: () => kind.isIn(ReminderKind.all),
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _enabledMeta = const VerificationMeta(
    'enabled',
  );
  @override
  late final GeneratedColumn<bool> enabled = GeneratedColumn<bool>(
    'enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: true,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("enabled" IN (0, 1))',
    ),
  );
  static const VerificationMeta _intervalMinMeta = const VerificationMeta(
    'intervalMin',
  );
  @override
  late final GeneratedColumn<int> intervalMin = GeneratedColumn<int>(
    'interval_min',
    aliasedName,
    true,
    check: () => intervalMin.isIn(waterReminderIntervals),
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeFromMeta = const VerificationMeta(
    'activeFrom',
  );
  @override
  late final GeneratedColumn<String> activeFrom = GeneratedColumn<String>(
    'active_from',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _activeToMeta = const VerificationMeta(
    'activeTo',
  );
  @override
  late final GeneratedColumn<String> activeTo = GeneratedColumn<String>(
    'active_to',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fixedTimesMeta = const VerificationMeta(
    'fixedTimes',
  );
  @override
  late final GeneratedColumn<String> fixedTimes = GeneratedColumn<String>(
    'fixed_times',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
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
  @override
  List<GeneratedColumn> get $columns => [
    kind,
    enabled,
    intervalMin,
    activeFrom,
    activeTo,
    fixedTimes,
    updatedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'reminder_settings';
  @override
  VerificationContext validateIntegrity(
    Insertable<ReminderSettingsRow> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('kind')) {
      context.handle(
        _kindMeta,
        kind.isAcceptableOrUnknown(data['kind']!, _kindMeta),
      );
    } else if (isInserting) {
      context.missing(_kindMeta);
    }
    if (data.containsKey('enabled')) {
      context.handle(
        _enabledMeta,
        enabled.isAcceptableOrUnknown(data['enabled']!, _enabledMeta),
      );
    } else if (isInserting) {
      context.missing(_enabledMeta);
    }
    if (data.containsKey('interval_min')) {
      context.handle(
        _intervalMinMeta,
        intervalMin.isAcceptableOrUnknown(
          data['interval_min']!,
          _intervalMinMeta,
        ),
      );
    }
    if (data.containsKey('active_from')) {
      context.handle(
        _activeFromMeta,
        activeFrom.isAcceptableOrUnknown(data['active_from']!, _activeFromMeta),
      );
    }
    if (data.containsKey('active_to')) {
      context.handle(
        _activeToMeta,
        activeTo.isAcceptableOrUnknown(data['active_to']!, _activeToMeta),
      );
    }
    if (data.containsKey('fixed_times')) {
      context.handle(
        _fixedTimesMeta,
        fixedTimes.isAcceptableOrUnknown(data['fixed_times']!, _fixedTimesMeta),
      );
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {kind};
  @override
  ReminderSettingsRow map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return ReminderSettingsRow(
      kind: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}kind'],
      )!,
      enabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}enabled'],
      )!,
      intervalMin: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}interval_min'],
      ),
      activeFrom: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_from'],
      ),
      activeTo: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}active_to'],
      ),
      fixedTimes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fixed_times'],
      ),
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
    );
  }

  @override
  $ReminderSettingsTable createAlias(String alias) {
    return $ReminderSettingsTable(attachedDatabase, alias);
  }
}

class ReminderSettingsRow extends DataClass
    implements Insertable<ReminderSettingsRow> {
  final String kind;
  final bool enabled;

  /// Water only: minutes between two reminders.
  final int? intervalMin;

  /// Water only: the first and the last time of day a reminder may be at.
  final String? activeFrom;
  final String? activeTo;

  /// Meal only: a JSON list of 1 to 6 times of day, for example
  /// `["08:00","12:30"]`.
  final String? fixedTimes;
  final int updatedAtUtc;
  const ReminderSettingsRow({
    required this.kind,
    required this.enabled,
    this.intervalMin,
    this.activeFrom,
    this.activeTo,
    this.fixedTimes,
    required this.updatedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['kind'] = Variable<String>(kind);
    map['enabled'] = Variable<bool>(enabled);
    if (!nullToAbsent || intervalMin != null) {
      map['interval_min'] = Variable<int>(intervalMin);
    }
    if (!nullToAbsent || activeFrom != null) {
      map['active_from'] = Variable<String>(activeFrom);
    }
    if (!nullToAbsent || activeTo != null) {
      map['active_to'] = Variable<String>(activeTo);
    }
    if (!nullToAbsent || fixedTimes != null) {
      map['fixed_times'] = Variable<String>(fixedTimes);
    }
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    return map;
  }

  ReminderSettingsCompanion toCompanion(bool nullToAbsent) {
    return ReminderSettingsCompanion(
      kind: Value(kind),
      enabled: Value(enabled),
      intervalMin: intervalMin == null && nullToAbsent
          ? const Value.absent()
          : Value(intervalMin),
      activeFrom: activeFrom == null && nullToAbsent
          ? const Value.absent()
          : Value(activeFrom),
      activeTo: activeTo == null && nullToAbsent
          ? const Value.absent()
          : Value(activeTo),
      fixedTimes: fixedTimes == null && nullToAbsent
          ? const Value.absent()
          : Value(fixedTimes),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory ReminderSettingsRow.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return ReminderSettingsRow(
      kind: serializer.fromJson<String>(json['kind']),
      enabled: serializer.fromJson<bool>(json['enabled']),
      intervalMin: serializer.fromJson<int?>(json['intervalMin']),
      activeFrom: serializer.fromJson<String?>(json['activeFrom']),
      activeTo: serializer.fromJson<String?>(json['activeTo']),
      fixedTimes: serializer.fromJson<String?>(json['fixedTimes']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'kind': serializer.toJson<String>(kind),
      'enabled': serializer.toJson<bool>(enabled),
      'intervalMin': serializer.toJson<int?>(intervalMin),
      'activeFrom': serializer.toJson<String?>(activeFrom),
      'activeTo': serializer.toJson<String?>(activeTo),
      'fixedTimes': serializer.toJson<String?>(fixedTimes),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
    };
  }

  ReminderSettingsRow copyWith({
    String? kind,
    bool? enabled,
    Value<int?> intervalMin = const Value.absent(),
    Value<String?> activeFrom = const Value.absent(),
    Value<String?> activeTo = const Value.absent(),
    Value<String?> fixedTimes = const Value.absent(),
    int? updatedAtUtc,
  }) => ReminderSettingsRow(
    kind: kind ?? this.kind,
    enabled: enabled ?? this.enabled,
    intervalMin: intervalMin.present ? intervalMin.value : this.intervalMin,
    activeFrom: activeFrom.present ? activeFrom.value : this.activeFrom,
    activeTo: activeTo.present ? activeTo.value : this.activeTo,
    fixedTimes: fixedTimes.present ? fixedTimes.value : this.fixedTimes,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
  );
  ReminderSettingsRow copyWithCompanion(ReminderSettingsCompanion data) {
    return ReminderSettingsRow(
      kind: data.kind.present ? data.kind.value : this.kind,
      enabled: data.enabled.present ? data.enabled.value : this.enabled,
      intervalMin: data.intervalMin.present
          ? data.intervalMin.value
          : this.intervalMin,
      activeFrom: data.activeFrom.present
          ? data.activeFrom.value
          : this.activeFrom,
      activeTo: data.activeTo.present ? data.activeTo.value : this.activeTo,
      fixedTimes: data.fixedTimes.present
          ? data.fixedTimes.value
          : this.fixedTimes,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('ReminderSettingsRow(')
          ..write('kind: $kind, ')
          ..write('enabled: $enabled, ')
          ..write('intervalMin: $intervalMin, ')
          ..write('activeFrom: $activeFrom, ')
          ..write('activeTo: $activeTo, ')
          ..write('fixedTimes: $fixedTimes, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    kind,
    enabled,
    intervalMin,
    activeFrom,
    activeTo,
    fixedTimes,
    updatedAtUtc,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is ReminderSettingsRow &&
          other.kind == this.kind &&
          other.enabled == this.enabled &&
          other.intervalMin == this.intervalMin &&
          other.activeFrom == this.activeFrom &&
          other.activeTo == this.activeTo &&
          other.fixedTimes == this.fixedTimes &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class ReminderSettingsCompanion extends UpdateCompanion<ReminderSettingsRow> {
  final Value<String> kind;
  final Value<bool> enabled;
  final Value<int?> intervalMin;
  final Value<String?> activeFrom;
  final Value<String?> activeTo;
  final Value<String?> fixedTimes;
  final Value<int> updatedAtUtc;
  final Value<int> rowid;
  const ReminderSettingsCompanion({
    this.kind = const Value.absent(),
    this.enabled = const Value.absent(),
    this.intervalMin = const Value.absent(),
    this.activeFrom = const Value.absent(),
    this.activeTo = const Value.absent(),
    this.fixedTimes = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  ReminderSettingsCompanion.insert({
    required String kind,
    required bool enabled,
    this.intervalMin = const Value.absent(),
    this.activeFrom = const Value.absent(),
    this.activeTo = const Value.absent(),
    this.fixedTimes = const Value.absent(),
    required int updatedAtUtc,
    this.rowid = const Value.absent(),
  }) : kind = Value(kind),
       enabled = Value(enabled),
       updatedAtUtc = Value(updatedAtUtc);
  static Insertable<ReminderSettingsRow> custom({
    Expression<String>? kind,
    Expression<bool>? enabled,
    Expression<int>? intervalMin,
    Expression<String>? activeFrom,
    Expression<String>? activeTo,
    Expression<String>? fixedTimes,
    Expression<int>? updatedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (kind != null) 'kind': kind,
      if (enabled != null) 'enabled': enabled,
      if (intervalMin != null) 'interval_min': intervalMin,
      if (activeFrom != null) 'active_from': activeFrom,
      if (activeTo != null) 'active_to': activeTo,
      if (fixedTimes != null) 'fixed_times': fixedTimes,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  ReminderSettingsCompanion copyWith({
    Value<String>? kind,
    Value<bool>? enabled,
    Value<int?>? intervalMin,
    Value<String?>? activeFrom,
    Value<String?>? activeTo,
    Value<String?>? fixedTimes,
    Value<int>? updatedAtUtc,
    Value<int>? rowid,
  }) {
    return ReminderSettingsCompanion(
      kind: kind ?? this.kind,
      enabled: enabled ?? this.enabled,
      intervalMin: intervalMin ?? this.intervalMin,
      activeFrom: activeFrom ?? this.activeFrom,
      activeTo: activeTo ?? this.activeTo,
      fixedTimes: fixedTimes ?? this.fixedTimes,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (kind.present) {
      map['kind'] = Variable<String>(kind.value);
    }
    if (enabled.present) {
      map['enabled'] = Variable<bool>(enabled.value);
    }
    if (intervalMin.present) {
      map['interval_min'] = Variable<int>(intervalMin.value);
    }
    if (activeFrom.present) {
      map['active_from'] = Variable<String>(activeFrom.value);
    }
    if (activeTo.present) {
      map['active_to'] = Variable<String>(activeTo.value);
    }
    if (fixedTimes.present) {
      map['fixed_times'] = Variable<String>(fixedTimes.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('ReminderSettingsCompanion(')
          ..write('kind: $kind, ')
          ..write('enabled: $enabled, ')
          ..write('intervalMin: $intervalMin, ')
          ..write('activeFrom: $activeFrom, ')
          ..write('activeTo: $activeTo, ')
          ..write('fixedTimes: $fixedTimes, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $SavedSupplementsTable extends SavedSupplements
    with TableInfo<$SavedSupplementsTable, SavedSupplement> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $SavedSupplementsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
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
  static const VerificationMeta _defaultAmountMeta = const VerificationMeta(
    'defaultAmount',
  );
  @override
  late final GeneratedColumn<double> defaultAmount = GeneratedColumn<double>(
    'default_amount',
    aliasedName,
    true,
    check: () => ComparableExpr(defaultAmount).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _defaultUnitMeta = const VerificationMeta(
    'defaultUnit',
  );
  @override
  late final GeneratedColumn<String> defaultUnit = GeneratedColumn<String>(
    'default_unit',
    aliasedName,
    true,
    check: () => ComparableExpr(defaultUnit.length).isSmallerOrEqualValue(20),
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _fibreGMeta = const VerificationMeta('fibreG');
  @override
  late final GeneratedColumn<double> fibreG = GeneratedColumn<double>(
    'fibre_g',
    aliasedName,
    true,
    check: () => ComparableExpr(fibreG).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sodiumMgMeta = const VerificationMeta(
    'sodiumMg',
  );
  @override
  late final GeneratedColumn<double> sodiumMg = GeneratedColumn<double>(
    'sodium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(sodiumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _potassiumMgMeta = const VerificationMeta(
    'potassiumMg',
  );
  @override
  late final GeneratedColumn<double> potassiumMg = GeneratedColumn<double>(
    'potassium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(potassiumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _calciumMgMeta = const VerificationMeta(
    'calciumMg',
  );
  @override
  late final GeneratedColumn<double> calciumMg = GeneratedColumn<double>(
    'calcium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(calciumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _magnesiumMgMeta = const VerificationMeta(
    'magnesiumMg',
  );
  @override
  late final GeneratedColumn<double> magnesiumMg = GeneratedColumn<double>(
    'magnesium_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(magnesiumMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ironMgMeta = const VerificationMeta('ironMg');
  @override
  late final GeneratedColumn<double> ironMg = GeneratedColumn<double>(
    'iron_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(ironMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminAUgMeta = const VerificationMeta(
    'vitaminAUg',
  );
  @override
  late final GeneratedColumn<double> vitaminAUg = GeneratedColumn<double>(
    'vitamin_a_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminAUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminCMgMeta = const VerificationMeta(
    'vitaminCMg',
  );
  @override
  late final GeneratedColumn<double> vitaminCMg = GeneratedColumn<double>(
    'vitamin_c_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminCMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminDUgMeta = const VerificationMeta(
    'vitaminDUg',
  );
  @override
  late final GeneratedColumn<double> vitaminDUg = GeneratedColumn<double>(
    'vitamin_d_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminDUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminEMgMeta = const VerificationMeta(
    'vitaminEMg',
  );
  @override
  late final GeneratedColumn<double> vitaminEMg = GeneratedColumn<double>(
    'vitamin_e_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminEMg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminKUgMeta = const VerificationMeta(
    'vitaminKUg',
  );
  @override
  late final GeneratedColumn<double> vitaminKUg = GeneratedColumn<double>(
    'vitamin_k_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminKUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminB6MgMeta = const VerificationMeta(
    'vitaminB6Mg',
  );
  @override
  late final GeneratedColumn<double> vitaminB6Mg = GeneratedColumn<double>(
    'vitamin_b6_mg',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminB6Mg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _vitaminB12UgMeta = const VerificationMeta(
    'vitaminB12Ug',
  );
  @override
  late final GeneratedColumn<double> vitaminB12Ug = GeneratedColumn<double>(
    'vitamin_b12_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(vitaminB12Ug).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _folateUgMeta = const VerificationMeta(
    'folateUg',
  );
  @override
  late final GeneratedColumn<double> folateUg = GeneratedColumn<double>(
    'folate_ug',
    aliasedName,
    true,
    check: () => ComparableExpr(folateUg).isBiggerOrEqualValue(0),
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyCheckMeta = const VerificationMeta(
    'dailyCheck',
  );
  @override
  late final GeneratedColumn<bool> dailyCheck = GeneratedColumn<bool>(
    'daily_check',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("daily_check" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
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
  @override
  List<GeneratedColumn> get $columns => [
    id,
    name,
    defaultAmount,
    defaultUnit,
    fibreG,
    sodiumMg,
    potassiumMg,
    calciumMg,
    magnesiumMg,
    ironMg,
    vitaminAUg,
    vitaminCMg,
    vitaminDUg,
    vitaminEMg,
    vitaminKUg,
    vitaminB6Mg,
    vitaminB12Ug,
    folateUg,
    dailyCheck,
    createdAtUtc,
    updatedAtUtc,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'saved_supplements';
  @override
  VerificationContext validateIntegrity(
    Insertable<SavedSupplement> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('default_amount')) {
      context.handle(
        _defaultAmountMeta,
        defaultAmount.isAcceptableOrUnknown(
          data['default_amount']!,
          _defaultAmountMeta,
        ),
      );
    }
    if (data.containsKey('default_unit')) {
      context.handle(
        _defaultUnitMeta,
        defaultUnit.isAcceptableOrUnknown(
          data['default_unit']!,
          _defaultUnitMeta,
        ),
      );
    }
    if (data.containsKey('fibre_g')) {
      context.handle(
        _fibreGMeta,
        fibreG.isAcceptableOrUnknown(data['fibre_g']!, _fibreGMeta),
      );
    }
    if (data.containsKey('sodium_mg')) {
      context.handle(
        _sodiumMgMeta,
        sodiumMg.isAcceptableOrUnknown(data['sodium_mg']!, _sodiumMgMeta),
      );
    }
    if (data.containsKey('potassium_mg')) {
      context.handle(
        _potassiumMgMeta,
        potassiumMg.isAcceptableOrUnknown(
          data['potassium_mg']!,
          _potassiumMgMeta,
        ),
      );
    }
    if (data.containsKey('calcium_mg')) {
      context.handle(
        _calciumMgMeta,
        calciumMg.isAcceptableOrUnknown(data['calcium_mg']!, _calciumMgMeta),
      );
    }
    if (data.containsKey('magnesium_mg')) {
      context.handle(
        _magnesiumMgMeta,
        magnesiumMg.isAcceptableOrUnknown(
          data['magnesium_mg']!,
          _magnesiumMgMeta,
        ),
      );
    }
    if (data.containsKey('iron_mg')) {
      context.handle(
        _ironMgMeta,
        ironMg.isAcceptableOrUnknown(data['iron_mg']!, _ironMgMeta),
      );
    }
    if (data.containsKey('vitamin_a_ug')) {
      context.handle(
        _vitaminAUgMeta,
        vitaminAUg.isAcceptableOrUnknown(
          data['vitamin_a_ug']!,
          _vitaminAUgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_c_mg')) {
      context.handle(
        _vitaminCMgMeta,
        vitaminCMg.isAcceptableOrUnknown(
          data['vitamin_c_mg']!,
          _vitaminCMgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_d_ug')) {
      context.handle(
        _vitaminDUgMeta,
        vitaminDUg.isAcceptableOrUnknown(
          data['vitamin_d_ug']!,
          _vitaminDUgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_e_mg')) {
      context.handle(
        _vitaminEMgMeta,
        vitaminEMg.isAcceptableOrUnknown(
          data['vitamin_e_mg']!,
          _vitaminEMgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_k_ug')) {
      context.handle(
        _vitaminKUgMeta,
        vitaminKUg.isAcceptableOrUnknown(
          data['vitamin_k_ug']!,
          _vitaminKUgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_b6_mg')) {
      context.handle(
        _vitaminB6MgMeta,
        vitaminB6Mg.isAcceptableOrUnknown(
          data['vitamin_b6_mg']!,
          _vitaminB6MgMeta,
        ),
      );
    }
    if (data.containsKey('vitamin_b12_ug')) {
      context.handle(
        _vitaminB12UgMeta,
        vitaminB12Ug.isAcceptableOrUnknown(
          data['vitamin_b12_ug']!,
          _vitaminB12UgMeta,
        ),
      );
    }
    if (data.containsKey('folate_ug')) {
      context.handle(
        _folateUgMeta,
        folateUg.isAcceptableOrUnknown(data['folate_ug']!, _folateUgMeta),
      );
    }
    if (data.containsKey('daily_check')) {
      context.handle(
        _dailyCheckMeta,
        dailyCheck.isAcceptableOrUnknown(data['daily_check']!, _dailyCheckMeta),
      );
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
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  SavedSupplement map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return SavedSupplement(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      defaultAmount: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}default_amount'],
      ),
      defaultUnit: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}default_unit'],
      ),
      fibreG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fibre_g'],
      ),
      sodiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}sodium_mg'],
      ),
      potassiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}potassium_mg'],
      ),
      calciumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calcium_mg'],
      ),
      magnesiumMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}magnesium_mg'],
      ),
      ironMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}iron_mg'],
      ),
      vitaminAUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_a_ug'],
      ),
      vitaminCMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_c_mg'],
      ),
      vitaminDUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_d_ug'],
      ),
      vitaminEMg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_e_mg'],
      ),
      vitaminKUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_k_ug'],
      ),
      vitaminB6Mg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_b6_mg'],
      ),
      vitaminB12Ug: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}vitamin_b12_ug'],
      ),
      folateUg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}folate_ug'],
      ),
      dailyCheck: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}daily_check'],
      )!,
      createdAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}created_at_utc'],
      )!,
      updatedAtUtc: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}updated_at_utc'],
      )!,
    );
  }

  @override
  $SavedSupplementsTable createAlias(String alias) {
    return $SavedSupplementsTable(attachedDatabase, alias);
  }
}

class SavedSupplement extends DataClass implements Insertable<SavedSupplement> {
  /// UUID version 4.
  final String id;
  final String name;

  /// The usual amount: for the starter list 1, or nothing (creatine).
  final double? defaultAmount;
  final String? defaultUnit;
  final double? fibreG;
  final double? sodiumMg;
  final double? potassiumMg;
  final double? calciumMg;
  final double? magnesiumMg;
  final double? ironMg;
  final double? vitaminAUg;
  final double? vitaminCMg;
  final double? vitaminDUg;
  final double? vitaminEMg;
  final double? vitaminKUg;
  final double? vitaminB6Mg;
  final double? vitaminB12Ug;
  final double? folateUg;

  /// Whether today's dashboard shows this entry with a tick box (DESIGN §8.5):
  /// for something taken once a day, such as creatine. Ticking it logs an
  /// ordinary supplement record. Added in version 12.
  final bool dailyCheck;
  final int createdAtUtc;
  final int updatedAtUtc;
  const SavedSupplement({
    required this.id,
    required this.name,
    this.defaultAmount,
    this.defaultUnit,
    this.fibreG,
    this.sodiumMg,
    this.potassiumMg,
    this.calciumMg,
    this.magnesiumMg,
    this.ironMg,
    this.vitaminAUg,
    this.vitaminCMg,
    this.vitaminDUg,
    this.vitaminEMg,
    this.vitaminKUg,
    this.vitaminB6Mg,
    this.vitaminB12Ug,
    this.folateUg,
    required this.dailyCheck,
    required this.createdAtUtc,
    required this.updatedAtUtc,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || defaultAmount != null) {
      map['default_amount'] = Variable<double>(defaultAmount);
    }
    if (!nullToAbsent || defaultUnit != null) {
      map['default_unit'] = Variable<String>(defaultUnit);
    }
    if (!nullToAbsent || fibreG != null) {
      map['fibre_g'] = Variable<double>(fibreG);
    }
    if (!nullToAbsent || sodiumMg != null) {
      map['sodium_mg'] = Variable<double>(sodiumMg);
    }
    if (!nullToAbsent || potassiumMg != null) {
      map['potassium_mg'] = Variable<double>(potassiumMg);
    }
    if (!nullToAbsent || calciumMg != null) {
      map['calcium_mg'] = Variable<double>(calciumMg);
    }
    if (!nullToAbsent || magnesiumMg != null) {
      map['magnesium_mg'] = Variable<double>(magnesiumMg);
    }
    if (!nullToAbsent || ironMg != null) {
      map['iron_mg'] = Variable<double>(ironMg);
    }
    if (!nullToAbsent || vitaminAUg != null) {
      map['vitamin_a_ug'] = Variable<double>(vitaminAUg);
    }
    if (!nullToAbsent || vitaminCMg != null) {
      map['vitamin_c_mg'] = Variable<double>(vitaminCMg);
    }
    if (!nullToAbsent || vitaminDUg != null) {
      map['vitamin_d_ug'] = Variable<double>(vitaminDUg);
    }
    if (!nullToAbsent || vitaminEMg != null) {
      map['vitamin_e_mg'] = Variable<double>(vitaminEMg);
    }
    if (!nullToAbsent || vitaminKUg != null) {
      map['vitamin_k_ug'] = Variable<double>(vitaminKUg);
    }
    if (!nullToAbsent || vitaminB6Mg != null) {
      map['vitamin_b6_mg'] = Variable<double>(vitaminB6Mg);
    }
    if (!nullToAbsent || vitaminB12Ug != null) {
      map['vitamin_b12_ug'] = Variable<double>(vitaminB12Ug);
    }
    if (!nullToAbsent || folateUg != null) {
      map['folate_ug'] = Variable<double>(folateUg);
    }
    map['daily_check'] = Variable<bool>(dailyCheck);
    map['created_at_utc'] = Variable<int>(createdAtUtc);
    map['updated_at_utc'] = Variable<int>(updatedAtUtc);
    return map;
  }

  SavedSupplementsCompanion toCompanion(bool nullToAbsent) {
    return SavedSupplementsCompanion(
      id: Value(id),
      name: Value(name),
      defaultAmount: defaultAmount == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultAmount),
      defaultUnit: defaultUnit == null && nullToAbsent
          ? const Value.absent()
          : Value(defaultUnit),
      fibreG: fibreG == null && nullToAbsent
          ? const Value.absent()
          : Value(fibreG),
      sodiumMg: sodiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(sodiumMg),
      potassiumMg: potassiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(potassiumMg),
      calciumMg: calciumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(calciumMg),
      magnesiumMg: magnesiumMg == null && nullToAbsent
          ? const Value.absent()
          : Value(magnesiumMg),
      ironMg: ironMg == null && nullToAbsent
          ? const Value.absent()
          : Value(ironMg),
      vitaminAUg: vitaminAUg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminAUg),
      vitaminCMg: vitaminCMg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminCMg),
      vitaminDUg: vitaminDUg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminDUg),
      vitaminEMg: vitaminEMg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminEMg),
      vitaminKUg: vitaminKUg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminKUg),
      vitaminB6Mg: vitaminB6Mg == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminB6Mg),
      vitaminB12Ug: vitaminB12Ug == null && nullToAbsent
          ? const Value.absent()
          : Value(vitaminB12Ug),
      folateUg: folateUg == null && nullToAbsent
          ? const Value.absent()
          : Value(folateUg),
      dailyCheck: Value(dailyCheck),
      createdAtUtc: Value(createdAtUtc),
      updatedAtUtc: Value(updatedAtUtc),
    );
  }

  factory SavedSupplement.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return SavedSupplement(
      id: serializer.fromJson<String>(json['id']),
      name: serializer.fromJson<String>(json['name']),
      defaultAmount: serializer.fromJson<double?>(json['defaultAmount']),
      defaultUnit: serializer.fromJson<String?>(json['defaultUnit']),
      fibreG: serializer.fromJson<double?>(json['fibreG']),
      sodiumMg: serializer.fromJson<double?>(json['sodiumMg']),
      potassiumMg: serializer.fromJson<double?>(json['potassiumMg']),
      calciumMg: serializer.fromJson<double?>(json['calciumMg']),
      magnesiumMg: serializer.fromJson<double?>(json['magnesiumMg']),
      ironMg: serializer.fromJson<double?>(json['ironMg']),
      vitaminAUg: serializer.fromJson<double?>(json['vitaminAUg']),
      vitaminCMg: serializer.fromJson<double?>(json['vitaminCMg']),
      vitaminDUg: serializer.fromJson<double?>(json['vitaminDUg']),
      vitaminEMg: serializer.fromJson<double?>(json['vitaminEMg']),
      vitaminKUg: serializer.fromJson<double?>(json['vitaminKUg']),
      vitaminB6Mg: serializer.fromJson<double?>(json['vitaminB6Mg']),
      vitaminB12Ug: serializer.fromJson<double?>(json['vitaminB12Ug']),
      folateUg: serializer.fromJson<double?>(json['folateUg']),
      dailyCheck: serializer.fromJson<bool>(json['dailyCheck']),
      createdAtUtc: serializer.fromJson<int>(json['createdAtUtc']),
      updatedAtUtc: serializer.fromJson<int>(json['updatedAtUtc']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'name': serializer.toJson<String>(name),
      'defaultAmount': serializer.toJson<double?>(defaultAmount),
      'defaultUnit': serializer.toJson<String?>(defaultUnit),
      'fibreG': serializer.toJson<double?>(fibreG),
      'sodiumMg': serializer.toJson<double?>(sodiumMg),
      'potassiumMg': serializer.toJson<double?>(potassiumMg),
      'calciumMg': serializer.toJson<double?>(calciumMg),
      'magnesiumMg': serializer.toJson<double?>(magnesiumMg),
      'ironMg': serializer.toJson<double?>(ironMg),
      'vitaminAUg': serializer.toJson<double?>(vitaminAUg),
      'vitaminCMg': serializer.toJson<double?>(vitaminCMg),
      'vitaminDUg': serializer.toJson<double?>(vitaminDUg),
      'vitaminEMg': serializer.toJson<double?>(vitaminEMg),
      'vitaminKUg': serializer.toJson<double?>(vitaminKUg),
      'vitaminB6Mg': serializer.toJson<double?>(vitaminB6Mg),
      'vitaminB12Ug': serializer.toJson<double?>(vitaminB12Ug),
      'folateUg': serializer.toJson<double?>(folateUg),
      'dailyCheck': serializer.toJson<bool>(dailyCheck),
      'createdAtUtc': serializer.toJson<int>(createdAtUtc),
      'updatedAtUtc': serializer.toJson<int>(updatedAtUtc),
    };
  }

  SavedSupplement copyWith({
    String? id,
    String? name,
    Value<double?> defaultAmount = const Value.absent(),
    Value<String?> defaultUnit = const Value.absent(),
    Value<double?> fibreG = const Value.absent(),
    Value<double?> sodiumMg = const Value.absent(),
    Value<double?> potassiumMg = const Value.absent(),
    Value<double?> calciumMg = const Value.absent(),
    Value<double?> magnesiumMg = const Value.absent(),
    Value<double?> ironMg = const Value.absent(),
    Value<double?> vitaminAUg = const Value.absent(),
    Value<double?> vitaminCMg = const Value.absent(),
    Value<double?> vitaminDUg = const Value.absent(),
    Value<double?> vitaminEMg = const Value.absent(),
    Value<double?> vitaminKUg = const Value.absent(),
    Value<double?> vitaminB6Mg = const Value.absent(),
    Value<double?> vitaminB12Ug = const Value.absent(),
    Value<double?> folateUg = const Value.absent(),
    bool? dailyCheck,
    int? createdAtUtc,
    int? updatedAtUtc,
  }) => SavedSupplement(
    id: id ?? this.id,
    name: name ?? this.name,
    defaultAmount: defaultAmount.present
        ? defaultAmount.value
        : this.defaultAmount,
    defaultUnit: defaultUnit.present ? defaultUnit.value : this.defaultUnit,
    fibreG: fibreG.present ? fibreG.value : this.fibreG,
    sodiumMg: sodiumMg.present ? sodiumMg.value : this.sodiumMg,
    potassiumMg: potassiumMg.present ? potassiumMg.value : this.potassiumMg,
    calciumMg: calciumMg.present ? calciumMg.value : this.calciumMg,
    magnesiumMg: magnesiumMg.present ? magnesiumMg.value : this.magnesiumMg,
    ironMg: ironMg.present ? ironMg.value : this.ironMg,
    vitaminAUg: vitaminAUg.present ? vitaminAUg.value : this.vitaminAUg,
    vitaminCMg: vitaminCMg.present ? vitaminCMg.value : this.vitaminCMg,
    vitaminDUg: vitaminDUg.present ? vitaminDUg.value : this.vitaminDUg,
    vitaminEMg: vitaminEMg.present ? vitaminEMg.value : this.vitaminEMg,
    vitaminKUg: vitaminKUg.present ? vitaminKUg.value : this.vitaminKUg,
    vitaminB6Mg: vitaminB6Mg.present ? vitaminB6Mg.value : this.vitaminB6Mg,
    vitaminB12Ug: vitaminB12Ug.present ? vitaminB12Ug.value : this.vitaminB12Ug,
    folateUg: folateUg.present ? folateUg.value : this.folateUg,
    dailyCheck: dailyCheck ?? this.dailyCheck,
    createdAtUtc: createdAtUtc ?? this.createdAtUtc,
    updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
  );
  SavedSupplement copyWithCompanion(SavedSupplementsCompanion data) {
    return SavedSupplement(
      id: data.id.present ? data.id.value : this.id,
      name: data.name.present ? data.name.value : this.name,
      defaultAmount: data.defaultAmount.present
          ? data.defaultAmount.value
          : this.defaultAmount,
      defaultUnit: data.defaultUnit.present
          ? data.defaultUnit.value
          : this.defaultUnit,
      fibreG: data.fibreG.present ? data.fibreG.value : this.fibreG,
      sodiumMg: data.sodiumMg.present ? data.sodiumMg.value : this.sodiumMg,
      potassiumMg: data.potassiumMg.present
          ? data.potassiumMg.value
          : this.potassiumMg,
      calciumMg: data.calciumMg.present ? data.calciumMg.value : this.calciumMg,
      magnesiumMg: data.magnesiumMg.present
          ? data.magnesiumMg.value
          : this.magnesiumMg,
      ironMg: data.ironMg.present ? data.ironMg.value : this.ironMg,
      vitaminAUg: data.vitaminAUg.present
          ? data.vitaminAUg.value
          : this.vitaminAUg,
      vitaminCMg: data.vitaminCMg.present
          ? data.vitaminCMg.value
          : this.vitaminCMg,
      vitaminDUg: data.vitaminDUg.present
          ? data.vitaminDUg.value
          : this.vitaminDUg,
      vitaminEMg: data.vitaminEMg.present
          ? data.vitaminEMg.value
          : this.vitaminEMg,
      vitaminKUg: data.vitaminKUg.present
          ? data.vitaminKUg.value
          : this.vitaminKUg,
      vitaminB6Mg: data.vitaminB6Mg.present
          ? data.vitaminB6Mg.value
          : this.vitaminB6Mg,
      vitaminB12Ug: data.vitaminB12Ug.present
          ? data.vitaminB12Ug.value
          : this.vitaminB12Ug,
      folateUg: data.folateUg.present ? data.folateUg.value : this.folateUg,
      dailyCheck: data.dailyCheck.present
          ? data.dailyCheck.value
          : this.dailyCheck,
      createdAtUtc: data.createdAtUtc.present
          ? data.createdAtUtc.value
          : this.createdAtUtc,
      updatedAtUtc: data.updatedAtUtc.present
          ? data.updatedAtUtc.value
          : this.updatedAtUtc,
    );
  }

  @override
  String toString() {
    return (StringBuffer('SavedSupplement(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('defaultAmount: $defaultAmount, ')
          ..write('defaultUnit: $defaultUnit, ')
          ..write('fibreG: $fibreG, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('calciumMg: $calciumMg, ')
          ..write('magnesiumMg: $magnesiumMg, ')
          ..write('ironMg: $ironMg, ')
          ..write('vitaminAUg: $vitaminAUg, ')
          ..write('vitaminCMg: $vitaminCMg, ')
          ..write('vitaminDUg: $vitaminDUg, ')
          ..write('vitaminEMg: $vitaminEMg, ')
          ..write('vitaminKUg: $vitaminKUg, ')
          ..write('vitaminB6Mg: $vitaminB6Mg, ')
          ..write('vitaminB12Ug: $vitaminB12Ug, ')
          ..write('folateUg: $folateUg, ')
          ..write('dailyCheck: $dailyCheck, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    name,
    defaultAmount,
    defaultUnit,
    fibreG,
    sodiumMg,
    potassiumMg,
    calciumMg,
    magnesiumMg,
    ironMg,
    vitaminAUg,
    vitaminCMg,
    vitaminDUg,
    vitaminEMg,
    vitaminKUg,
    vitaminB6Mg,
    vitaminB12Ug,
    folateUg,
    dailyCheck,
    createdAtUtc,
    updatedAtUtc,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is SavedSupplement &&
          other.id == this.id &&
          other.name == this.name &&
          other.defaultAmount == this.defaultAmount &&
          other.defaultUnit == this.defaultUnit &&
          other.fibreG == this.fibreG &&
          other.sodiumMg == this.sodiumMg &&
          other.potassiumMg == this.potassiumMg &&
          other.calciumMg == this.calciumMg &&
          other.magnesiumMg == this.magnesiumMg &&
          other.ironMg == this.ironMg &&
          other.vitaminAUg == this.vitaminAUg &&
          other.vitaminCMg == this.vitaminCMg &&
          other.vitaminDUg == this.vitaminDUg &&
          other.vitaminEMg == this.vitaminEMg &&
          other.vitaminKUg == this.vitaminKUg &&
          other.vitaminB6Mg == this.vitaminB6Mg &&
          other.vitaminB12Ug == this.vitaminB12Ug &&
          other.folateUg == this.folateUg &&
          other.dailyCheck == this.dailyCheck &&
          other.createdAtUtc == this.createdAtUtc &&
          other.updatedAtUtc == this.updatedAtUtc);
}

class SavedSupplementsCompanion extends UpdateCompanion<SavedSupplement> {
  final Value<String> id;
  final Value<String> name;
  final Value<double?> defaultAmount;
  final Value<String?> defaultUnit;
  final Value<double?> fibreG;
  final Value<double?> sodiumMg;
  final Value<double?> potassiumMg;
  final Value<double?> calciumMg;
  final Value<double?> magnesiumMg;
  final Value<double?> ironMg;
  final Value<double?> vitaminAUg;
  final Value<double?> vitaminCMg;
  final Value<double?> vitaminDUg;
  final Value<double?> vitaminEMg;
  final Value<double?> vitaminKUg;
  final Value<double?> vitaminB6Mg;
  final Value<double?> vitaminB12Ug;
  final Value<double?> folateUg;
  final Value<bool> dailyCheck;
  final Value<int> createdAtUtc;
  final Value<int> updatedAtUtc;
  final Value<int> rowid;
  const SavedSupplementsCompanion({
    this.id = const Value.absent(),
    this.name = const Value.absent(),
    this.defaultAmount = const Value.absent(),
    this.defaultUnit = const Value.absent(),
    this.fibreG = const Value.absent(),
    this.sodiumMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.calciumMg = const Value.absent(),
    this.magnesiumMg = const Value.absent(),
    this.ironMg = const Value.absent(),
    this.vitaminAUg = const Value.absent(),
    this.vitaminCMg = const Value.absent(),
    this.vitaminDUg = const Value.absent(),
    this.vitaminEMg = const Value.absent(),
    this.vitaminKUg = const Value.absent(),
    this.vitaminB6Mg = const Value.absent(),
    this.vitaminB12Ug = const Value.absent(),
    this.folateUg = const Value.absent(),
    this.dailyCheck = const Value.absent(),
    this.createdAtUtc = const Value.absent(),
    this.updatedAtUtc = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  SavedSupplementsCompanion.insert({
    required String id,
    required String name,
    this.defaultAmount = const Value.absent(),
    this.defaultUnit = const Value.absent(),
    this.fibreG = const Value.absent(),
    this.sodiumMg = const Value.absent(),
    this.potassiumMg = const Value.absent(),
    this.calciumMg = const Value.absent(),
    this.magnesiumMg = const Value.absent(),
    this.ironMg = const Value.absent(),
    this.vitaminAUg = const Value.absent(),
    this.vitaminCMg = const Value.absent(),
    this.vitaminDUg = const Value.absent(),
    this.vitaminEMg = const Value.absent(),
    this.vitaminKUg = const Value.absent(),
    this.vitaminB6Mg = const Value.absent(),
    this.vitaminB12Ug = const Value.absent(),
    this.folateUg = const Value.absent(),
    this.dailyCheck = const Value.absent(),
    required int createdAtUtc,
    required int updatedAtUtc,
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       createdAtUtc = Value(createdAtUtc),
       updatedAtUtc = Value(updatedAtUtc);
  static Insertable<SavedSupplement> custom({
    Expression<String>? id,
    Expression<String>? name,
    Expression<double>? defaultAmount,
    Expression<String>? defaultUnit,
    Expression<double>? fibreG,
    Expression<double>? sodiumMg,
    Expression<double>? potassiumMg,
    Expression<double>? calciumMg,
    Expression<double>? magnesiumMg,
    Expression<double>? ironMg,
    Expression<double>? vitaminAUg,
    Expression<double>? vitaminCMg,
    Expression<double>? vitaminDUg,
    Expression<double>? vitaminEMg,
    Expression<double>? vitaminKUg,
    Expression<double>? vitaminB6Mg,
    Expression<double>? vitaminB12Ug,
    Expression<double>? folateUg,
    Expression<bool>? dailyCheck,
    Expression<int>? createdAtUtc,
    Expression<int>? updatedAtUtc,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (name != null) 'name': name,
      if (defaultAmount != null) 'default_amount': defaultAmount,
      if (defaultUnit != null) 'default_unit': defaultUnit,
      if (fibreG != null) 'fibre_g': fibreG,
      if (sodiumMg != null) 'sodium_mg': sodiumMg,
      if (potassiumMg != null) 'potassium_mg': potassiumMg,
      if (calciumMg != null) 'calcium_mg': calciumMg,
      if (magnesiumMg != null) 'magnesium_mg': magnesiumMg,
      if (ironMg != null) 'iron_mg': ironMg,
      if (vitaminAUg != null) 'vitamin_a_ug': vitaminAUg,
      if (vitaminCMg != null) 'vitamin_c_mg': vitaminCMg,
      if (vitaminDUg != null) 'vitamin_d_ug': vitaminDUg,
      if (vitaminEMg != null) 'vitamin_e_mg': vitaminEMg,
      if (vitaminKUg != null) 'vitamin_k_ug': vitaminKUg,
      if (vitaminB6Mg != null) 'vitamin_b6_mg': vitaminB6Mg,
      if (vitaminB12Ug != null) 'vitamin_b12_ug': vitaminB12Ug,
      if (folateUg != null) 'folate_ug': folateUg,
      if (dailyCheck != null) 'daily_check': dailyCheck,
      if (createdAtUtc != null) 'created_at_utc': createdAtUtc,
      if (updatedAtUtc != null) 'updated_at_utc': updatedAtUtc,
      if (rowid != null) 'rowid': rowid,
    });
  }

  SavedSupplementsCompanion copyWith({
    Value<String>? id,
    Value<String>? name,
    Value<double?>? defaultAmount,
    Value<String?>? defaultUnit,
    Value<double?>? fibreG,
    Value<double?>? sodiumMg,
    Value<double?>? potassiumMg,
    Value<double?>? calciumMg,
    Value<double?>? magnesiumMg,
    Value<double?>? ironMg,
    Value<double?>? vitaminAUg,
    Value<double?>? vitaminCMg,
    Value<double?>? vitaminDUg,
    Value<double?>? vitaminEMg,
    Value<double?>? vitaminKUg,
    Value<double?>? vitaminB6Mg,
    Value<double?>? vitaminB12Ug,
    Value<double?>? folateUg,
    Value<bool>? dailyCheck,
    Value<int>? createdAtUtc,
    Value<int>? updatedAtUtc,
    Value<int>? rowid,
  }) {
    return SavedSupplementsCompanion(
      id: id ?? this.id,
      name: name ?? this.name,
      defaultAmount: defaultAmount ?? this.defaultAmount,
      defaultUnit: defaultUnit ?? this.defaultUnit,
      fibreG: fibreG ?? this.fibreG,
      sodiumMg: sodiumMg ?? this.sodiumMg,
      potassiumMg: potassiumMg ?? this.potassiumMg,
      calciumMg: calciumMg ?? this.calciumMg,
      magnesiumMg: magnesiumMg ?? this.magnesiumMg,
      ironMg: ironMg ?? this.ironMg,
      vitaminAUg: vitaminAUg ?? this.vitaminAUg,
      vitaminCMg: vitaminCMg ?? this.vitaminCMg,
      vitaminDUg: vitaminDUg ?? this.vitaminDUg,
      vitaminEMg: vitaminEMg ?? this.vitaminEMg,
      vitaminKUg: vitaminKUg ?? this.vitaminKUg,
      vitaminB6Mg: vitaminB6Mg ?? this.vitaminB6Mg,
      vitaminB12Ug: vitaminB12Ug ?? this.vitaminB12Ug,
      folateUg: folateUg ?? this.folateUg,
      dailyCheck: dailyCheck ?? this.dailyCheck,
      createdAtUtc: createdAtUtc ?? this.createdAtUtc,
      updatedAtUtc: updatedAtUtc ?? this.updatedAtUtc,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (defaultAmount.present) {
      map['default_amount'] = Variable<double>(defaultAmount.value);
    }
    if (defaultUnit.present) {
      map['default_unit'] = Variable<String>(defaultUnit.value);
    }
    if (fibreG.present) {
      map['fibre_g'] = Variable<double>(fibreG.value);
    }
    if (sodiumMg.present) {
      map['sodium_mg'] = Variable<double>(sodiumMg.value);
    }
    if (potassiumMg.present) {
      map['potassium_mg'] = Variable<double>(potassiumMg.value);
    }
    if (calciumMg.present) {
      map['calcium_mg'] = Variable<double>(calciumMg.value);
    }
    if (magnesiumMg.present) {
      map['magnesium_mg'] = Variable<double>(magnesiumMg.value);
    }
    if (ironMg.present) {
      map['iron_mg'] = Variable<double>(ironMg.value);
    }
    if (vitaminAUg.present) {
      map['vitamin_a_ug'] = Variable<double>(vitaminAUg.value);
    }
    if (vitaminCMg.present) {
      map['vitamin_c_mg'] = Variable<double>(vitaminCMg.value);
    }
    if (vitaminDUg.present) {
      map['vitamin_d_ug'] = Variable<double>(vitaminDUg.value);
    }
    if (vitaminEMg.present) {
      map['vitamin_e_mg'] = Variable<double>(vitaminEMg.value);
    }
    if (vitaminKUg.present) {
      map['vitamin_k_ug'] = Variable<double>(vitaminKUg.value);
    }
    if (vitaminB6Mg.present) {
      map['vitamin_b6_mg'] = Variable<double>(vitaminB6Mg.value);
    }
    if (vitaminB12Ug.present) {
      map['vitamin_b12_ug'] = Variable<double>(vitaminB12Ug.value);
    }
    if (folateUg.present) {
      map['folate_ug'] = Variable<double>(folateUg.value);
    }
    if (dailyCheck.present) {
      map['daily_check'] = Variable<bool>(dailyCheck.value);
    }
    if (createdAtUtc.present) {
      map['created_at_utc'] = Variable<int>(createdAtUtc.value);
    }
    if (updatedAtUtc.present) {
      map['updated_at_utc'] = Variable<int>(updatedAtUtc.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('SavedSupplementsCompanion(')
          ..write('id: $id, ')
          ..write('name: $name, ')
          ..write('defaultAmount: $defaultAmount, ')
          ..write('defaultUnit: $defaultUnit, ')
          ..write('fibreG: $fibreG, ')
          ..write('sodiumMg: $sodiumMg, ')
          ..write('potassiumMg: $potassiumMg, ')
          ..write('calciumMg: $calciumMg, ')
          ..write('magnesiumMg: $magnesiumMg, ')
          ..write('ironMg: $ironMg, ')
          ..write('vitaminAUg: $vitaminAUg, ')
          ..write('vitaminCMg: $vitaminCMg, ')
          ..write('vitaminDUg: $vitaminDUg, ')
          ..write('vitaminEMg: $vitaminEMg, ')
          ..write('vitaminKUg: $vitaminKUg, ')
          ..write('vitaminB6Mg: $vitaminB6Mg, ')
          ..write('vitaminB12Ug: $vitaminB12Ug, ')
          ..write('folateUg: $folateUg, ')
          ..write('dailyCheck: $dailyCheck, ')
          ..write('createdAtUtc: $createdAtUtc, ')
          ..write('updatedAtUtc: $updatedAtUtc, ')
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
  late final $MealsTable meals = $MealsTable(this);
  late final $MealItemsTable mealItems = $MealItemsTable(this);
  late final $SavedMealsTable savedMeals = $SavedMealsTable(this);
  late final $SavedMealItemsTable savedMealItems = $SavedMealItemsTable(this);
  late final $NutritionTargetsTable nutritionTargets = $NutritionTargetsTable(
    this,
  );
  late final $WaterTargetsTable waterTargets = $WaterTargetsTable(this);
  late final $GlucoseReadingsTable glucoseReadings = $GlucoseReadingsTable(
    this,
  );
  late final $GlucoseSyncStateTable glucoseSyncState = $GlucoseSyncStateTable(
    this,
  );
  late final $ReminderSettingsTable reminderSettings = $ReminderSettingsTable(
    this,
  );
  late final $SavedSupplementsTable savedSupplements = $SavedSupplementsTable(
    this,
  );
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
  late final Index mealsLocalDate = Index(
    'meals_local_date',
    'CREATE INDEX meals_local_date ON meals (local_date)',
  );
  late final Index mealItemsMealId = Index(
    'meal_items_meal_id',
    'CREATE INDEX meal_items_meal_id ON meal_items (meal_id)',
  );
  late final Index savedMealItemsSavedMealId = Index(
    'saved_meal_items_saved_meal_id',
    'CREATE INDEX saved_meal_items_saved_meal_id ON saved_meal_items (saved_meal_id)',
  );
  late final Index glucoseReadingsLocalDate = Index(
    'glucose_readings_local_date',
    'CREATE INDEX glucose_readings_local_date ON glucose_readings (local_date)',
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
    meals,
    mealItems,
    savedMeals,
    savedMealItems,
    nutritionTargets,
    waterTargets,
    glucoseReadings,
    glucoseSyncState,
    reminderSettings,
    savedSupplements,
    waterIntakesLocalDate,
    insulinEventsLocalDate,
    exerciseSessionsLocalDate,
    sleepRecordsLocalDate,
    weightMeasurementsLocalDate,
    supplementIntakesLocalDate,
    mealsLocalDate,
    mealItemsMealId,
    savedMealItemsSavedMealId,
    glucoseReadingsLocalDate,
  ];
  @override
  StreamQueryUpdateRules get streamUpdateRules => const StreamQueryUpdateRules([
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'meals',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('meal_items', kind: UpdateKind.delete)],
    ),
    WritePropagation(
      on: TableUpdateQuery.onTableName(
        'saved_meals',
        limitUpdateKind: UpdateKind.delete,
      ),
      result: [TableUpdate('saved_meal_items', kind: UpdateKind.delete)],
    ),
  ]);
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
      Value<String?> dailyCheckTime,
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
      Value<String?> dailyCheckTime,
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

  ColumnFilters<String> get dailyCheckTime => $composableBuilder(
    column: $table.dailyCheckTime,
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

  ColumnOrderings<String> get dailyCheckTime => $composableBuilder(
    column: $table.dailyCheckTime,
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

  GeneratedColumn<String> get dailyCheckTime => $composableBuilder(
    column: $table.dailyCheckTime,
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
                Value<String?> dailyCheckTime = const Value.absent(),
              }) => AppSettingsCompanion(
                id: id,
                glucoseUnit: glucoseUnit,
                weightUnit: weightUnit,
                waterUnit: waterUnit,
                disclaimerAccepted: disclaimerAccepted,
                healthConnectAttempted: healthConnectAttempted,
                notificationsRequested: notificationsRequested,
                dailyCheckTime: dailyCheckTime,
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
                Value<String?> dailyCheckTime = const Value.absent(),
              }) => AppSettingsCompanion.insert(
                id: id,
                glucoseUnit: glucoseUnit,
                weightUnit: weightUnit,
                waterUnit: waterUnit,
                disclaimerAccepted: disclaimerAccepted,
                healthConnectAttempted: healthConnectAttempted,
                notificationsRequested: notificationsRequested,
                dailyCheckTime: dailyCheckTime,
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
      Value<double?> fibreG,
      Value<double?> sodiumMg,
      Value<double?> potassiumMg,
      Value<double?> calciumMg,
      Value<double?> magnesiumMg,
      Value<double?> ironMg,
      Value<double?> vitaminAUg,
      Value<double?> vitaminCMg,
      Value<double?> vitaminDUg,
      Value<double?> vitaminEMg,
      Value<double?> vitaminKUg,
      Value<double?> vitaminB6Mg,
      Value<double?> vitaminB12Ug,
      Value<double?> folateUg,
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
      Value<double?> fibreG,
      Value<double?> sodiumMg,
      Value<double?> potassiumMg,
      Value<double?> calciumMg,
      Value<double?> magnesiumMg,
      Value<double?> ironMg,
      Value<double?> vitaminAUg,
      Value<double?> vitaminCMg,
      Value<double?> vitaminDUg,
      Value<double?> vitaminEMg,
      Value<double?> vitaminKUg,
      Value<double?> vitaminB6Mg,
      Value<double?> vitaminB12Ug,
      Value<double?> folateUg,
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

  ColumnFilters<double> get fibreG => $composableBuilder(
    column: $table.fibreG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calciumMg => $composableBuilder(
    column: $table.calciumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ironMg => $composableBuilder(
    column: $table.ironMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminDUg => $composableBuilder(
    column: $table.vitaminDUg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminEMg => $composableBuilder(
    column: $table.vitaminEMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminKUg => $composableBuilder(
    column: $table.vitaminKUg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminB6Mg => $composableBuilder(
    column: $table.vitaminB6Mg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminB12Ug => $composableBuilder(
    column: $table.vitaminB12Ug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get folateUg => $composableBuilder(
    column: $table.folateUg,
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

  ColumnOrderings<double> get fibreG => $composableBuilder(
    column: $table.fibreG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calciumMg => $composableBuilder(
    column: $table.calciumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ironMg => $composableBuilder(
    column: $table.ironMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminDUg => $composableBuilder(
    column: $table.vitaminDUg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminEMg => $composableBuilder(
    column: $table.vitaminEMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminKUg => $composableBuilder(
    column: $table.vitaminKUg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminB6Mg => $composableBuilder(
    column: $table.vitaminB6Mg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminB12Ug => $composableBuilder(
    column: $table.vitaminB12Ug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get folateUg => $composableBuilder(
    column: $table.folateUg,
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

  GeneratedColumn<double> get fibreG =>
      $composableBuilder(column: $table.fibreG, builder: (column) => column);

  GeneratedColumn<double> get sodiumMg =>
      $composableBuilder(column: $table.sodiumMg, builder: (column) => column);

  GeneratedColumn<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get calciumMg =>
      $composableBuilder(column: $table.calciumMg, builder: (column) => column);

  GeneratedColumn<double> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ironMg =>
      $composableBuilder(column: $table.ironMg, builder: (column) => column);

  GeneratedColumn<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminDUg => $composableBuilder(
    column: $table.vitaminDUg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminEMg => $composableBuilder(
    column: $table.vitaminEMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminKUg => $composableBuilder(
    column: $table.vitaminKUg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminB6Mg => $composableBuilder(
    column: $table.vitaminB6Mg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminB12Ug => $composableBuilder(
    column: $table.vitaminB12Ug,
    builder: (column) => column,
  );

  GeneratedColumn<double> get folateUg =>
      $composableBuilder(column: $table.folateUg, builder: (column) => column);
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
                Value<double?> fibreG = const Value.absent(),
                Value<double?> sodiumMg = const Value.absent(),
                Value<double?> potassiumMg = const Value.absent(),
                Value<double?> calciumMg = const Value.absent(),
                Value<double?> magnesiumMg = const Value.absent(),
                Value<double?> ironMg = const Value.absent(),
                Value<double?> vitaminAUg = const Value.absent(),
                Value<double?> vitaminCMg = const Value.absent(),
                Value<double?> vitaminDUg = const Value.absent(),
                Value<double?> vitaminEMg = const Value.absent(),
                Value<double?> vitaminKUg = const Value.absent(),
                Value<double?> vitaminB6Mg = const Value.absent(),
                Value<double?> vitaminB12Ug = const Value.absent(),
                Value<double?> folateUg = const Value.absent(),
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
                fibreG: fibreG,
                sodiumMg: sodiumMg,
                potassiumMg: potassiumMg,
                calciumMg: calciumMg,
                magnesiumMg: magnesiumMg,
                ironMg: ironMg,
                vitaminAUg: vitaminAUg,
                vitaminCMg: vitaminCMg,
                vitaminDUg: vitaminDUg,
                vitaminEMg: vitaminEMg,
                vitaminKUg: vitaminKUg,
                vitaminB6Mg: vitaminB6Mg,
                vitaminB12Ug: vitaminB12Ug,
                folateUg: folateUg,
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
                Value<double?> fibreG = const Value.absent(),
                Value<double?> sodiumMg = const Value.absent(),
                Value<double?> potassiumMg = const Value.absent(),
                Value<double?> calciumMg = const Value.absent(),
                Value<double?> magnesiumMg = const Value.absent(),
                Value<double?> ironMg = const Value.absent(),
                Value<double?> vitaminAUg = const Value.absent(),
                Value<double?> vitaminCMg = const Value.absent(),
                Value<double?> vitaminDUg = const Value.absent(),
                Value<double?> vitaminEMg = const Value.absent(),
                Value<double?> vitaminKUg = const Value.absent(),
                Value<double?> vitaminB6Mg = const Value.absent(),
                Value<double?> vitaminB12Ug = const Value.absent(),
                Value<double?> folateUg = const Value.absent(),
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
                fibreG: fibreG,
                sodiumMg: sodiumMg,
                potassiumMg: potassiumMg,
                calciumMg: calciumMg,
                magnesiumMg: magnesiumMg,
                ironMg: ironMg,
                vitaminAUg: vitaminAUg,
                vitaminCMg: vitaminCMg,
                vitaminDUg: vitaminDUg,
                vitaminEMg: vitaminEMg,
                vitaminKUg: vitaminKUg,
                vitaminB6Mg: vitaminB6Mg,
                vitaminB12Ug: vitaminB12Ug,
                folateUg: folateUg,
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
typedef $$MealsTableCreateCompanionBuilder = MealsCompanion Function({
  required String id,
  required int occurredAtUtc,
  required int utcOffsetMin,
  required String timeZone,
  required String localDate,
  required int createdAtUtc,
  required int updatedAtUtc,
  required String source,
  Value<String?> notes,
  Value<String?> mealType,
  Value<String?> name,
  Value<int> rowid,
});
typedef $$MealsTableUpdateCompanionBuilder = MealsCompanion Function({
  Value<String> id,
  Value<int> occurredAtUtc,
  Value<int> utcOffsetMin,
  Value<String> timeZone,
  Value<String> localDate,
  Value<int> createdAtUtc,
  Value<int> updatedAtUtc,
  Value<String> source,
  Value<String?> notes,
  Value<String?> mealType,
  Value<String?> name,
  Value<int> rowid,
});

final class $$MealsTableReferences
    extends BaseReferences<_$AppDatabase, $MealsTable, Meal> {
  $$MealsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$MealItemsTable, List<MealItem>>
  _mealItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.mealItems,
    aliasName: 'meals__id__meal_items__meal_id',
  );

  $$MealItemsTableProcessedTableManager get mealItemsRefs {
    final manager = $$MealItemsTableTableManager(
      $_db,
      $_db.mealItems,
    ).filter((f) => f.mealId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_mealItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$MealsTableFilterComposer extends Composer<_$AppDatabase, $MealsTable> {
  $$MealsTableFilterComposer({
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

  ColumnFilters<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  Expression<bool> mealItemsRefs(
    Expression<bool> Function($$MealItemsTableFilterComposer f) f,
  ) {
    final $$MealItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealItems,
      getReferencedColumn: (t) => t.mealId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealItemsTableFilterComposer(
            $db: $db,
            $table: $db.mealItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MealsTableOrderingComposer
    extends Composer<_$AppDatabase, $MealsTable> {
  $$MealsTableOrderingComposer({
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

  ColumnOrderings<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$MealsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealsTable> {
  $$MealsTableAnnotationComposer({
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

  GeneratedColumn<String> get mealType =>
      $composableBuilder(column: $table.mealType, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  Expression<T> mealItemsRefs<T extends Object>(
    Expression<T> Function($$MealItemsTableAnnotationComposer a) f,
  ) {
    final $$MealItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.mealItems,
      getReferencedColumn: (t) => t.mealId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.mealItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$MealsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealsTable,
          Meal,
          $$MealsTableFilterComposer,
          $$MealsTableOrderingComposer,
          $$MealsTableAnnotationComposer,
          $$MealsTableCreateCompanionBuilder,
          $$MealsTableUpdateCompanionBuilder,
          (Meal, $$MealsTableReferences),
          Meal,
          PrefetchHooks Function({bool mealItemsRefs})
        > {
  $$MealsTableTableManager(_$AppDatabase db, $MealsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealsTableAnnotationComposer($db: db, $table: table),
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
                Value<String?> mealType = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealsCompanion(
                id: id,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                source: source,
                notes: notes,
                mealType: mealType,
                name: name,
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
                Value<String?> mealType = const Value.absent(),
                Value<String?> name = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealsCompanion.insert(
                id: id,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                source: source,
                notes: notes,
                mealType: mealType,
                name: name,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealsTable, Meal>(table),
                  $$MealsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mealItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [if (mealItemsRefs) db.mealItems],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (mealItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      Meal,
                      $MealsTable,
                      MealItem,
                      $MealItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$MealsTableReferences
                          ._mealItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$MealsTableReferences(db, table, p0).mealItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'meal_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$MealsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealsTable,
      Meal,
      $$MealsTableFilterComposer,
      $$MealsTableOrderingComposer,
      $$MealsTableAnnotationComposer,
      $$MealsTableCreateCompanionBuilder,
      $$MealsTableUpdateCompanionBuilder,
      (Meal, $$MealsTableReferences),
      Meal,
      PrefetchHooks Function({bool mealItemsRefs})
    >;
typedef $$MealItemsTableCreateCompanionBuilder = MealItemsCompanion Function({
  required String id,
  required String mealId,
  required int position,
  required String name,
  required double quantity,
  required String quantityUnit,
  Value<double?> kcal,
  Value<double?> proteinG,
  Value<double?> carbsG,
  Value<double?> fatG,
  Value<double?> fibreG,
  Value<double?> sodiumMg,
  Value<double?> potassiumMg,
  Value<double?> calciumMg,
  Value<double?> magnesiumMg,
  Value<double?> ironMg,
  Value<double?> vitaminAUg,
  Value<double?> vitaminCMg,
  Value<double?> vitaminDUg,
  Value<double?> vitaminEMg,
  Value<double?> vitaminKUg,
  Value<double?> vitaminB6Mg,
  Value<double?> vitaminB12Ug,
  Value<double?> folateUg,
  Value<int> rowid,
});
typedef $$MealItemsTableUpdateCompanionBuilder = MealItemsCompanion Function({
  Value<String> id,
  Value<String> mealId,
  Value<int> position,
  Value<String> name,
  Value<double> quantity,
  Value<String> quantityUnit,
  Value<double?> kcal,
  Value<double?> proteinG,
  Value<double?> carbsG,
  Value<double?> fatG,
  Value<double?> fibreG,
  Value<double?> sodiumMg,
  Value<double?> potassiumMg,
  Value<double?> calciumMg,
  Value<double?> magnesiumMg,
  Value<double?> ironMg,
  Value<double?> vitaminAUg,
  Value<double?> vitaminCMg,
  Value<double?> vitaminDUg,
  Value<double?> vitaminEMg,
  Value<double?> vitaminKUg,
  Value<double?> vitaminB6Mg,
  Value<double?> vitaminB12Ug,
  Value<double?> folateUg,
  Value<int> rowid,
});

final class $$MealItemsTableReferences
    extends BaseReferences<_$AppDatabase, $MealItemsTable, MealItem> {
  $$MealItemsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static $MealsTable _mealIdTable(_$AppDatabase db) =>
      db.meals.createAlias('meal_items__meal_id__meals__id');

  $$MealsTableProcessedTableManager get mealId {
    final $_column = $_itemColumn<String>('meal_id')!;

    final manager = $$MealsTableTableManager(
      $_db,
      $_db.meals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_mealIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$MealItemsTableFilterComposer
    extends Composer<_$AppDatabase, $MealItemsTable> {
  $$MealItemsTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fibreG => $composableBuilder(
    column: $table.fibreG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calciumMg => $composableBuilder(
    column: $table.calciumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ironMg => $composableBuilder(
    column: $table.ironMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminDUg => $composableBuilder(
    column: $table.vitaminDUg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminEMg => $composableBuilder(
    column: $table.vitaminEMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminKUg => $composableBuilder(
    column: $table.vitaminKUg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminB6Mg => $composableBuilder(
    column: $table.vitaminB6Mg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminB12Ug => $composableBuilder(
    column: $table.vitaminB12Ug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get folateUg => $composableBuilder(
    column: $table.folateUg,
    builder: (column) => ColumnFilters(column),
  );

  $$MealsTableFilterComposer get mealId {
    final $$MealsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mealId,
      referencedTable: $db.meals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealsTableFilterComposer(
            $db: $db,
            $table: $db.meals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $MealItemsTable> {
  $$MealItemsTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fibreG => $composableBuilder(
    column: $table.fibreG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calciumMg => $composableBuilder(
    column: $table.calciumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ironMg => $composableBuilder(
    column: $table.ironMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminDUg => $composableBuilder(
    column: $table.vitaminDUg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminEMg => $composableBuilder(
    column: $table.vitaminEMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminKUg => $composableBuilder(
    column: $table.vitaminKUg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminB6Mg => $composableBuilder(
    column: $table.vitaminB6Mg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminB12Ug => $composableBuilder(
    column: $table.vitaminB12Ug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get folateUg => $composableBuilder(
    column: $table.folateUg,
    builder: (column) => ColumnOrderings(column),
  );

  $$MealsTableOrderingComposer get mealId {
    final $$MealsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mealId,
      referencedTable: $db.meals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealsTableOrderingComposer(
            $db: $db,
            $table: $db.meals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $MealItemsTable> {
  $$MealItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<double> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<double> get carbsG =>
      $composableBuilder(column: $table.carbsG, builder: (column) => column);

  GeneratedColumn<double> get fatG =>
      $composableBuilder(column: $table.fatG, builder: (column) => column);

  GeneratedColumn<double> get fibreG =>
      $composableBuilder(column: $table.fibreG, builder: (column) => column);

  GeneratedColumn<double> get sodiumMg =>
      $composableBuilder(column: $table.sodiumMg, builder: (column) => column);

  GeneratedColumn<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get calciumMg =>
      $composableBuilder(column: $table.calciumMg, builder: (column) => column);

  GeneratedColumn<double> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ironMg =>
      $composableBuilder(column: $table.ironMg, builder: (column) => column);

  GeneratedColumn<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminDUg => $composableBuilder(
    column: $table.vitaminDUg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminEMg => $composableBuilder(
    column: $table.vitaminEMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminKUg => $composableBuilder(
    column: $table.vitaminKUg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminB6Mg => $composableBuilder(
    column: $table.vitaminB6Mg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminB12Ug => $composableBuilder(
    column: $table.vitaminB12Ug,
    builder: (column) => column,
  );

  GeneratedColumn<double> get folateUg =>
      $composableBuilder(column: $table.folateUg, builder: (column) => column);

  $$MealsTableAnnotationComposer get mealId {
    final $$MealsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.mealId,
      referencedTable: $db.meals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$MealsTableAnnotationComposer(
            $db: $db,
            $table: $db.meals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$MealItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $MealItemsTable,
          MealItem,
          $$MealItemsTableFilterComposer,
          $$MealItemsTableOrderingComposer,
          $$MealItemsTableAnnotationComposer,
          $$MealItemsTableCreateCompanionBuilder,
          $$MealItemsTableUpdateCompanionBuilder,
          (MealItem, $$MealItemsTableReferences),
          MealItem,
          PrefetchHooks Function({bool mealId})
        > {
  $$MealItemsTableTableManager(_$AppDatabase db, $MealItemsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$MealItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$MealItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$MealItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> mealId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<String> quantityUnit = const Value.absent(),
                Value<double?> kcal = const Value.absent(),
                Value<double?> proteinG = const Value.absent(),
                Value<double?> carbsG = const Value.absent(),
                Value<double?> fatG = const Value.absent(),
                Value<double?> fibreG = const Value.absent(),
                Value<double?> sodiumMg = const Value.absent(),
                Value<double?> potassiumMg = const Value.absent(),
                Value<double?> calciumMg = const Value.absent(),
                Value<double?> magnesiumMg = const Value.absent(),
                Value<double?> ironMg = const Value.absent(),
                Value<double?> vitaminAUg = const Value.absent(),
                Value<double?> vitaminCMg = const Value.absent(),
                Value<double?> vitaminDUg = const Value.absent(),
                Value<double?> vitaminEMg = const Value.absent(),
                Value<double?> vitaminKUg = const Value.absent(),
                Value<double?> vitaminB6Mg = const Value.absent(),
                Value<double?> vitaminB12Ug = const Value.absent(),
                Value<double?> folateUg = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealItemsCompanion(
                id: id,
                mealId: mealId,
                position: position,
                name: name,
                quantity: quantity,
                quantityUnit: quantityUnit,
                kcal: kcal,
                proteinG: proteinG,
                carbsG: carbsG,
                fatG: fatG,
                fibreG: fibreG,
                sodiumMg: sodiumMg,
                potassiumMg: potassiumMg,
                calciumMg: calciumMg,
                magnesiumMg: magnesiumMg,
                ironMg: ironMg,
                vitaminAUg: vitaminAUg,
                vitaminCMg: vitaminCMg,
                vitaminDUg: vitaminDUg,
                vitaminEMg: vitaminEMg,
                vitaminKUg: vitaminKUg,
                vitaminB6Mg: vitaminB6Mg,
                vitaminB12Ug: vitaminB12Ug,
                folateUg: folateUg,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String mealId,
                required int position,
                required String name,
                required double quantity,
                required String quantityUnit,
                Value<double?> kcal = const Value.absent(),
                Value<double?> proteinG = const Value.absent(),
                Value<double?> carbsG = const Value.absent(),
                Value<double?> fatG = const Value.absent(),
                Value<double?> fibreG = const Value.absent(),
                Value<double?> sodiumMg = const Value.absent(),
                Value<double?> potassiumMg = const Value.absent(),
                Value<double?> calciumMg = const Value.absent(),
                Value<double?> magnesiumMg = const Value.absent(),
                Value<double?> ironMg = const Value.absent(),
                Value<double?> vitaminAUg = const Value.absent(),
                Value<double?> vitaminCMg = const Value.absent(),
                Value<double?> vitaminDUg = const Value.absent(),
                Value<double?> vitaminEMg = const Value.absent(),
                Value<double?> vitaminKUg = const Value.absent(),
                Value<double?> vitaminB6Mg = const Value.absent(),
                Value<double?> vitaminB12Ug = const Value.absent(),
                Value<double?> folateUg = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => MealItemsCompanion.insert(
                id: id,
                mealId: mealId,
                position: position,
                name: name,
                quantity: quantity,
                quantityUnit: quantityUnit,
                kcal: kcal,
                proteinG: proteinG,
                carbsG: carbsG,
                fatG: fatG,
                fibreG: fibreG,
                sodiumMg: sodiumMg,
                potassiumMg: potassiumMg,
                calciumMg: calciumMg,
                magnesiumMg: magnesiumMg,
                ironMg: ironMg,
                vitaminAUg: vitaminAUg,
                vitaminCMg: vitaminCMg,
                vitaminDUg: vitaminDUg,
                vitaminEMg: vitaminEMg,
                vitaminKUg: vitaminKUg,
                vitaminB6Mg: vitaminB6Mg,
                vitaminB12Ug: vitaminB12Ug,
                folateUg: folateUg,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$MealItemsTable, MealItem>(table),
                  $$MealItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({mealId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (mealId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.mealId,
                        referencedTable: $$MealItemsTableReferences
                            ._mealIdTable(db),
                        referencedColumn: $$MealItemsTableReferences
                            ._mealIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$MealItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $MealItemsTable,
      MealItem,
      $$MealItemsTableFilterComposer,
      $$MealItemsTableOrderingComposer,
      $$MealItemsTableAnnotationComposer,
      $$MealItemsTableCreateCompanionBuilder,
      $$MealItemsTableUpdateCompanionBuilder,
      (MealItem, $$MealItemsTableReferences),
      MealItem,
      PrefetchHooks Function({bool mealId})
    >;
typedef $$SavedMealsTableCreateCompanionBuilder = SavedMealsCompanion Function({
  required String id,
  required String name,
  required int createdAtUtc,
  required int updatedAtUtc,
  Value<int> rowid,
});
typedef $$SavedMealsTableUpdateCompanionBuilder = SavedMealsCompanion Function({
  Value<String> id,
  Value<String> name,
  Value<int> createdAtUtc,
  Value<int> updatedAtUtc,
  Value<int> rowid,
});

final class $$SavedMealsTableReferences
    extends BaseReferences<_$AppDatabase, $SavedMealsTable, SavedMeal> {
  $$SavedMealsTableReferences(super.$_db, super.$_table, super.$_typedResult);

  static MultiTypedResultKey<$SavedMealItemsTable, List<SavedMealItem>>
  _savedMealItemsRefsTable(_$AppDatabase db) => MultiTypedResultKey.fromTable(
    db.savedMealItems,
    aliasName: 'saved_meals__id__saved_meal_items__saved_meal_id',
  );

  $$SavedMealItemsTableProcessedTableManager get savedMealItemsRefs {
    final manager = $$SavedMealItemsTableTableManager(
      $_db,
      $_db.savedMealItems,
    ).filter((f) => f.savedMealId.id.sqlEquals($_itemColumn<String>('id')!));

    final cache = $_typedResult.readTableOrNull(_savedMealItemsRefsTable($_db));
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: cache),
    );
  }
}

class $$SavedMealsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedMealsTable> {
  $$SavedMealsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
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

  Expression<bool> savedMealItemsRefs(
    Expression<bool> Function($$SavedMealItemsTableFilterComposer f) f,
  ) {
    final $$SavedMealItemsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMealItems,
      getReferencedColumn: (t) => t.savedMealId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealItemsTableFilterComposer(
            $db: $db,
            $table: $db.savedMealItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SavedMealsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedMealsTable> {
  $$SavedMealsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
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
}

class $$SavedMealsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedMealsTable> {
  $$SavedMealsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );

  Expression<T> savedMealItemsRefs<T extends Object>(
    Expression<T> Function($$SavedMealItemsTableAnnotationComposer a) f,
  ) {
    final $$SavedMealItemsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.id,
      referencedTable: $db.savedMealItems,
      getReferencedColumn: (t) => t.savedMealId,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealItemsTableAnnotationComposer(
            $db: $db,
            $table: $db.savedMealItems,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return f(composer);
  }
}

class $$SavedMealsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedMealsTable,
          SavedMeal,
          $$SavedMealsTableFilterComposer,
          $$SavedMealsTableOrderingComposer,
          $$SavedMealsTableAnnotationComposer,
          $$SavedMealsTableCreateCompanionBuilder,
          $$SavedMealsTableUpdateCompanionBuilder,
          (SavedMeal, $$SavedMealsTableReferences),
          SavedMeal,
          PrefetchHooks Function({bool savedMealItemsRefs})
        > {
  $$SavedMealsTableTableManager(_$AppDatabase db, $SavedMealsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedMealsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedMealsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedMealsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedMealsCompanion(
                id: id,
                name: name,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                required int createdAtUtc,
                required int updatedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => SavedMealsCompanion.insert(
                id: id,
                name: name,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedMealsTable, SavedMeal>(table),
                  $$SavedMealsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({savedMealItemsRefs = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [
                if (savedMealItemsRefs) db.savedMealItems,
              ],
              addJoins: null,
              getPrefetchedDataCallback: (items) async {
                return [
                  if (savedMealItemsRefs)
                    await $_getPrefetchedDataByColumns<
                      SavedMeal,
                      $SavedMealsTable,
                      SavedMealItem,
                      $SavedMealItemsTable
                    >(
                      currentTable: table,
                      referencedTable: $$SavedMealsTableReferences
                          ._savedMealItemsRefsTable(db),
                      managerFromTypedResult: (p0) =>
                          $$SavedMealsTableReferences(
                            db,
                            table,
                            p0,
                          ).savedMealItemsRefs,
                      currentColumn: 'id',
                      referencedColumn: 'saved_meal_id',
                      typedResults: items,
                    ),
                ];
              },
            );
          },
        ),
      );
}

typedef $$SavedMealsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedMealsTable,
      SavedMeal,
      $$SavedMealsTableFilterComposer,
      $$SavedMealsTableOrderingComposer,
      $$SavedMealsTableAnnotationComposer,
      $$SavedMealsTableCreateCompanionBuilder,
      $$SavedMealsTableUpdateCompanionBuilder,
      (SavedMeal, $$SavedMealsTableReferences),
      SavedMeal,
      PrefetchHooks Function({bool savedMealItemsRefs})
    >;
typedef $$SavedMealItemsTableCreateCompanionBuilder =
    SavedMealItemsCompanion Function({
      required String id,
      required String savedMealId,
      required int position,
      required String name,
      required double quantity,
      required String quantityUnit,
      Value<double?> kcal,
      Value<double?> proteinG,
      Value<double?> carbsG,
      Value<double?> fatG,
      Value<double?> fibreG,
      Value<double?> sodiumMg,
      Value<double?> potassiumMg,
      Value<double?> calciumMg,
      Value<double?> magnesiumMg,
      Value<double?> ironMg,
      Value<double?> vitaminAUg,
      Value<double?> vitaminCMg,
      Value<double?> vitaminDUg,
      Value<double?> vitaminEMg,
      Value<double?> vitaminKUg,
      Value<double?> vitaminB6Mg,
      Value<double?> vitaminB12Ug,
      Value<double?> folateUg,
      Value<int> rowid,
    });
typedef $$SavedMealItemsTableUpdateCompanionBuilder =
    SavedMealItemsCompanion Function({
      Value<String> id,
      Value<String> savedMealId,
      Value<int> position,
      Value<String> name,
      Value<double> quantity,
      Value<String> quantityUnit,
      Value<double?> kcal,
      Value<double?> proteinG,
      Value<double?> carbsG,
      Value<double?> fatG,
      Value<double?> fibreG,
      Value<double?> sodiumMg,
      Value<double?> potassiumMg,
      Value<double?> calciumMg,
      Value<double?> magnesiumMg,
      Value<double?> ironMg,
      Value<double?> vitaminAUg,
      Value<double?> vitaminCMg,
      Value<double?> vitaminDUg,
      Value<double?> vitaminEMg,
      Value<double?> vitaminKUg,
      Value<double?> vitaminB6Mg,
      Value<double?> vitaminB12Ug,
      Value<double?> folateUg,
      Value<int> rowid,
    });

final class $$SavedMealItemsTableReferences
    extends BaseReferences<_$AppDatabase, $SavedMealItemsTable, SavedMealItem> {
  $$SavedMealItemsTableReferences(
    super.$_db,
    super.$_table,
    super.$_typedResult,
  );

  static $SavedMealsTable _savedMealIdTable(_$AppDatabase db) => db.savedMeals
      .createAlias('saved_meal_items__saved_meal_id__saved_meals__id');

  $$SavedMealsTableProcessedTableManager get savedMealId {
    final $_column = $_itemColumn<String>('saved_meal_id')!;

    final manager = $$SavedMealsTableTableManager(
      $_db,
      $_db.savedMeals,
    ).filter((f) => f.id.sqlEquals($_column));
    final item = $_typedResult.readTableOrNull(_savedMealIdTable($_db));
    if (item == null) return manager;
    return ProcessedTableManager(
      manager.$state.copyWith(prefetchedData: [item]),
    );
  }
}

class $$SavedMealItemsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedMealItemsTable> {
  $$SavedMealItemsTableFilterComposer({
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

  ColumnFilters<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fibreG => $composableBuilder(
    column: $table.fibreG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calciumMg => $composableBuilder(
    column: $table.calciumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ironMg => $composableBuilder(
    column: $table.ironMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminDUg => $composableBuilder(
    column: $table.vitaminDUg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminEMg => $composableBuilder(
    column: $table.vitaminEMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminKUg => $composableBuilder(
    column: $table.vitaminKUg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminB6Mg => $composableBuilder(
    column: $table.vitaminB6Mg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminB12Ug => $composableBuilder(
    column: $table.vitaminB12Ug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get folateUg => $composableBuilder(
    column: $table.folateUg,
    builder: (column) => ColumnFilters(column),
  );

  $$SavedMealsTableFilterComposer get savedMealId {
    final $$SavedMealsTableFilterComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.savedMealId,
      referencedTable: $db.savedMeals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealsTableFilterComposer(
            $db: $db,
            $table: $db.savedMeals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMealItemsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedMealItemsTable> {
  $$SavedMealItemsTableOrderingComposer({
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

  ColumnOrderings<int> get position => $composableBuilder(
    column: $table.position,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get quantity => $composableBuilder(
    column: $table.quantity,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get kcal => $composableBuilder(
    column: $table.kcal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fibreG => $composableBuilder(
    column: $table.fibreG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calciumMg => $composableBuilder(
    column: $table.calciumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ironMg => $composableBuilder(
    column: $table.ironMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminDUg => $composableBuilder(
    column: $table.vitaminDUg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminEMg => $composableBuilder(
    column: $table.vitaminEMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminKUg => $composableBuilder(
    column: $table.vitaminKUg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminB6Mg => $composableBuilder(
    column: $table.vitaminB6Mg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminB12Ug => $composableBuilder(
    column: $table.vitaminB12Ug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get folateUg => $composableBuilder(
    column: $table.folateUg,
    builder: (column) => ColumnOrderings(column),
  );

  $$SavedMealsTableOrderingComposer get savedMealId {
    final $$SavedMealsTableOrderingComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.savedMealId,
      referencedTable: $db.savedMeals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealsTableOrderingComposer(
            $db: $db,
            $table: $db.savedMeals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMealItemsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedMealItemsTable> {
  $$SavedMealItemsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get position =>
      $composableBuilder(column: $table.position, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get quantity =>
      $composableBuilder(column: $table.quantity, builder: (column) => column);

  GeneratedColumn<String> get quantityUnit => $composableBuilder(
    column: $table.quantityUnit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get kcal =>
      $composableBuilder(column: $table.kcal, builder: (column) => column);

  GeneratedColumn<double> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<double> get carbsG =>
      $composableBuilder(column: $table.carbsG, builder: (column) => column);

  GeneratedColumn<double> get fatG =>
      $composableBuilder(column: $table.fatG, builder: (column) => column);

  GeneratedColumn<double> get fibreG =>
      $composableBuilder(column: $table.fibreG, builder: (column) => column);

  GeneratedColumn<double> get sodiumMg =>
      $composableBuilder(column: $table.sodiumMg, builder: (column) => column);

  GeneratedColumn<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get calciumMg =>
      $composableBuilder(column: $table.calciumMg, builder: (column) => column);

  GeneratedColumn<double> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ironMg =>
      $composableBuilder(column: $table.ironMg, builder: (column) => column);

  GeneratedColumn<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminDUg => $composableBuilder(
    column: $table.vitaminDUg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminEMg => $composableBuilder(
    column: $table.vitaminEMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminKUg => $composableBuilder(
    column: $table.vitaminKUg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminB6Mg => $composableBuilder(
    column: $table.vitaminB6Mg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminB12Ug => $composableBuilder(
    column: $table.vitaminB12Ug,
    builder: (column) => column,
  );

  GeneratedColumn<double> get folateUg =>
      $composableBuilder(column: $table.folateUg, builder: (column) => column);

  $$SavedMealsTableAnnotationComposer get savedMealId {
    final $$SavedMealsTableAnnotationComposer composer = $composerBuilder(
      composer: this,
      getCurrentColumn: (t) => t.savedMealId,
      referencedTable: $db.savedMeals,
      getReferencedColumn: (t) => t.id,
      builder:
          (
            joinBuilder, {
            $addJoinBuilderToRootComposer,
            $removeJoinBuilderFromRootComposer,
          }) => $$SavedMealsTableAnnotationComposer(
            $db: $db,
            $table: $db.savedMeals,
            $addJoinBuilderToRootComposer: $addJoinBuilderToRootComposer,
            joinBuilder: joinBuilder,
            $removeJoinBuilderFromRootComposer:
                $removeJoinBuilderFromRootComposer,
          ),
    );
    return composer;
  }
}

class $$SavedMealItemsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedMealItemsTable,
          SavedMealItem,
          $$SavedMealItemsTableFilterComposer,
          $$SavedMealItemsTableOrderingComposer,
          $$SavedMealItemsTableAnnotationComposer,
          $$SavedMealItemsTableCreateCompanionBuilder,
          $$SavedMealItemsTableUpdateCompanionBuilder,
          (SavedMealItem, $$SavedMealItemsTableReferences),
          SavedMealItem,
          PrefetchHooks Function({bool savedMealId})
        > {
  $$SavedMealItemsTableTableManager(
    _$AppDatabase db,
    $SavedMealItemsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedMealItemsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedMealItemsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedMealItemsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> savedMealId = const Value.absent(),
                Value<int> position = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double> quantity = const Value.absent(),
                Value<String> quantityUnit = const Value.absent(),
                Value<double?> kcal = const Value.absent(),
                Value<double?> proteinG = const Value.absent(),
                Value<double?> carbsG = const Value.absent(),
                Value<double?> fatG = const Value.absent(),
                Value<double?> fibreG = const Value.absent(),
                Value<double?> sodiumMg = const Value.absent(),
                Value<double?> potassiumMg = const Value.absent(),
                Value<double?> calciumMg = const Value.absent(),
                Value<double?> magnesiumMg = const Value.absent(),
                Value<double?> ironMg = const Value.absent(),
                Value<double?> vitaminAUg = const Value.absent(),
                Value<double?> vitaminCMg = const Value.absent(),
                Value<double?> vitaminDUg = const Value.absent(),
                Value<double?> vitaminEMg = const Value.absent(),
                Value<double?> vitaminKUg = const Value.absent(),
                Value<double?> vitaminB6Mg = const Value.absent(),
                Value<double?> vitaminB12Ug = const Value.absent(),
                Value<double?> folateUg = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedMealItemsCompanion(
                id: id,
                savedMealId: savedMealId,
                position: position,
                name: name,
                quantity: quantity,
                quantityUnit: quantityUnit,
                kcal: kcal,
                proteinG: proteinG,
                carbsG: carbsG,
                fatG: fatG,
                fibreG: fibreG,
                sodiumMg: sodiumMg,
                potassiumMg: potassiumMg,
                calciumMg: calciumMg,
                magnesiumMg: magnesiumMg,
                ironMg: ironMg,
                vitaminAUg: vitaminAUg,
                vitaminCMg: vitaminCMg,
                vitaminDUg: vitaminDUg,
                vitaminEMg: vitaminEMg,
                vitaminKUg: vitaminKUg,
                vitaminB6Mg: vitaminB6Mg,
                vitaminB12Ug: vitaminB12Ug,
                folateUg: folateUg,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String savedMealId,
                required int position,
                required String name,
                required double quantity,
                required String quantityUnit,
                Value<double?> kcal = const Value.absent(),
                Value<double?> proteinG = const Value.absent(),
                Value<double?> carbsG = const Value.absent(),
                Value<double?> fatG = const Value.absent(),
                Value<double?> fibreG = const Value.absent(),
                Value<double?> sodiumMg = const Value.absent(),
                Value<double?> potassiumMg = const Value.absent(),
                Value<double?> calciumMg = const Value.absent(),
                Value<double?> magnesiumMg = const Value.absent(),
                Value<double?> ironMg = const Value.absent(),
                Value<double?> vitaminAUg = const Value.absent(),
                Value<double?> vitaminCMg = const Value.absent(),
                Value<double?> vitaminDUg = const Value.absent(),
                Value<double?> vitaminEMg = const Value.absent(),
                Value<double?> vitaminKUg = const Value.absent(),
                Value<double?> vitaminB6Mg = const Value.absent(),
                Value<double?> vitaminB12Ug = const Value.absent(),
                Value<double?> folateUg = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedMealItemsCompanion.insert(
                id: id,
                savedMealId: savedMealId,
                position: position,
                name: name,
                quantity: quantity,
                quantityUnit: quantityUnit,
                kcal: kcal,
                proteinG: proteinG,
                carbsG: carbsG,
                fatG: fatG,
                fibreG: fibreG,
                sodiumMg: sodiumMg,
                potassiumMg: potassiumMg,
                calciumMg: calciumMg,
                magnesiumMg: magnesiumMg,
                ironMg: ironMg,
                vitaminAUg: vitaminAUg,
                vitaminCMg: vitaminCMg,
                vitaminDUg: vitaminDUg,
                vitaminEMg: vitaminEMg,
                vitaminKUg: vitaminKUg,
                vitaminB6Mg: vitaminB6Mg,
                vitaminB12Ug: vitaminB12Ug,
                folateUg: folateUg,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedMealItemsTable, SavedMealItem>(table),
                  $$SavedMealItemsTableReferences(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: ({savedMealId = false}) {
            return PrefetchHooks(
              db: db,
              explicitlyWatchedTables: [],
              addJoins:
                  <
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
                      dynamic
                    >
                  >(state) {
                    if (savedMealId) {
                      state = state.withJoin(
                        currentTable: table,
                        currentColumn: table.savedMealId,
                        referencedTable: $$SavedMealItemsTableReferences
                            ._savedMealIdTable(db),
                        referencedColumn: $$SavedMealItemsTableReferences
                            ._savedMealIdTable(db)
                            .id,
                      ) as T;
                    }

                    return state;
                  },
              getPrefetchedDataCallback: (items) async {
                return [];
              },
            );
          },
        ),
      );
}

typedef $$SavedMealItemsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedMealItemsTable,
      SavedMealItem,
      $$SavedMealItemsTableFilterComposer,
      $$SavedMealItemsTableOrderingComposer,
      $$SavedMealItemsTableAnnotationComposer,
      $$SavedMealItemsTableCreateCompanionBuilder,
      $$SavedMealItemsTableUpdateCompanionBuilder,
      (SavedMealItem, $$SavedMealItemsTableReferences),
      SavedMealItem,
      PrefetchHooks Function({bool savedMealId})
    >;
typedef $$NutritionTargetsTableCreateCompanionBuilder =
    NutritionTargetsCompanion Function({
      required String id,
      required String measure,
      Value<double?> dailyAmount,
      required String effectiveFrom,
      required int updatedAtUtc,
      Value<int> rowid,
    });
typedef $$NutritionTargetsTableUpdateCompanionBuilder =
    NutritionTargetsCompanion Function({
      Value<String> id,
      Value<String> measure,
      Value<double?> dailyAmount,
      Value<String> effectiveFrom,
      Value<int> updatedAtUtc,
      Value<int> rowid,
    });

class $$NutritionTargetsTableFilterComposer
    extends Composer<_$AppDatabase, $NutritionTargetsTable> {
  $$NutritionTargetsTableFilterComposer({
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

  ColumnFilters<String> get measure => $composableBuilder(
    column: $table.measure,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get dailyAmount => $composableBuilder(
    column: $table.dailyAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$NutritionTargetsTableOrderingComposer
    extends Composer<_$AppDatabase, $NutritionTargetsTable> {
  $$NutritionTargetsTableOrderingComposer({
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

  ColumnOrderings<String> get measure => $composableBuilder(
    column: $table.measure,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get dailyAmount => $composableBuilder(
    column: $table.dailyAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$NutritionTargetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $NutritionTargetsTable> {
  $$NutritionTargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get measure =>
      $composableBuilder(column: $table.measure, builder: (column) => column);

  GeneratedColumn<double> get dailyAmount => $composableBuilder(
    column: $table.dailyAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );
}

class $$NutritionTargetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $NutritionTargetsTable,
          NutritionTarget,
          $$NutritionTargetsTableFilterComposer,
          $$NutritionTargetsTableOrderingComposer,
          $$NutritionTargetsTableAnnotationComposer,
          $$NutritionTargetsTableCreateCompanionBuilder,
          $$NutritionTargetsTableUpdateCompanionBuilder,
          (
            NutritionTarget,
            BaseReferences<
              _$AppDatabase,
              $NutritionTargetsTable,
              NutritionTarget
            >,
          ),
          NutritionTarget,
          PrefetchHooks Function()
        > {
  $$NutritionTargetsTableTableManager(
    _$AppDatabase db,
    $NutritionTargetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$NutritionTargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$NutritionTargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$NutritionTargetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> measure = const Value.absent(),
                Value<double?> dailyAmount = const Value.absent(),
                Value<String> effectiveFrom = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => NutritionTargetsCompanion(
                id: id,
                measure: measure,
                dailyAmount: dailyAmount,
                effectiveFrom: effectiveFrom,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String measure,
                Value<double?> dailyAmount = const Value.absent(),
                required String effectiveFrom,
                required int updatedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => NutritionTargetsCompanion.insert(
                id: id,
                measure: measure,
                dailyAmount: dailyAmount,
                effectiveFrom: effectiveFrom,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$NutritionTargetsTable, NutritionTarget>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $NutritionTargetsTable,
                    NutritionTarget
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$NutritionTargetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $NutritionTargetsTable,
      NutritionTarget,
      $$NutritionTargetsTableFilterComposer,
      $$NutritionTargetsTableOrderingComposer,
      $$NutritionTargetsTableAnnotationComposer,
      $$NutritionTargetsTableCreateCompanionBuilder,
      $$NutritionTargetsTableUpdateCompanionBuilder,
      (
        NutritionTarget,
        BaseReferences<_$AppDatabase, $NutritionTargetsTable, NutritionTarget>,
      ),
      NutritionTarget,
      PrefetchHooks Function()
    >;
typedef $$WaterTargetsTableCreateCompanionBuilder =
    WaterTargetsCompanion Function({
      required String id,
      Value<int?> dailyAmountMl,
      required String effectiveFrom,
      required int updatedAtUtc,
      Value<int> rowid,
    });
typedef $$WaterTargetsTableUpdateCompanionBuilder =
    WaterTargetsCompanion Function({
      Value<String> id,
      Value<int?> dailyAmountMl,
      Value<String> effectiveFrom,
      Value<int> updatedAtUtc,
      Value<int> rowid,
    });

class $$WaterTargetsTableFilterComposer
    extends Composer<_$AppDatabase, $WaterTargetsTable> {
  $$WaterTargetsTableFilterComposer({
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

  ColumnFilters<int> get dailyAmountMl => $composableBuilder(
    column: $table.dailyAmountMl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$WaterTargetsTableOrderingComposer
    extends Composer<_$AppDatabase, $WaterTargetsTable> {
  $$WaterTargetsTableOrderingComposer({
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

  ColumnOrderings<int> get dailyAmountMl => $composableBuilder(
    column: $table.dailyAmountMl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$WaterTargetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $WaterTargetsTable> {
  $$WaterTargetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get dailyAmountMl => $composableBuilder(
    column: $table.dailyAmountMl,
    builder: (column) => column,
  );

  GeneratedColumn<String> get effectiveFrom => $composableBuilder(
    column: $table.effectiveFrom,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );
}

class $$WaterTargetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $WaterTargetsTable,
          WaterTarget,
          $$WaterTargetsTableFilterComposer,
          $$WaterTargetsTableOrderingComposer,
          $$WaterTargetsTableAnnotationComposer,
          $$WaterTargetsTableCreateCompanionBuilder,
          $$WaterTargetsTableUpdateCompanionBuilder,
          (
            WaterTarget,
            BaseReferences<_$AppDatabase, $WaterTargetsTable, WaterTarget>,
          ),
          WaterTarget,
          PrefetchHooks Function()
        > {
  $$WaterTargetsTableTableManager(_$AppDatabase db, $WaterTargetsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$WaterTargetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$WaterTargetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$WaterTargetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> dailyAmountMl = const Value.absent(),
                Value<String> effectiveFrom = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => WaterTargetsCompanion(
                id: id,
                dailyAmountMl: dailyAmountMl,
                effectiveFrom: effectiveFrom,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> dailyAmountMl = const Value.absent(),
                required String effectiveFrom,
                required int updatedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => WaterTargetsCompanion.insert(
                id: id,
                dailyAmountMl: dailyAmountMl,
                effectiveFrom: effectiveFrom,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$WaterTargetsTable, WaterTarget>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $WaterTargetsTable,
                    WaterTarget
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$WaterTargetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $WaterTargetsTable,
      WaterTarget,
      $$WaterTargetsTableFilterComposer,
      $$WaterTargetsTableOrderingComposer,
      $$WaterTargetsTableAnnotationComposer,
      $$WaterTargetsTableCreateCompanionBuilder,
      $$WaterTargetsTableUpdateCompanionBuilder,
      (
        WaterTarget,
        BaseReferences<_$AppDatabase, $WaterTargetsTable, WaterTarget>,
      ),
      WaterTarget,
      PrefetchHooks Function()
    >;
typedef $$GlucoseReadingsTableCreateCompanionBuilder =
    GlucoseReadingsCompanion Function({
      required String id,
      required String healthkitUuid,
      required int occurredAtUtc,
      required int utcOffsetMin,
      required String timeZone,
      required String localDate,
      required double valueMgDl,
      required String sourceName,
      required String source,
      required int importedAtUtc,
      Value<int> rowid,
    });
typedef $$GlucoseReadingsTableUpdateCompanionBuilder =
    GlucoseReadingsCompanion Function({
      Value<String> id,
      Value<String> healthkitUuid,
      Value<int> occurredAtUtc,
      Value<int> utcOffsetMin,
      Value<String> timeZone,
      Value<String> localDate,
      Value<double> valueMgDl,
      Value<String> sourceName,
      Value<String> source,
      Value<int> importedAtUtc,
      Value<int> rowid,
    });

class $$GlucoseReadingsTableFilterComposer
    extends Composer<_$AppDatabase, $GlucoseReadingsTable> {
  $$GlucoseReadingsTableFilterComposer({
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

  ColumnFilters<String> get healthkitUuid => $composableBuilder(
    column: $table.healthkitUuid,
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

  ColumnFilters<double> get valueMgDl => $composableBuilder(
    column: $table.valueMgDl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get importedAtUtc => $composableBuilder(
    column: $table.importedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GlucoseReadingsTableOrderingComposer
    extends Composer<_$AppDatabase, $GlucoseReadingsTable> {
  $$GlucoseReadingsTableOrderingComposer({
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

  ColumnOrderings<String> get healthkitUuid => $composableBuilder(
    column: $table.healthkitUuid,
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

  ColumnOrderings<double> get valueMgDl => $composableBuilder(
    column: $table.valueMgDl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get importedAtUtc => $composableBuilder(
    column: $table.importedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GlucoseReadingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $GlucoseReadingsTable> {
  $$GlucoseReadingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get healthkitUuid => $composableBuilder(
    column: $table.healthkitUuid,
    builder: (column) => column,
  );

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

  GeneratedColumn<double> get valueMgDl =>
      $composableBuilder(column: $table.valueMgDl, builder: (column) => column);

  GeneratedColumn<String> get sourceName => $composableBuilder(
    column: $table.sourceName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<int> get importedAtUtc => $composableBuilder(
    column: $table.importedAtUtc,
    builder: (column) => column,
  );
}

class $$GlucoseReadingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GlucoseReadingsTable,
          GlucoseReading,
          $$GlucoseReadingsTableFilterComposer,
          $$GlucoseReadingsTableOrderingComposer,
          $$GlucoseReadingsTableAnnotationComposer,
          $$GlucoseReadingsTableCreateCompanionBuilder,
          $$GlucoseReadingsTableUpdateCompanionBuilder,
          (
            GlucoseReading,
            BaseReferences<
              _$AppDatabase,
              $GlucoseReadingsTable,
              GlucoseReading
            >,
          ),
          GlucoseReading,
          PrefetchHooks Function()
        > {
  $$GlucoseReadingsTableTableManager(
    _$AppDatabase db,
    $GlucoseReadingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GlucoseReadingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GlucoseReadingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GlucoseReadingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> healthkitUuid = const Value.absent(),
                Value<int> occurredAtUtc = const Value.absent(),
                Value<int> utcOffsetMin = const Value.absent(),
                Value<String> timeZone = const Value.absent(),
                Value<String> localDate = const Value.absent(),
                Value<double> valueMgDl = const Value.absent(),
                Value<String> sourceName = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<int> importedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => GlucoseReadingsCompanion(
                id: id,
                healthkitUuid: healthkitUuid,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                valueMgDl: valueMgDl,
                sourceName: sourceName,
                source: source,
                importedAtUtc: importedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String healthkitUuid,
                required int occurredAtUtc,
                required int utcOffsetMin,
                required String timeZone,
                required String localDate,
                required double valueMgDl,
                required String sourceName,
                required String source,
                required int importedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => GlucoseReadingsCompanion.insert(
                id: id,
                healthkitUuid: healthkitUuid,
                occurredAtUtc: occurredAtUtc,
                utcOffsetMin: utcOffsetMin,
                timeZone: timeZone,
                localDate: localDate,
                valueMgDl: valueMgDl,
                sourceName: sourceName,
                source: source,
                importedAtUtc: importedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GlucoseReadingsTable, GlucoseReading>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $GlucoseReadingsTable,
                    GlucoseReading
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GlucoseReadingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GlucoseReadingsTable,
      GlucoseReading,
      $$GlucoseReadingsTableFilterComposer,
      $$GlucoseReadingsTableOrderingComposer,
      $$GlucoseReadingsTableAnnotationComposer,
      $$GlucoseReadingsTableCreateCompanionBuilder,
      $$GlucoseReadingsTableUpdateCompanionBuilder,
      (
        GlucoseReading,
        BaseReferences<_$AppDatabase, $GlucoseReadingsTable, GlucoseReading>,
      ),
      GlucoseReading,
      PrefetchHooks Function()
    >;
typedef $$GlucoseSyncStateTableCreateCompanionBuilder =
    GlucoseSyncStateCompanion Function({
      Value<int> id,
      Value<int?> lastAttemptAtUtc,
      Value<int?> lastSuccessAtUtc,
      Value<int?> newestReadingAtUtc,
      Value<String?> lastError,
    });
typedef $$GlucoseSyncStateTableUpdateCompanionBuilder =
    GlucoseSyncStateCompanion Function({
      Value<int> id,
      Value<int?> lastAttemptAtUtc,
      Value<int?> lastSuccessAtUtc,
      Value<int?> newestReadingAtUtc,
      Value<String?> lastError,
    });

class $$GlucoseSyncStateTableFilterComposer
    extends Composer<_$AppDatabase, $GlucoseSyncStateTable> {
  $$GlucoseSyncStateTableFilterComposer({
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

  ColumnFilters<int> get lastAttemptAtUtc => $composableBuilder(
    column: $table.lastAttemptAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get lastSuccessAtUtc => $composableBuilder(
    column: $table.lastSuccessAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get newestReadingAtUtc => $composableBuilder(
    column: $table.newestReadingAtUtc,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnFilters(column),
  );
}

class $$GlucoseSyncStateTableOrderingComposer
    extends Composer<_$AppDatabase, $GlucoseSyncStateTable> {
  $$GlucoseSyncStateTableOrderingComposer({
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

  ColumnOrderings<int> get lastAttemptAtUtc => $composableBuilder(
    column: $table.lastAttemptAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get lastSuccessAtUtc => $composableBuilder(
    column: $table.lastSuccessAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get newestReadingAtUtc => $composableBuilder(
    column: $table.newestReadingAtUtc,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get lastError => $composableBuilder(
    column: $table.lastError,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$GlucoseSyncStateTableAnnotationComposer
    extends Composer<_$AppDatabase, $GlucoseSyncStateTable> {
  $$GlucoseSyncStateTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<int> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get lastAttemptAtUtc => $composableBuilder(
    column: $table.lastAttemptAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get lastSuccessAtUtc => $composableBuilder(
    column: $table.lastSuccessAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get newestReadingAtUtc => $composableBuilder(
    column: $table.newestReadingAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<String> get lastError =>
      $composableBuilder(column: $table.lastError, builder: (column) => column);
}

class $$GlucoseSyncStateTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $GlucoseSyncStateTable,
          GlucoseSyncStateRow,
          $$GlucoseSyncStateTableFilterComposer,
          $$GlucoseSyncStateTableOrderingComposer,
          $$GlucoseSyncStateTableAnnotationComposer,
          $$GlucoseSyncStateTableCreateCompanionBuilder,
          $$GlucoseSyncStateTableUpdateCompanionBuilder,
          (
            GlucoseSyncStateRow,
            BaseReferences<
              _$AppDatabase,
              $GlucoseSyncStateTable,
              GlucoseSyncStateRow
            >,
          ),
          GlucoseSyncStateRow,
          PrefetchHooks Function()
        > {
  $$GlucoseSyncStateTableTableManager(
    _$AppDatabase db,
    $GlucoseSyncStateTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$GlucoseSyncStateTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$GlucoseSyncStateTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$GlucoseSyncStateTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> lastAttemptAtUtc = const Value.absent(),
                Value<int?> lastSuccessAtUtc = const Value.absent(),
                Value<int?> newestReadingAtUtc = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => GlucoseSyncStateCompanion(
                id: id,
                lastAttemptAtUtc: lastAttemptAtUtc,
                lastSuccessAtUtc: lastSuccessAtUtc,
                newestReadingAtUtc: newestReadingAtUtc,
                lastError: lastError,
              ),
          createCompanionCallback:
              ({
                Value<int> id = const Value.absent(),
                Value<int?> lastAttemptAtUtc = const Value.absent(),
                Value<int?> lastSuccessAtUtc = const Value.absent(),
                Value<int?> newestReadingAtUtc = const Value.absent(),
                Value<String?> lastError = const Value.absent(),
              }) => GlucoseSyncStateCompanion.insert(
                id: id,
                lastAttemptAtUtc: lastAttemptAtUtc,
                lastSuccessAtUtc: lastSuccessAtUtc,
                newestReadingAtUtc: newestReadingAtUtc,
                lastError: lastError,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$GlucoseSyncStateTable, GlucoseSyncStateRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $GlucoseSyncStateTable,
                    GlucoseSyncStateRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$GlucoseSyncStateTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $GlucoseSyncStateTable,
      GlucoseSyncStateRow,
      $$GlucoseSyncStateTableFilterComposer,
      $$GlucoseSyncStateTableOrderingComposer,
      $$GlucoseSyncStateTableAnnotationComposer,
      $$GlucoseSyncStateTableCreateCompanionBuilder,
      $$GlucoseSyncStateTableUpdateCompanionBuilder,
      (
        GlucoseSyncStateRow,
        BaseReferences<
          _$AppDatabase,
          $GlucoseSyncStateTable,
          GlucoseSyncStateRow
        >,
      ),
      GlucoseSyncStateRow,
      PrefetchHooks Function()
    >;
typedef $$ReminderSettingsTableCreateCompanionBuilder =
    ReminderSettingsCompanion Function({
      required String kind,
      required bool enabled,
      Value<int?> intervalMin,
      Value<String?> activeFrom,
      Value<String?> activeTo,
      Value<String?> fixedTimes,
      required int updatedAtUtc,
      Value<int> rowid,
    });
typedef $$ReminderSettingsTableUpdateCompanionBuilder =
    ReminderSettingsCompanion Function({
      Value<String> kind,
      Value<bool> enabled,
      Value<int?> intervalMin,
      Value<String?> activeFrom,
      Value<String?> activeTo,
      Value<String?> fixedTimes,
      Value<int> updatedAtUtc,
      Value<int> rowid,
    });

class $$ReminderSettingsTableFilterComposer
    extends Composer<_$AppDatabase, $ReminderSettingsTable> {
  $$ReminderSettingsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get intervalMin => $composableBuilder(
    column: $table.intervalMin,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeFrom => $composableBuilder(
    column: $table.activeFrom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activeTo => $composableBuilder(
    column: $table.activeTo,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fixedTimes => $composableBuilder(
    column: $table.fixedTimes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnFilters(column),
  );
}

class $$ReminderSettingsTableOrderingComposer
    extends Composer<_$AppDatabase, $ReminderSettingsTable> {
  $$ReminderSettingsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get kind => $composableBuilder(
    column: $table.kind,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get enabled => $composableBuilder(
    column: $table.enabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get intervalMin => $composableBuilder(
    column: $table.intervalMin,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeFrom => $composableBuilder(
    column: $table.activeFrom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activeTo => $composableBuilder(
    column: $table.activeTo,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fixedTimes => $composableBuilder(
    column: $table.fixedTimes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$ReminderSettingsTableAnnotationComposer
    extends Composer<_$AppDatabase, $ReminderSettingsTable> {
  $$ReminderSettingsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get kind =>
      $composableBuilder(column: $table.kind, builder: (column) => column);

  GeneratedColumn<bool> get enabled =>
      $composableBuilder(column: $table.enabled, builder: (column) => column);

  GeneratedColumn<int> get intervalMin => $composableBuilder(
    column: $table.intervalMin,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeFrom => $composableBuilder(
    column: $table.activeFrom,
    builder: (column) => column,
  );

  GeneratedColumn<String> get activeTo =>
      $composableBuilder(column: $table.activeTo, builder: (column) => column);

  GeneratedColumn<String> get fixedTimes => $composableBuilder(
    column: $table.fixedTimes,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );
}

class $$ReminderSettingsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $ReminderSettingsTable,
          ReminderSettingsRow,
          $$ReminderSettingsTableFilterComposer,
          $$ReminderSettingsTableOrderingComposer,
          $$ReminderSettingsTableAnnotationComposer,
          $$ReminderSettingsTableCreateCompanionBuilder,
          $$ReminderSettingsTableUpdateCompanionBuilder,
          (
            ReminderSettingsRow,
            BaseReferences<
              _$AppDatabase,
              $ReminderSettingsTable,
              ReminderSettingsRow
            >,
          ),
          ReminderSettingsRow,
          PrefetchHooks Function()
        > {
  $$ReminderSettingsTableTableManager(
    _$AppDatabase db,
    $ReminderSettingsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$ReminderSettingsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$ReminderSettingsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$ReminderSettingsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> kind = const Value.absent(),
                Value<bool> enabled = const Value.absent(),
                Value<int?> intervalMin = const Value.absent(),
                Value<String?> activeFrom = const Value.absent(),
                Value<String?> activeTo = const Value.absent(),
                Value<String?> fixedTimes = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => ReminderSettingsCompanion(
                kind: kind,
                enabled: enabled,
                intervalMin: intervalMin,
                activeFrom: activeFrom,
                activeTo: activeTo,
                fixedTimes: fixedTimes,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String kind,
                required bool enabled,
                Value<int?> intervalMin = const Value.absent(),
                Value<String?> activeFrom = const Value.absent(),
                Value<String?> activeTo = const Value.absent(),
                Value<String?> fixedTimes = const Value.absent(),
                required int updatedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => ReminderSettingsCompanion.insert(
                kind: kind,
                enabled: enabled,
                intervalMin: intervalMin,
                activeFrom: activeFrom,
                activeTo: activeTo,
                fixedTimes: fixedTimes,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$ReminderSettingsTable, ReminderSettingsRow>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $ReminderSettingsTable,
                    ReminderSettingsRow
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$ReminderSettingsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $ReminderSettingsTable,
      ReminderSettingsRow,
      $$ReminderSettingsTableFilterComposer,
      $$ReminderSettingsTableOrderingComposer,
      $$ReminderSettingsTableAnnotationComposer,
      $$ReminderSettingsTableCreateCompanionBuilder,
      $$ReminderSettingsTableUpdateCompanionBuilder,
      (
        ReminderSettingsRow,
        BaseReferences<
          _$AppDatabase,
          $ReminderSettingsTable,
          ReminderSettingsRow
        >,
      ),
      ReminderSettingsRow,
      PrefetchHooks Function()
    >;
typedef $$SavedSupplementsTableCreateCompanionBuilder =
    SavedSupplementsCompanion Function({
      required String id,
      required String name,
      Value<double?> defaultAmount,
      Value<String?> defaultUnit,
      Value<double?> fibreG,
      Value<double?> sodiumMg,
      Value<double?> potassiumMg,
      Value<double?> calciumMg,
      Value<double?> magnesiumMg,
      Value<double?> ironMg,
      Value<double?> vitaminAUg,
      Value<double?> vitaminCMg,
      Value<double?> vitaminDUg,
      Value<double?> vitaminEMg,
      Value<double?> vitaminKUg,
      Value<double?> vitaminB6Mg,
      Value<double?> vitaminB12Ug,
      Value<double?> folateUg,
      Value<bool> dailyCheck,
      required int createdAtUtc,
      required int updatedAtUtc,
      Value<int> rowid,
    });
typedef $$SavedSupplementsTableUpdateCompanionBuilder =
    SavedSupplementsCompanion Function({
      Value<String> id,
      Value<String> name,
      Value<double?> defaultAmount,
      Value<String?> defaultUnit,
      Value<double?> fibreG,
      Value<double?> sodiumMg,
      Value<double?> potassiumMg,
      Value<double?> calciumMg,
      Value<double?> magnesiumMg,
      Value<double?> ironMg,
      Value<double?> vitaminAUg,
      Value<double?> vitaminCMg,
      Value<double?> vitaminDUg,
      Value<double?> vitaminEMg,
      Value<double?> vitaminKUg,
      Value<double?> vitaminB6Mg,
      Value<double?> vitaminB12Ug,
      Value<double?> folateUg,
      Value<bool> dailyCheck,
      Value<int> createdAtUtc,
      Value<int> updatedAtUtc,
      Value<int> rowid,
    });

class $$SavedSupplementsTableFilterComposer
    extends Composer<_$AppDatabase, $SavedSupplementsTable> {
  $$SavedSupplementsTableFilterComposer({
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

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get defaultAmount => $composableBuilder(
    column: $table.defaultAmount,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get defaultUnit => $composableBuilder(
    column: $table.defaultUnit,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fibreG => $composableBuilder(
    column: $table.fibreG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calciumMg => $composableBuilder(
    column: $table.calciumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get ironMg => $composableBuilder(
    column: $table.ironMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminDUg => $composableBuilder(
    column: $table.vitaminDUg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminEMg => $composableBuilder(
    column: $table.vitaminEMg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminKUg => $composableBuilder(
    column: $table.vitaminKUg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminB6Mg => $composableBuilder(
    column: $table.vitaminB6Mg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get vitaminB12Ug => $composableBuilder(
    column: $table.vitaminB12Ug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get folateUg => $composableBuilder(
    column: $table.folateUg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get dailyCheck => $composableBuilder(
    column: $table.dailyCheck,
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
}

class $$SavedSupplementsTableOrderingComposer
    extends Composer<_$AppDatabase, $SavedSupplementsTable> {
  $$SavedSupplementsTableOrderingComposer({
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

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get defaultAmount => $composableBuilder(
    column: $table.defaultAmount,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get defaultUnit => $composableBuilder(
    column: $table.defaultUnit,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fibreG => $composableBuilder(
    column: $table.fibreG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get sodiumMg => $composableBuilder(
    column: $table.sodiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calciumMg => $composableBuilder(
    column: $table.calciumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get ironMg => $composableBuilder(
    column: $table.ironMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminDUg => $composableBuilder(
    column: $table.vitaminDUg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminEMg => $composableBuilder(
    column: $table.vitaminEMg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminKUg => $composableBuilder(
    column: $table.vitaminKUg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminB6Mg => $composableBuilder(
    column: $table.vitaminB6Mg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get vitaminB12Ug => $composableBuilder(
    column: $table.vitaminB12Ug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get folateUg => $composableBuilder(
    column: $table.folateUg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get dailyCheck => $composableBuilder(
    column: $table.dailyCheck,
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
}

class $$SavedSupplementsTableAnnotationComposer
    extends Composer<_$AppDatabase, $SavedSupplementsTable> {
  $$SavedSupplementsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<double> get defaultAmount => $composableBuilder(
    column: $table.defaultAmount,
    builder: (column) => column,
  );

  GeneratedColumn<String> get defaultUnit => $composableBuilder(
    column: $table.defaultUnit,
    builder: (column) => column,
  );

  GeneratedColumn<double> get fibreG =>
      $composableBuilder(column: $table.fibreG, builder: (column) => column);

  GeneratedColumn<double> get sodiumMg =>
      $composableBuilder(column: $table.sodiumMg, builder: (column) => column);

  GeneratedColumn<double> get potassiumMg => $composableBuilder(
    column: $table.potassiumMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get calciumMg =>
      $composableBuilder(column: $table.calciumMg, builder: (column) => column);

  GeneratedColumn<double> get magnesiumMg => $composableBuilder(
    column: $table.magnesiumMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get ironMg =>
      $composableBuilder(column: $table.ironMg, builder: (column) => column);

  GeneratedColumn<double> get vitaminAUg => $composableBuilder(
    column: $table.vitaminAUg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminCMg => $composableBuilder(
    column: $table.vitaminCMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminDUg => $composableBuilder(
    column: $table.vitaminDUg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminEMg => $composableBuilder(
    column: $table.vitaminEMg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminKUg => $composableBuilder(
    column: $table.vitaminKUg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminB6Mg => $composableBuilder(
    column: $table.vitaminB6Mg,
    builder: (column) => column,
  );

  GeneratedColumn<double> get vitaminB12Ug => $composableBuilder(
    column: $table.vitaminB12Ug,
    builder: (column) => column,
  );

  GeneratedColumn<double> get folateUg =>
      $composableBuilder(column: $table.folateUg, builder: (column) => column);

  GeneratedColumn<bool> get dailyCheck => $composableBuilder(
    column: $table.dailyCheck,
    builder: (column) => column,
  );

  GeneratedColumn<int> get createdAtUtc => $composableBuilder(
    column: $table.createdAtUtc,
    builder: (column) => column,
  );

  GeneratedColumn<int> get updatedAtUtc => $composableBuilder(
    column: $table.updatedAtUtc,
    builder: (column) => column,
  );
}

class $$SavedSupplementsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $SavedSupplementsTable,
          SavedSupplement,
          $$SavedSupplementsTableFilterComposer,
          $$SavedSupplementsTableOrderingComposer,
          $$SavedSupplementsTableAnnotationComposer,
          $$SavedSupplementsTableCreateCompanionBuilder,
          $$SavedSupplementsTableUpdateCompanionBuilder,
          (
            SavedSupplement,
            BaseReferences<
              _$AppDatabase,
              $SavedSupplementsTable,
              SavedSupplement
            >,
          ),
          SavedSupplement,
          PrefetchHooks Function()
        > {
  $$SavedSupplementsTableTableManager(
    _$AppDatabase db,
    $SavedSupplementsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$SavedSupplementsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$SavedSupplementsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$SavedSupplementsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<double?> defaultAmount = const Value.absent(),
                Value<String?> defaultUnit = const Value.absent(),
                Value<double?> fibreG = const Value.absent(),
                Value<double?> sodiumMg = const Value.absent(),
                Value<double?> potassiumMg = const Value.absent(),
                Value<double?> calciumMg = const Value.absent(),
                Value<double?> magnesiumMg = const Value.absent(),
                Value<double?> ironMg = const Value.absent(),
                Value<double?> vitaminAUg = const Value.absent(),
                Value<double?> vitaminCMg = const Value.absent(),
                Value<double?> vitaminDUg = const Value.absent(),
                Value<double?> vitaminEMg = const Value.absent(),
                Value<double?> vitaminKUg = const Value.absent(),
                Value<double?> vitaminB6Mg = const Value.absent(),
                Value<double?> vitaminB12Ug = const Value.absent(),
                Value<double?> folateUg = const Value.absent(),
                Value<bool> dailyCheck = const Value.absent(),
                Value<int> createdAtUtc = const Value.absent(),
                Value<int> updatedAtUtc = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => SavedSupplementsCompanion(
                id: id,
                name: name,
                defaultAmount: defaultAmount,
                defaultUnit: defaultUnit,
                fibreG: fibreG,
                sodiumMg: sodiumMg,
                potassiumMg: potassiumMg,
                calciumMg: calciumMg,
                magnesiumMg: magnesiumMg,
                ironMg: ironMg,
                vitaminAUg: vitaminAUg,
                vitaminCMg: vitaminCMg,
                vitaminDUg: vitaminDUg,
                vitaminEMg: vitaminEMg,
                vitaminKUg: vitaminKUg,
                vitaminB6Mg: vitaminB6Mg,
                vitaminB12Ug: vitaminB12Ug,
                folateUg: folateUg,
                dailyCheck: dailyCheck,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String name,
                Value<double?> defaultAmount = const Value.absent(),
                Value<String?> defaultUnit = const Value.absent(),
                Value<double?> fibreG = const Value.absent(),
                Value<double?> sodiumMg = const Value.absent(),
                Value<double?> potassiumMg = const Value.absent(),
                Value<double?> calciumMg = const Value.absent(),
                Value<double?> magnesiumMg = const Value.absent(),
                Value<double?> ironMg = const Value.absent(),
                Value<double?> vitaminAUg = const Value.absent(),
                Value<double?> vitaminCMg = const Value.absent(),
                Value<double?> vitaminDUg = const Value.absent(),
                Value<double?> vitaminEMg = const Value.absent(),
                Value<double?> vitaminKUg = const Value.absent(),
                Value<double?> vitaminB6Mg = const Value.absent(),
                Value<double?> vitaminB12Ug = const Value.absent(),
                Value<double?> folateUg = const Value.absent(),
                Value<bool> dailyCheck = const Value.absent(),
                required int createdAtUtc,
                required int updatedAtUtc,
                Value<int> rowid = const Value.absent(),
              }) => SavedSupplementsCompanion.insert(
                id: id,
                name: name,
                defaultAmount: defaultAmount,
                defaultUnit: defaultUnit,
                fibreG: fibreG,
                sodiumMg: sodiumMg,
                potassiumMg: potassiumMg,
                calciumMg: calciumMg,
                magnesiumMg: magnesiumMg,
                ironMg: ironMg,
                vitaminAUg: vitaminAUg,
                vitaminCMg: vitaminCMg,
                vitaminDUg: vitaminDUg,
                vitaminEMg: vitaminEMg,
                vitaminKUg: vitaminKUg,
                vitaminB6Mg: vitaminB6Mg,
                vitaminB12Ug: vitaminB12Ug,
                folateUg: folateUg,
                dailyCheck: dailyCheck,
                createdAtUtc: createdAtUtc,
                updatedAtUtc: updatedAtUtc,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$SavedSupplementsTable, SavedSupplement>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $SavedSupplementsTable,
                    SavedSupplement
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$SavedSupplementsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $SavedSupplementsTable,
      SavedSupplement,
      $$SavedSupplementsTableFilterComposer,
      $$SavedSupplementsTableOrderingComposer,
      $$SavedSupplementsTableAnnotationComposer,
      $$SavedSupplementsTableCreateCompanionBuilder,
      $$SavedSupplementsTableUpdateCompanionBuilder,
      (
        SavedSupplement,
        BaseReferences<_$AppDatabase, $SavedSupplementsTable, SavedSupplement>,
      ),
      SavedSupplement,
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
  $$MealsTableTableManager get meals =>
      $$MealsTableTableManager(_db, _db.meals);
  $$MealItemsTableTableManager get mealItems =>
      $$MealItemsTableTableManager(_db, _db.mealItems);
  $$SavedMealsTableTableManager get savedMeals =>
      $$SavedMealsTableTableManager(_db, _db.savedMeals);
  $$SavedMealItemsTableTableManager get savedMealItems =>
      $$SavedMealItemsTableTableManager(_db, _db.savedMealItems);
  $$NutritionTargetsTableTableManager get nutritionTargets =>
      $$NutritionTargetsTableTableManager(_db, _db.nutritionTargets);
  $$WaterTargetsTableTableManager get waterTargets =>
      $$WaterTargetsTableTableManager(_db, _db.waterTargets);
  $$GlucoseReadingsTableTableManager get glucoseReadings =>
      $$GlucoseReadingsTableTableManager(_db, _db.glucoseReadings);
  $$GlucoseSyncStateTableTableManager get glucoseSyncState =>
      $$GlucoseSyncStateTableTableManager(_db, _db.glucoseSyncState);
  $$ReminderSettingsTableTableManager get reminderSettings =>
      $$ReminderSettingsTableTableManager(_db, _db.reminderSettings);
  $$SavedSupplementsTableTableManager get savedSupplements =>
      $$SavedSupplementsTableTableManager(_db, _db.savedSupplements);
}
