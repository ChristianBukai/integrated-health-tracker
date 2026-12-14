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
  final wall = _wallOnly(entered);
  return RecordTime(
    occurredAtUtc: momentOf(wall, clock),
    utcOffsetMin: clock.offsetAt(wall).inMinutes,
    timeZone: await clock.timeZone(),
    localDate: localDateOf(wall),
  );
}

/// The time columns for something that happened at [moment] and comes from
/// outside the app, such as a glucose reading: its offset and day are those of
/// the device's time zone [timeZone] at that moment (DESIGN §6.6, rule 9).
RecordTime recordTimeOfMoment(
  DateTime moment, {
  required String timeZone,
  required Clock clock,
}) {
  final occurredAtUtc = moment.millisecondsSinceEpoch;
  final offset = clock.offsetAtMoment(moment.toUtc()).inMinutes;
  return RecordTime(
    occurredAtUtc: occurredAtUtc,
    utcOffsetMin: offset,
    timeZone: timeZone,
    localDate: localDateOf(wallTimeOf(occurredAtUtc, offset)),
  );
}

/// The moment the wall time [entered] stands for in the device's time zone, in
/// milliseconds since 1970 UTC: the `occurred_at_utc` it would be saved with.
int momentOf(DateTime entered, Clock clock) {
  final wall = _wallOnly(entered);
  return wall.millisecondsSinceEpoch -
      clock.offsetAt(wall).inMinutes * Duration.millisecondsPerMinute;
}

/// The date and time of [entered] alone, held as if they were UTC.
DateTime _wallOnly(DateTime entered) => DateTime.utc(
  entered.year,
  entered.month,
  entered.day,
  entered.hour,
  entered.minute,
  entered.second,
  entered.millisecond,
);

/// The wall time of a stored record, as it was entered (DESIGN §6.6, rule 2).
///
/// It does not depend on the phone's current time zone.
DateTime wallTimeOf(int occurredAtUtc, int utcOffsetMin) =>
    DateTime.fromMillisecondsSinceEpoch(
      occurredAtUtc + utcOffsetMin * Duration.millisecondsPerMinute,
      isUtc: true,
    );

/// The whole minutes from one moment to another, both in milliseconds since
/// 1970 UTC: how long a sleep lasted, whatever the clocks did in between.
int minutesBetween(int startUtc, int endUtc) =>
    (endUtc - startUtc) ~/ Duration.millisecondsPerMinute;

/// Whether two wall times show the same date and time of day, to the minute.
/// An edit that leaves this unchanged keeps the stored time columns.
bool isSameMinute(DateTime a, DateTime b) =>
    a.year == b.year &&
    a.month == b.month &&
    a.day == b.day &&
    a.hour == b.hour &&
    a.minute == b.minute;

/// The `local_date` text, `YYYY-MM-DD`, of a wall time.
String localDateOf(DateTime wallTime) {
  String pad(int number, int width) => number.toString().padLeft(width, '0');
  return '${pad(wallTime.year, 4)}-${pad(wallTime.month, 2)}-'
      '${pad(wallTime.day, 2)}';
}
