import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../services/clock.dart';
import '../../services/record_time.dart';
import '../database.dart';
import '../tables/common.dart';
import 'repository_support.dart';

/// The only code that reads and writes exercise sessions.
///
/// Every write runs in a transaction and fails with [SaveFailed].
/// An `enteredTime` is the wall time the user chose (see [Clock]); for a
/// session it is the start. The allowed values of `activityType` and
/// `intensity` are in `tables/exercise.dart`.
class ExerciseRepository {
  ExerciseRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Saves a new session and returns it as stored.
  Future<ExerciseSession> save({
    required DateTime enteredTime,
    required String activityType,
    required int durationMin,
    String? customName,
    String? intensity,
    String? notes,
  }) => guardWrite(
    () => _db.transaction(() async {
      final time = await recordTimeFor(enteredTime, _clock);
      final now = _clock.now().millisecondsSinceEpoch;
      return _db
          .into(_db.exerciseSessions)
          .insertReturning(
            ExerciseSessionsCompanion.insert(
              id: const Uuid().v4(),
              occurredAtUtc: time.occurredAtUtc,
              utcOffsetMin: time.utcOffsetMin,
              timeZone: time.timeZone,
              localDate: time.localDate,
              createdAtUtc: now,
              updatedAtUtc: now,
              source: RecordSource.manual,
              notes: Value(trimmedOrNull(notes)),
              activityType: activityType,
              customName: Value(trimmedOrNull(customName)),
              durationMin: durationMin,
              intensity: Value(intensity),
            ),
          );
    }),
  );

  /// Replaces the values of the session [id] and returns it as stored. The time
  /// is kept if it was left as it was (see [changedRecordTime]).
  Future<ExerciseSession> update(
    String id, {
    required DateTime enteredTime,
    required String activityType,
    required int durationMin,
    String? customName,
    String? intensity,
    String? notes,
  }) => guardWrite(
    () => _db.transaction(() async {
      final stored = await getById(id);
      if (stored == null) throw StateError('No exercise session to update.');
      final time = await changedRecordTime(
        enteredTime,
        occurredAtUtc: stored.occurredAtUtc,
        utcOffsetMin: stored.utcOffsetMin,
        clock: _clock,
      );
      final rows = await (_db.update(_db.exerciseSessions)..where(_hasId(id)))
          .writeReturning(
            ExerciseSessionsCompanion(
              occurredAtUtc: Value.absentIfNull(time?.occurredAtUtc),
              utcOffsetMin: Value.absentIfNull(time?.utcOffsetMin),
              timeZone: Value.absentIfNull(time?.timeZone),
              localDate: Value.absentIfNull(time?.localDate),
              updatedAtUtc: Value(_clock.now().millisecondsSinceEpoch),
              notes: Value(trimmedOrNull(notes)),
              activityType: Value(activityType),
              customName: Value(trimmedOrNull(customName)),
              durationMin: Value(durationMin),
              intensity: Value(intensity),
            ),
          );
      return rows.single;
    }),
  );

  /// Removes the session [id]. Nothing happens if it is already gone.
  Future<void> delete(String id) => guardWrite(
    () => _db.transaction(() async {
      await (_db.delete(_db.exerciseSessions)..where(_hasId(id))).go();
    }),
  );

  /// The session [id], or null if there is none.
  Future<ExerciseSession?> getById(String id) =>
      (_db.select(_db.exerciseSessions)..where(_hasId(id))).getSingleOrNull();

  /// The session [id], or null once there is none. A new value arrives after
  /// every change.
  Stream<ExerciseSession?> watchById(String id) =>
      (_db.select(_db.exerciseSessions)..where(_hasId(id))).watchSingleOrNull();

  /// The sessions of one `local_date`, oldest first (DESIGN §6.6, rule 4).
  /// A new list arrives after every change.
  Stream<List<ExerciseSession>> watchByDate(String localDate) =>
      (_db.select(_db.exerciseSessions)
            ..where((row) => row.localDate.equals(localDate))
            ..orderBy([
              (row) => OrderingTerm.asc(row.occurredAtUtc),
              (row) => OrderingTerm.asc(row.createdAtUtc),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .watch();

  /// The sessions from the `local_date` [from] to [to], both included, oldest
  /// first. A new list arrives after every change. Used by the summaries.
  Stream<List<ExerciseSession>> watchByDateRange(String from, String to) =>
      (_db.select(_db.exerciseSessions)
            ..where((row) => row.localDate.isBetweenValues(from, to))
            ..orderBy([
              (row) => OrderingTerm.asc(row.occurredAtUtc),
              (row) => OrderingTerm.asc(row.createdAtUtc),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .watch();

  Expression<bool> Function($ExerciseSessionsTable) _hasId(String id) =>
      (row) => row.id.equals(id);
}
