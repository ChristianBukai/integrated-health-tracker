import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../services/clock.dart';
import '../../services/record_time.dart';
import '../database.dart';
import '../tables/common.dart';
import 'repository_support.dart';

/// The only code that reads and writes sleep records.
///
/// Every write runs in a transaction and fails with [SaveFailed].
/// `enteredStart` and `enteredEnd` are the wall times the user chose (see
/// [Clock]). The record belongs to the day of its end (DESIGN §6.4).
class SleepRepository {
  SleepRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Saves a new record and returns it as stored.
  Future<SleepRecord> save({
    required DateTime enteredStart,
    required DateTime enteredEnd,
    String? notes,
  }) => guardWrite(
    () => _db.transaction(() async {
      final start = await recordTimeFor(enteredStart, _clock);
      final end = await recordTimeFor(enteredEnd, _clock);
      final now = _clock.now().millisecondsSinceEpoch;
      return _db
          .into(_db.sleepRecords)
          .insertReturning(
            SleepRecordsCompanion.insert(
              id: const Uuid().v4(),
              occurredAtUtc: start.occurredAtUtc,
              utcOffsetMin: start.utcOffsetMin,
              timeZone: start.timeZone,
              localDate: end.localDate,
              createdAtUtc: now,
              updatedAtUtc: now,
              source: RecordSource.manual,
              notes: Value(trimmedOrNull(notes)),
              endUtc: end.occurredAtUtc,
              endUtcOffsetMin: end.utcOffsetMin,
            ),
          );
    }),
  );

  /// Replaces the values of the record [id] and returns it as stored. The start
  /// and the end are each kept if they were left as they were (see
  /// [changedRecordTime]).
  Future<SleepRecord> update(
    String id, {
    required DateTime enteredStart,
    required DateTime enteredEnd,
    String? notes,
  }) => guardWrite(
    () => _db.transaction(() async {
      final stored = await getById(id);
      if (stored == null) throw StateError('No sleep record to update.');
      final start = await changedRecordTime(
        enteredStart,
        occurredAtUtc: stored.occurredAtUtc,
        utcOffsetMin: stored.utcOffsetMin,
        clock: _clock,
      );
      final end = await changedRecordTime(
        enteredEnd,
        occurredAtUtc: stored.endUtc,
        utcOffsetMin: stored.endUtcOffsetMin,
        clock: _clock,
      );
      final rows = await (_db.update(_db.sleepRecords)..where(_hasId(id)))
          .writeReturning(
            SleepRecordsCompanion(
              occurredAtUtc: Value.absentIfNull(start?.occurredAtUtc),
              utcOffsetMin: Value.absentIfNull(start?.utcOffsetMin),
              timeZone: Value.absentIfNull(start?.timeZone),
              // The day is the day of the end.
              localDate: Value.absentIfNull(end?.localDate),
              endUtc: Value.absentIfNull(end?.occurredAtUtc),
              endUtcOffsetMin: Value.absentIfNull(end?.utcOffsetMin),
              updatedAtUtc: Value(_clock.now().millisecondsSinceEpoch),
              notes: Value(trimmedOrNull(notes)),
            ),
          );
      return rows.single;
    }),
  );

  /// Removes the record [id]. Nothing happens if it is already gone.
  Future<void> delete(String id) => guardWrite(
    () => _db.transaction(() async {
      await (_db.delete(_db.sleepRecords)..where(_hasId(id))).go();
    }),
  );

  /// The records that share some time with the span from [startUtc] to
  /// [endUtc], in milliseconds since 1970 UTC. One that only touches it, ending
  /// as it starts or starting as it ends, does not count.
  ///
  /// The record [exceptId] is left out, for checking a change to it. It is
  /// asked before saving, so it fails with [SaveFailed] like a write.
  Future<List<SleepRecord>> overlapping(
    int startUtc,
    int endUtc, {
    String? exceptId,
  }) => guardWrite(
    () => _db.transaction(() {
      final query = _db.select(_db.sleepRecords)
        ..where(
          (row) =>
              row.occurredAtUtc.isSmallerThanValue(endUtc) &
              row.endUtc.isBiggerThanValue(startUtc),
        );
      if (exceptId != null) {
        query.where((row) => row.id.equals(exceptId).not());
      }
      return query.get();
    }),
  );

  /// The record [id], or null if there is none.
  Future<SleepRecord?> getById(String id) =>
      (_db.select(_db.sleepRecords)..where(_hasId(id))).getSingleOrNull();

  /// The record [id], or null once there is none. A new value arrives after
  /// every change.
  Stream<SleepRecord?> watchById(String id) =>
      (_db.select(_db.sleepRecords)..where(_hasId(id))).watchSingleOrNull();

  /// The records that ended on one `local_date`, the earliest end first
  /// (DESIGN §6.6, rule 4). A new list arrives after every change.
  Stream<List<SleepRecord>> watchByDate(String localDate) =>
      (_db.select(_db.sleepRecords)
            ..where((row) => row.localDate.equals(localDate))
            ..orderBy([
              (row) => OrderingTerm.asc(row.endUtc),
              (row) => OrderingTerm.asc(row.createdAtUtc),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .watch();

  /// The records, by the day they ended, from the `local_date` [from] to [to], both included, oldest
  /// first. A new list arrives after every change. Used by the summaries.
  Stream<List<SleepRecord>> watchByDateRange(String from, String to) =>
      (_db.select(_db.sleepRecords)
            ..where((row) => row.localDate.isBetweenValues(from, to))
            ..orderBy([
              (row) => OrderingTerm.asc(row.endUtc),
              (row) => OrderingTerm.asc(row.createdAtUtc),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .watch();

  Expression<bool> Function($SleepRecordsTable) _hasId(String id) =>
      (row) => row.id.equals(id);
}
