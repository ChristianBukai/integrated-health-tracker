import 'package:drift/drift.dart';

import 'common.dart';

/// Sleep records (DESIGN §6.4). `occurred_at_utc` and `utc_offset_min` are the
/// start; `local_date` is the date of the end, the wake-up day.
@TableIndex(name: 'sleep_records_local_date', columns: {#localDate})
class SleepRecords extends Table with RecordColumns {
  /// Later than the start, and at most 24 hours later.
  IntColumn get endUtc => integer().check(
    // ignore: recursive_getters
    endUtc.isBiggerThan(occurredAtUtc) &
        // ignore: recursive_getters
        (endUtc - occurredAtUtc).isSmallerOrEqualValue(
          Duration.millisecondsPerDay,
        ),
  )();

  /// Offset from UTC in minutes at the end.
  IntColumn get endUtcOffsetMin => integer()();
}
