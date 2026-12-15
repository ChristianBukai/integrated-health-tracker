import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../services/clock.dart';
import '../../services/record_time.dart';
import '../database.dart';
import '../tables/common.dart';
import 'repository_support.dart';

/// The only code that reads and writes weights.
///
/// Weights go in and come out in kg, stored rounded to 2 decimals
/// (DESIGN §6.4). Every write runs in a transaction and fails with
/// [SaveFailed]. An `enteredTime` is the wall time the user chose (see
/// [Clock]).
class WeightRepository {
  WeightRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Saves a new weight and returns it as stored.
  Future<WeightMeasurement> save({
    required DateTime enteredTime,
    required double weightKg,
    String? notes,
  }) => guardWrite(
    () => _db.transaction(() async {
      final time = await recordTimeFor(enteredTime, _clock);
      final now = _clock.now().millisecondsSinceEpoch;
      return _db
          .into(_db.weightMeasurements)
          .insertReturning(
            WeightMeasurementsCompanion.insert(
              id: const Uuid().v4(),
              occurredAtUtc: time.occurredAtUtc,
              utcOffsetMin: time.utcOffsetMin,
              timeZone: time.timeZone,
              localDate: time.localDate,
              createdAtUtc: now,
              updatedAtUtc: now,
              source: RecordSource.manual,
              notes: Value(trimmedOrNull(notes)),
              weightKg: _twoDecimals(weightKg),
            ),
          );
    }),
  );

  /// Replaces the values of the weight [id] and returns it as stored. The time
  /// is kept if it was left as it was (see [changedRecordTime]).
  Future<WeightMeasurement> update(
    String id, {
    required DateTime enteredTime,
    required double weightKg,
    String? notes,
  }) => guardWrite(
    () => _db.transaction(() async {
      final stored = await getById(id);
      if (stored == null) throw StateError('No weight to update.');
      final time = await changedRecordTime(
        enteredTime,
        occurredAtUtc: stored.occurredAtUtc,
        utcOffsetMin: stored.utcOffsetMin,
        clock: _clock,
      );
      final rows = await (_db.update(_db.weightMeasurements)..where(_hasId(id)))
          .writeReturning(
            WeightMeasurementsCompanion(
              occurredAtUtc: Value.absentIfNull(time?.occurredAtUtc),
              utcOffsetMin: Value.absentIfNull(time?.utcOffsetMin),
              timeZone: Value.absentIfNull(time?.timeZone),
              localDate: Value.absentIfNull(time?.localDate),
              updatedAtUtc: Value(_clock.now().millisecondsSinceEpoch),
              notes: Value(trimmedOrNull(notes)),
              weightKg: Value(_twoDecimals(weightKg)),
            ),
          );
      return rows.single;
    }),
  );

  /// Removes the weight [id]. Nothing happens if it is already gone.
  Future<void> delete(String id) => guardWrite(
    () => _db.transaction(() async {
      await (_db.delete(_db.weightMeasurements)..where(_hasId(id))).go();
    }),
  );

  /// The weight [id], or null if there is none.
  Future<WeightMeasurement?> getById(String id) =>
      (_db.select(_db.weightMeasurements)..where(_hasId(id))).getSingleOrNull();

  /// The weight [id], or null once there is none. A new value arrives after
  /// every change.
  Stream<WeightMeasurement?> watchById(String id) => (_db.select(
    _db.weightMeasurements,
  )..where(_hasId(id))).watchSingleOrNull();

  /// The weights of one `local_date`, oldest first (DESIGN §6.6, rule 4).
  /// A new list arrives after every change.
  Stream<List<WeightMeasurement>> watchByDate(String localDate) =>
      (_db.select(_db.weightMeasurements)
            ..where((row) => row.localDate.equals(localDate))
            ..orderBy([
              (row) => OrderingTerm.asc(row.occurredAtUtc),
              (row) => OrderingTerm.asc(row.createdAtUtc),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .watch();

  /// Every weight, newest first (AC-18.4). A new list arrives after every
  /// change.
  Stream<List<WeightMeasurement>> watchAll() =>
      (_db.select(_db.weightMeasurements)..orderBy([
            (row) => OrderingTerm.desc(row.occurredAtUtc),
            (row) => OrderingTerm.desc(row.createdAtUtc),
            (row) => OrderingTerm.desc(row.id),
          ]))
          .watch();

  /// The weights from the `local_date` [from] to [to], both included, oldest
  /// first. A new list arrives after every change. Used by the summaries.
  Stream<List<WeightMeasurement>> watchByDateRange(String from, String to) =>
      (_db.select(_db.weightMeasurements)
            ..where((row) => row.localDate.isBetweenValues(from, to))
            ..orderBy([
              (row) => OrderingTerm.asc(row.occurredAtUtc),
              (row) => OrderingTerm.asc(row.createdAtUtc),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .watch();

  static double _twoDecimals(double kg) => (kg * 100).round() / 100;

  Expression<bool> Function($WeightMeasurementsTable) _hasId(String id) =>
      (row) => row.id.equals(id);
}
