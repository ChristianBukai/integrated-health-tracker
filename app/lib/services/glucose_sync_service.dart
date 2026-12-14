import '../data/repositories/glucose_repository.dart';
import '../models/sync_status.dart';
import '../platform/healthkit_adapter.dart';
import 'clock.dart';

/// Copies glucose readings from Apple Health into the database (DESIGN §10).
///
/// It only reads from Apple Health, and only adds to the database: a failed
/// update never changes or removes a stored reading. An update never asks for
/// permission by itself; only [requestReadAccess] does. iOS does not say
/// whether reading was allowed, so "no readings" is an ordinary, successful
/// answer.
class GlucoseSyncService {
  GlucoseSyncService(this._adapter, this._repository, this._clock);

  /// Only readings from this source are kept (`docs/spikes/SPIKE-01.md`).
  static const glucoseSource = 'Dexcom G6';

  /// How far back the first import goes.
  static const initialPeriod = Duration(days: 90);

  /// The most that is read and saved in one go.
  static const batchLength = Duration(days: 7);

  /// How far before the newest stored reading a refresh starts again, to pick
  /// up readings that reached Apple Health late.
  static const refreshOverlap = Duration(hours: 48);

  final HealthKitAdapter _adapter;
  final GlucoseRepository _repository;
  final Clock _clock;

  /// The update that was asked for last, while there has been one.
  Future<void>? _last;

  /// Whether there is an Apple Health to connect to (iOS only).
  bool get isAvailable => _adapter.isAvailable;

  /// True while iOS is being asked for permission.
  bool get isAskingForAccess => _isAsking;
  bool _isAsking = false;

  /// Asks iOS for permission to read blood glucose, and nothing else.
  ///
  /// True means only that the request finished, not that reading was allowed.
  /// False means it did not finish, or there is no Apple Health.
  Future<bool> requestReadAccess() async {
    _isAsking = true;
    try {
      return await _adapter.requestReadAccess();
    } finally {
      _isAsking = false;
    }
  }

  /// Imports the readings of the last 90 days and returns how many were new.
  ///
  /// If it fails, the error is noted in the status and passed on. The batches
  /// saved until then are kept, and running it or [refresh] again fetches the
  /// rest. Off iOS it does nothing.
  Future<int> initialImport() => _inTurn(() async {
    if (!_adapter.isAvailable) return 0;
    return _update(() async => _clock.now().subtract(initialPeriod));
  });

  /// Fetches what is new and returns the status afterwards. If no reading is
  /// stored yet, this is the first import.
  ///
  /// It does not throw when the update fails: the returned status says so. Off
  /// iOS it does nothing.
  Future<SyncStatus> refresh() => _inTurn(() async {
    if (!_adapter.isAvailable) return _repository.getStatus();
    try {
      await _update(_refreshStart);
    } catch (error) {
      final status = await _repository.getStatus();
      // Also right if the failure could not be noted in the database.
      return SyncStatus(
        lastAttemptAtUtc: status.lastAttemptAtUtc,
        lastSuccessAtUtc: status.lastSuccessAtUtc,
        newestReadingAtUtc: status.newestReadingAtUtc,
        lastError: '$error',
      );
    }
    return _repository.getStatus();
  });

  Future<DateTime> _refreshStart() async {
    final now = _clock.now();
    final newest = await _repository.newestReadingAtUtc();
    if (newest == null) return now.subtract(initialPeriod);
    final time = DateTime.fromMillisecondsSinceEpoch(newest, isUtc: true);
    // A reading from "the future" (the phone's clock was changed) must not
    // leave nothing to ask for.
    return (time.isAfter(now) ? now : time).subtract(refreshOverlap);
  }

  /// Reads and saves everything from the time [start] gives until now, oldest
  /// first, in batches. Returns how many readings were new.
  ///
  /// Oldest first matters: after a failure, everything that is still missing
  /// is newer than the newest stored reading, so a refresh fetches it.
  Future<int> _update(Future<DateTime> Function() start) async {
    try {
      await _repository.recordAttempt();
      var from = await start();
      final now = _clock.now();
      var imported = 0;
      while (from.isBefore(now)) {
        var to = from.add(batchLength);
        if (to.isAfter(now)) to = now;
        final samples = await _adapter.readGlucose(from, to);
        imported += await _repository.importReadings([
          for (final sample in samples)
            if (sample.sourceName == glucoseSource) sample,
        ]);
        from = to;
      }
      await _repository.recordSuccess();
      return imported;
    } catch (error) {
      try {
        await _repository.recordFailure('$error');
      } catch (_) {
        // The first error is the one to report.
      }
      rethrow;
    }
  }

  /// Runs [update] after the one already under way, so that two never run at
  /// once (for example the first import and a refresh on return to the app).
  Future<T> _inTurn<T>(Future<T> Function() update) {
    final previous = _last;
    final result = previous == null ? update() : previous.then((_) => update());
    _last = result.then<void>((_) {}, onError: (Object _) {});
    return result;
  }
}
