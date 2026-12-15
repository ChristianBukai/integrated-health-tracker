import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../services/clock.dart';
import '../../services/record_time.dart';
import '../database.dart';
import '../tables/common.dart';
import 'repository_support.dart';

/// The only code that reads and writes water entries.
///
/// Every write runs in a transaction and fails with [SaveFailed].
/// An `enteredTime` is the wall time the user chose (see [Clock]).
class WaterRepository {
  WaterRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Saves a new entry and returns it as stored.
  Future<WaterIntake> save({
    required DateTime enteredTime,
    required int amountMl,
    String? notes,
  }) => guardWrite(
    () => _db.transaction(() async {
      final time = await recordTimeFor(enteredTime, _clock);
      final now = _clock.now().millisecondsSinceEpoch;
      return _db
          .into(_db.waterIntakes)
          .insertReturning(
            WaterIntakesCompanion.insert(
              id: const Uuid().v4(),
              occurredAtUtc: time.occurredAtUtc,
              utcOffsetMin: time.utcOffsetMin,
              timeZone: time.timeZone,
              localDate: time.localDate,
              createdAtUtc: now,
              updatedAtUtc: now,
              source: RecordSource.manual,
              notes: Value(trimmedOrNull(notes)),
              amountMl: amountMl,
            ),
          );
    }),
  );

  /// Replaces the values of the entry [id] and returns it as stored. The time
  /// is kept if it was left as it was (see [changedRecordTime]).
  Future<WaterIntake> update(
    String id, {
    required DateTime enteredTime,
    required int amountMl,
    String? notes,
  }) => guardWrite(
    () => _db.transaction(() async {
      final stored = await getById(id);
      if (stored == null) throw StateError('No water entry to update.');
      final time = await changedRecordTime(
        enteredTime,
        occurredAtUtc: stored.occurredAtUtc,
        utcOffsetMin: stored.utcOffsetMin,
        clock: _clock,
      );
      final rows = await (_db.update(_db.waterIntakes)..where(_hasId(id)))
          .writeReturning(
            WaterIntakesCompanion(
              occurredAtUtc: Value.absentIfNull(time?.occurredAtUtc),
              utcOffsetMin: Value.absentIfNull(time?.utcOffsetMin),
              timeZone: Value.absentIfNull(time?.timeZone),
              localDate: Value.absentIfNull(time?.localDate),
              updatedAtUtc: Value(_clock.now().millisecondsSinceEpoch),
              notes: Value(trimmedOrNull(notes)),
              amountMl: Value(amountMl),
            ),
          );
      return rows.single;
    }),
  );

  /// Removes the entry [id]. Nothing happens if it is already gone.
  Future<void> delete(String id) => guardWrite(
    () => _db.transaction(() async {
      await (_db.delete(_db.waterIntakes)..where(_hasId(id))).go();
    }),
  );

  /// The entry [id], or null if there is none.
  Future<WaterIntake?> getById(String id) =>
      (_db.select(_db.waterIntakes)..where(_hasId(id))).getSingleOrNull();

  /// The entry [id], or null once there is none. A new value arrives after
  /// every change.
  Stream<WaterIntake?> watchById(String id) =>
      (_db.select(_db.waterIntakes)..where(_hasId(id))).watchSingleOrNull();

  /// The entries of one `local_date`, oldest first (DESIGN §6.6, rule 4).
  /// A new list arrives after every change.
  Stream<List<WaterIntake>> watchByDate(String localDate) =>
      (_db.select(_db.waterIntakes)
            ..where((row) => row.localDate.equals(localDate))
            ..orderBy([
              (row) => OrderingTerm.asc(row.occurredAtUtc),
              (row) => OrderingTerm.asc(row.createdAtUtc),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .watch();

  /// The entries from the `local_date` [from] to [to], both included, oldest
  /// first. A new list arrives after every change. Used by the summaries.
  Stream<List<WaterIntake>> watchByDateRange(String from, String to) =>
      (_db.select(_db.waterIntakes)
            ..where((row) => row.localDate.isBetweenValues(from, to))
            ..orderBy([
              (row) => OrderingTerm.asc(row.occurredAtUtc),
              (row) => OrderingTerm.asc(row.createdAtUtc),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .watch();

  Expression<bool> Function($WaterIntakesTable) _hasId(String id) =>
      (row) => row.id.equals(id);
}
