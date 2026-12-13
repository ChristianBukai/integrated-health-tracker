import 'package:drift/drift.dart';

/// The allowed values of the `source` column (DESIGN §6.2).
abstract final class RecordSource {
  static const manual = 'manual';
  static const appleHealth = 'apple_health';
}

/// The columns that every manual record table has (DESIGN §6.2).
///
/// Times ending in `Utc` are milliseconds since 1970-01-01 00:00 UTC. How the
/// four time columns are calculated is in `services/record_time.dart`.
mixin RecordColumns on Table {
  /// UUID version 4.
  TextColumn get id => text()();

  /// When it happened (for sleep: the start).
  IntColumn get occurredAtUtc => integer()();

  /// Offset from UTC in minutes at that moment.
  IntColumn get utcOffsetMin => integer()();

  /// IANA name of the phone's time zone.
  TextColumn get timeZone => text()();

  /// The calendar day the record belongs to, `YYYY-MM-DD`.
  TextColumn get localDate => text()();

  IntColumn get createdAtUtc => integer()();
  IntColumn get updatedAtUtc => integer()();

  TextColumn get source => text().check(
    // drift's way of writing a CHECK constraint on the column itself.
    // ignore: recursive_getters
    source.isIn(const [RecordSource.manual, RecordSource.appleHealth]),
  )();

  TextColumn get notes => text().nullable().check(
    // ignore: recursive_getters
    notes.length.isSmallerOrEqualValue(500),
  )();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
