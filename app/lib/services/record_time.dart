import 'clock.dart';

/// The four time columns of a record (DESIGN §6.2, §6.6).
class RecordTime {
  const RecordTime({
    required this.occurredAtUtc,
    required this.utcOffsetMin,
    required this.timeZone,
    required this.localDate,
  });

  /// Milliseconds since 1970-01-01 00:00 UTC.
  final int occurredAtUtc;

  /// Offset from UTC in minutes at that moment.
  final int utcOffsetMin;

  /// IANA time-zone name.
  final String timeZone;

  /// The entered date, `YYYY-MM-DD`.
  final String localDate;
}

/// Calculates the time columns for the wall time the user [entered]
/// (DESIGN §6.6, rule 1).
///
/// [entered] is a wall time (see [Clock]): pass what the user picked, or
/// `clock.localNow()` for "now", never `clock.now()`.
///
/// The stored moment plus the stored offset always gives back exactly the
/// entered date and time, also in the hours that daylight saving skips or
/// repeats.
Future<RecordTime> recordTimeFor(DateTime entered, Clock clock) async {
  final wall = DateTime.utc(
    entered.year,
    entered.month,
    entered.day,
    entered.hour,
    entered.minute,
    entered.second,
    entered.millisecond,
  );
  final offsetMin = clock.offsetAt(wall).inMinutes;
  return RecordTime(
    occurredAtUtc:
        wall.millisecondsSinceEpoch -
        offsetMin * Duration.millisecondsPerMinute,
    utcOffsetMin: offsetMin,
    timeZone: await clock.timeZone(),
    localDate: localDateOf(wall),
  );
}

/// The wall time of a stored record, as it was entered (DESIGN §6.6, rule 2).
///
/// It does not depend on the phone's current time zone.
DateTime wallTimeOf(int occurredAtUtc, int utcOffsetMin) =>
    DateTime.fromMillisecondsSinceEpoch(
      occurredAtUtc + utcOffsetMin * Duration.millisecondsPerMinute,
      isUtc: true,
    );

/// The `local_date` text, `YYYY-MM-DD`, of a wall time.
String localDateOf(DateTime wallTime) {
  String pad(int number, int width) => number.toString().padLeft(width, '0');
  return '${pad(wallTime.year, 4)}-${pad(wallTime.month, 2)}-'
      '${pad(wallTime.day, 2)}';
}
