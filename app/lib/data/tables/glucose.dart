import 'package:drift/drift.dart';

import 'common.dart';

/// Glucose readings copied from Apple Health (DESIGN §6.4). They are read-only:
/// nothing in the app changes or deletes one (FR-22), so there are no notes and
/// no "updated" column.
@DataClassName('GlucoseReading')
@TableIndex(name: 'glucose_readings_local_date', columns: {#localDate})
class GlucoseReadings extends Table {
  /// UUID version 4.
  TextColumn get id => text()();

  /// Apple Health's identifier of the reading. Being unique is what makes
  /// duplicates impossible (FR-15).
  TextColumn get healthkitUuid => text().unique()();

  /// When the reading was taken, in milliseconds since 1970-01-01 00:00 UTC.
  IntColumn get occurredAtUtc => integer()();

  // The offset, zone and day come from the phone's time zone at import time
  // (DESIGN §6.6, rule 9).
  IntColumn get utcOffsetMin => integer()();
  TextColumn get timeZone => text()();

  /// The calendar day the reading belongs to, `YYYY-MM-DD`.
  TextColumn get localDate => text()();

  RealColumn get valueMgDl => real()();

  /// The app or device that wrote the reading to Apple Health.
  TextColumn get sourceName => text()();

  TextColumn get source => text().check(
    // ignore: recursive_getters
    source.equals(RecordSource.appleHealth),
  )();

  IntColumn get importedAtUtc => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// How the glucose updates have gone: exactly one row, with `id` = 1
/// (DESIGN §6.4).
@DataClassName('GlucoseSyncStateRow')
class GlucoseSyncState extends Table {
  /// The `id` of the only row.
  static const onlyRowId = 1;

  IntColumn get id => integer().check(
    // ignore: recursive_getters
    id.equals(GlucoseSyncState.onlyRowId),
  )();

  IntColumn get lastAttemptAtUtc => integer().nullable()();
  IntColumn get lastSuccessAtUtc => integer().nullable()();
  IntColumn get newestReadingAtUtc => integer().nullable()();

  /// A technical note about the last failed update, empty after a good one.
  TextColumn get lastError => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
