import 'package:integrated_health_tracker/services/clock.dart';

/// The time zones tests can use. Both follow the EU daylight-saving rule.
enum TestZone {
  bratislava('Europe/Bratislava', Duration(hours: 1)),
  london('Europe/London', Duration.zero);

  const TestZone(this.ianaName, this.winterOffset);

  final String ianaName;
  final Duration winterOffset;

  Duration get summerOffset => winterOffset + const Duration(hours: 1);

  /// The offset at a moment in time. Summer time lasts from the last Sunday of
  /// March to the last Sunday of October, switching at 01:00 UTC.
  Duration offsetAtMoment(DateTime momentUtc) {
    final start = _lastSundayAtOne(momentUtc.year, DateTime.march);
    final end = _lastSundayAtOne(momentUtc.year, DateTime.october);
    final isSummer = !momentUtc.isBefore(start) && momentUtc.isBefore(end);
    return isSummer ? summerOffset : winterOffset;
  }

  static DateTime _lastSundayAtOne(int year, int month) {
    final lastDay = DateTime.utc(year, month + 1, 0);
    return DateTime.utc(year, month, lastDay.day - lastDay.weekday % 7, 1);
  }
}

/// A clock that stands still, in a time zone the test chooses, so that no test
/// depends on today's date or on the PC's time zone.
class FixedClock implements Clock {
  FixedClock({DateTime? nowUtc, this.zone = TestZone.bratislava})
    : nowUtc = nowUtc ?? DateTime.utc(2026, 3, 10, 17);

  /// Change it to let time pass.
  DateTime nowUtc;

  /// Change it to "travel".
  TestZone zone;

  @override
  DateTime now() => nowUtc;

  @override
  DateTime localNow() => nowUtc.add(zone.offsetAtMoment(nowUtc));

  @override
  Duration offsetAt(DateTime wallTime) {
    final wall = DateTime.utc(
      wallTime.year,
      wallTime.month,
      wallTime.day,
      wallTime.hour,
      wallTime.minute,
      wallTime.second,
      wallTime.millisecond,
    );
    // Summer time, if reading the wall time that way lands in summer.
    return zone.offsetAtMoment(wall.subtract(zone.summerOffset)) ==
            zone.summerOffset
        ? zone.summerOffset
        : zone.winterOffset;
  }

  @override
  Duration offsetAtMoment(DateTime momentUtc) =>
      zone.offsetAtMoment(momentUtc.toUtc());

  @override
  Future<String> timeZone() async => zone.ianaName;
}
