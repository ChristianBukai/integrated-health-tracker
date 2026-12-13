import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/services/record_time.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../test_support/fixed_clock.dart';

void main() {
  int utc(int year, int month, int day, int hour, int minute) =>
      DateTime.utc(year, month, day, hour, minute).millisecondsSinceEpoch;

  final clock = FixedClock();

  group('recordTimeFor', () {
    test('stores the moment, offset, zone and entered date', () async {
      final time = await recordTimeFor(DateTime.utc(2026, 3, 10, 7, 30), clock);

      expect(time.occurredAtUtc, utc(2026, 3, 10, 6, 30));
      expect(time.utcOffsetMin, 60);
      expect(time.timeZone, 'Europe/Bratislava');
      expect(time.localDate, '2026-03-10');
    });

    test('reads the wall fields of a non-UTC DateTime', () async {
      // What a date and time picker hands over.
      final time = await recordTimeFor(DateTime(2026, 3, 10, 7, 30), clock);

      expect(time.occurredAtUtc, utc(2026, 3, 10, 6, 30));
      expect(time.localDate, '2026-03-10');
    });

    test('uses the offset in effect at the entered date', () async {
      final summer = await recordTimeFor(DateTime.utc(2026, 7, 1, 8), clock);

      expect(summer.utcOffsetMin, 120);
      expect(summer.occurredAtUtc, utc(2026, 7, 1, 6, 0));
    });

    test('keeps the entered date just after midnight', () async {
      // In UTC this moment is still the day before.
      final time = await recordTimeFor(DateTime.utc(2026, 3, 10, 0, 15), clock);

      expect(time.occurredAtUtc, utc(2026, 3, 9, 23, 15));
      expect(time.localDate, '2026-03-10');
    });

    test('keeps whole milliseconds', () async {
      final time = await recordTimeFor(
        DateTime.utc(2026, 3, 10, 7, 30, 12, 345, 678),
        clock,
      );

      expect(time.occurredAtUtc, utc(2026, 3, 10, 6, 30) + 12345);
    });

    test('gives back the entered time on the days the clocks change', () async {
      // Europe/Bratislava 2026: 29 March 02:00 jumps to 03:00, and
      // 25 October 03:00 goes back to 02:00.
      final cases = {
        DateTime.utc(2026, 3, 29, 1, 59): 60,
        // Skipped by the clock change.
        DateTime.utc(2026, 3, 29, 2, 30): 60,
        DateTime.utc(2026, 3, 29, 3, 0): 120,
        DateTime.utc(2026, 10, 25, 1, 59): 120,
        // Happens twice; the first time is taken.
        DateTime.utc(2026, 10, 25, 2, 30): 120,
        DateTime.utc(2026, 10, 25, 3, 0): 60,
      };

      for (final MapEntry(key: entered, value: offset) in cases.entries) {
        final time = await recordTimeFor(entered, clock);

        expect(time.utcOffsetMin, offset, reason: '$entered');
        expect(
          wallTimeOf(time.occurredAtUtc, time.utcOffsetMin),
          entered,
          reason: '$entered',
        );
        expect(time.localDate, localDateOf(entered), reason: '$entered');
      }
    });
  });

  test(
    'AC-01.9 wallTimeOf shows the entered time after the zone changes',
    () async {
      final travelling = FixedClock();
      final time = await recordTimeFor(
        DateTime.utc(2026, 3, 10, 8),
        travelling,
      );

      travelling.zone = TestZone.london;

      expect(
        wallTimeOf(time.occurredAtUtc, time.utcOffsetMin),
        DateTime.utc(2026, 3, 10, 8),
      );
    },
  );

  test('AC-17.1 from 23:00 on 3 March to 07:00 on 4 March is 8 h 0 min, on 4 '
      'March', () async {
    final start = await recordTimeFor(DateTime.utc(2026, 3, 3, 23), clock);
    final end = await recordTimeFor(DateTime.utc(2026, 3, 4, 7), clock);

    final minutes = minutesBetween(start.occurredAtUtc, end.occurredAtUtc);

    expect(minutes, 480);
    expect(Strings.duration(minutes), '8 h 0 min');
    expect(end.localDate, '2026-03-04');
  });

  test('AC-17.1 the duration is the time slept, also across the clock '
      'changes', () {
    int slept(DateTime start, DateTime end) =>
        minutesBetween(momentOf(start, clock), momentOf(end, clock));

    // The clocks jump forward on 29 March and back on 25 October 2026.
    expect(
      slept(DateTime.utc(2026, 3, 28, 23), DateTime.utc(2026, 3, 29, 7)),
      7 * 60,
    );
    expect(
      slept(DateTime.utc(2026, 10, 24, 23), DateTime.utc(2026, 10, 25, 7)),
      9 * 60,
    );
  });

  test('localDateOf pads month and day', () {
    expect(localDateOf(DateTime.utc(2026, 1, 5, 23, 59)), '2026-01-05');
  });
}
