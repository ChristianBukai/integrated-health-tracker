import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../services/clock.dart';
import '../../services/record_time.dart';
import '../database.dart';
import '../tables/common.dart';
import 'repository_support.dart';

/// The only code that reads and writes insulin events.
///
/// It stores what the user typed and nothing else: no amount is ever worked
/// out or filled in (FR-35).
///
/// Every write runs in a transaction and fails with [SaveFailed].
/// An `enteredTime` is the wall time the user chose (see [Clock]).
class InsulinRepository {
  InsulinRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Saves a new event and returns it as stored.
  Future<InsulinEvent> save({
    required DateTime enteredTime,
    required double units,
    String? insulinType,
    String? notes,
  }) => guardWrite(
    () => _db.transaction(() async {
      final time = await recordTimeFor(enteredTime, _clock);
      final now = _clock.now().millisecondsSinceEpoch;
      return _db
          .into(_db.insulinEvents)
          .insertReturning(
            InsulinEventsCompanion.insert(
              id: const Uuid().v4(),
              occurredAtUtc: time.occurredAtUtc,
              utcOffsetMin: time.utcOffsetMin,
              timeZone: time.timeZone,
              localDate: time.localDate,
              createdAtUtc: now,
              updatedAtUtc: now,
              source: RecordSource.manual,
              notes: Value(trimmedOrNull(notes)),
              units: units,
              insulinType: Value(trimmedOrNull(insulinType)),
            ),
          );
    }),
  );

  /// Replaces the values of the event [id] and returns it as stored. The time
  /// is kept if it was left as it was (see [changedRecordTime]).
  Future<InsulinEvent> update(
    String id, {
    required DateTime enteredTime,
    required double units,
    String? insulinType,
    String? notes,
  }) => guardWrite(
    () => _db.transaction(() async {
      final stored = await getById(id);
      if (stored == null) throw StateError('No insulin event to update.');
      final time = await changedRecordTime(
        enteredTime,
        occurredAtUtc: stored.occurredAtUtc,
        utcOffsetMin: stored.utcOffsetMin,
        clock: _clock,
      );
      final rows = await (_db.update(_db.insulinEvents)..where(_hasId(id)))
          .writeReturning(
            InsulinEventsCompanion(
              occurredAtUtc: Value.absentIfNull(time?.occurredAtUtc),
              utcOffsetMin: Value.absentIfNull(time?.utcOffsetMin),
              timeZone: Value.absentIfNull(time?.timeZone),
              localDate: Value.absentIfNull(time?.localDate),
              updatedAtUtc: Value(_clock.now().millisecondsSinceEpoch),
              notes: Value(trimmedOrNull(notes)),
              units: Value(units),
              insulinType: Value(trimmedOrNull(insulinType)),
            ),
          );
      return rows.single;
    }),
  );

  /// Removes the event [id]. Nothing happens if it is already gone.
  Future<void> delete(String id) => guardWrite(
    () => _db.transaction(() async {
      await (_db.delete(_db.insulinEvents)..where(_hasId(id))).go();
    }),
  );

  /// The event [id], or null if there is none.
  Future<InsulinEvent?> getById(String id) =>
      (_db.select(_db.insulinEvents)..where(_hasId(id))).getSingleOrNull();

  /// The event [id], or null once there is none. A new value arrives after
  /// every change.
  Stream<InsulinEvent?> watchById(String id) =>
      (_db.select(_db.insulinEvents)..where(_hasId(id))).watchSingleOrNull();

  /// The events of one `local_date`, oldest first (DESIGN §6.6, rule 4).
  /// A new list arrives after every change.
  Stream<List<InsulinEvent>> watchByDate(String localDate) =>
      (_db.select(_db.insulinEvents)
            ..where((row) => row.localDate.equals(localDate))
            ..orderBy([
              (row) => OrderingTerm.asc(row.occurredAtUtc),
              (row) => OrderingTerm.asc(row.createdAtUtc),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .watch();

  Expression<bool> Function($InsulinEventsTable) _hasId(String id) =>
      (row) => row.id.equals(id);
}
