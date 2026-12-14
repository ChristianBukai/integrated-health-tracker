import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../models/sync_status.dart';
import '../../platform/healthkit_adapter.dart';
import '../../services/clock.dart';
import '../../services/record_time.dart';
import '../database.dart';
import '../tables/common.dart';
import '../tables/glucose.dart';
import 'repository_support.dart';

/// The only code that reads and writes glucose readings and how their updates
/// have gone.
///
/// Readings are only ever added: there is no way to change or delete one
/// (FR-22). Every write runs in a transaction and fails with [SaveFailed].
class GlucoseRepository {
  GlucoseRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Stores the readings that are not stored yet, all of them or none, and
  /// returns how many were new. One that Apple Health's identifier says is
  /// already there is left exactly as it is (FR-15).
  Future<int> importReadings(List<GlucoseSample> samples) async {
    if (samples.isEmpty) return 0;
    return guardWrite(() async {
      // Asked once, not for each of thousands of readings.
      final timeZone = await _clock.timeZone();
      final importedAt = _clock.now().millisecondsSinceEpoch;
      return _db.transaction(() async {
        final before = await _db.glucoseReadings.count().getSingle();
        await _db.batch(
          (batch) => batch.insertAll(_db.glucoseReadings, [
            for (final sample in samples) _row(sample, timeZone, importedAt),
          ], mode: InsertMode.insertOrIgnore),
        );
        final after = await _db.glucoseReadings.count().getSingle();
        await _writeStatus(
          GlucoseSyncStateCompanion(
            newestReadingAtUtc: Value(await newestReadingAtUtc()),
          ),
        );
        return after - before;
      });
    });
  }

  GlucoseReadingsCompanion _row(
    GlucoseSample sample,
    String timeZone,
    int importedAt,
  ) {
    final time = recordTimeOfMoment(
      sample.time,
      timeZone: timeZone,
      clock: _clock,
    );
    return GlucoseReadingsCompanion.insert(
      id: const Uuid().v4(),
      healthkitUuid: sample.uuid,
      occurredAtUtc: time.occurredAtUtc,
      utcOffsetMin: time.utcOffsetMin,
      timeZone: time.timeZone,
      localDate: time.localDate,
      valueMgDl: sample.mgPerDl,
      sourceName: sample.sourceName,
      source: RecordSource.appleHealth,
      importedAtUtc: importedAt,
    );
  }

  /// When the newest stored reading was taken, in milliseconds since 1970 UTC,
  /// or null if none is stored.
  Future<int?> newestReadingAtUtc() async {
    final newest = _db.glucoseReadings.occurredAtUtc.max();
    final row = await (_db.selectOnly(
      _db.glucoseReadings,
    )..addColumns([newest])).getSingle();
    return row.read(newest);
  }

  /// The readings from the `local_date` [firstDate] to [lastDate], both
  /// included, oldest first. A new list arrives after every change.
  Stream<List<GlucoseReading>> watchInRange(
    String firstDate,
    String lastDate,
  ) =>
      (_db.select(_db.glucoseReadings)
            ..where((row) => row.localDate.isBetweenValues(firstDate, lastDate))
            ..orderBy([
              (row) => OrderingTerm.asc(row.occurredAtUtc),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .watch();

  SimpleSelectStatement<$GlucoseSyncStateTable, GlucoseSyncStateRow>
  get _statusRow =>
      _db.select(_db.glucoseSyncState)
        ..where((row) => row.id.equals(GlucoseSyncState.onlyRowId));

  /// How the updates have gone so far.
  Future<SyncStatus> getStatus() async => _status(await _statusRow.getSingle());

  /// The same, and again after every change.
  Stream<SyncStatus> watchStatus() => _statusRow.watchSingle().map(_status);

  /// Notes that an update starts now.
  Future<void> recordAttempt() => _note(
    () => GlucoseSyncStateCompanion(
      lastAttemptAtUtc: Value(_clock.now().millisecondsSinceEpoch),
    ),
  );

  /// Notes that an update has just finished, with or without new readings.
  Future<void> recordSuccess() => _note(
    () => GlucoseSyncStateCompanion(
      lastSuccessAtUtc: Value(_clock.now().millisecondsSinceEpoch),
      lastError: const Value(null),
    ),
  );

  /// Notes why an update failed. The time of the last good one is kept.
  Future<void> recordFailure(String error) =>
      _note(() => GlucoseSyncStateCompanion(lastError: Value(error)));

  Future<void> _note(GlucoseSyncStateCompanion Function() changes) =>
      guardWrite(() => _db.transaction(() => _writeStatus(changes())));

  Future<void> _writeStatus(GlucoseSyncStateCompanion changes) => (_db.update(
    _db.glucoseSyncState,
  )..where((row) => row.id.equals(GlucoseSyncState.onlyRowId))).write(changes);

  static SyncStatus _status(GlucoseSyncStateRow row) => SyncStatus(
    lastAttemptAtUtc: row.lastAttemptAtUtc,
    lastSuccessAtUtc: row.lastSuccessAtUtc,
    newestReadingAtUtc: row.newestReadingAtUtc,
    lastError: row.lastError,
  );
}
