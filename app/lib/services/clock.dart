import 'package:flutter_timezone/flutter_timezone.dart';

/// Supplies "now" and the device time zone, so tests can fix both (DESIGN §3).
///
/// A **wall time** is what a clock on the wall shows: a date and a time of day
/// without saying in which time zone. Only its year, month, day, hour, minute,
/// second and millisecond mean anything.
abstract interface class Clock {
  /// The current moment, in UTC.
  DateTime now();

  /// The current wall time on the device.
  DateTime localNow();

  /// The offset from UTC that the device's time zone has at [wallTime],
  /// including daylight saving.
  Duration offsetAt(DateTime wallTime);

  /// The offset from UTC that the device's time zone has at the moment
  /// [momentUtc]. Unlike [offsetAt] this is never ambiguous, also in the hour
  /// that daylight saving repeats.
  Duration offsetAtMoment(DateTime momentUtc);

  /// The IANA name of the device's time zone, for example `Europe/Bratislava`.
  Future<String> timeZone();
}

/// The real clock: the phone's own time and time zone.
class SystemClock implements Clock {
  const SystemClock();

  @override
  DateTime now() => DateTime.now().toUtc();

  @override
  DateTime localNow() => DateTime.now();

  @override
  Duration offsetAt(DateTime wallTime) => DateTime(
    wallTime.year,
    wallTime.month,
    wallTime.day,
    wallTime.hour,
    wallTime.minute,
    wallTime.second,
    wallTime.millisecond,
  ).timeZoneOffset;

  @override
  Duration offsetAtMoment(DateTime momentUtc) =>
      DateTime.fromMillisecondsSinceEpoch(momentUtc.millisecondsSinceEpoch)
          .timeZoneOffset;

  // Asked every time, because the phone's time zone can change while the app
  // is open.
  @override
  Future<String> timeZone() async =>
      (await FlutterTimezone.getLocalTimezone()).identifier;
}
