import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/services/clock.dart';

import '../test_support/fixed_clock.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('SystemClock', () {
    const clock = SystemClock();

    test('gives "now" in UTC', () {
      expect(clock.now().isUtc, isTrue);
    });

    test('takes the offset from the device time zone at that date', () {
      // Compared with Dart itself, so it holds on a PC in any time zone.
      for (final wall in [
        DateTime.utc(2026, 1, 15, 12),
        DateTime.utc(2026, 7, 15, 12),
      ]) {
        expect(
          clock.offsetAt(wall),
          DateTime(wall.year, wall.month, wall.day, wall.hour).timeZoneOffset,
        );
      }
    });

    test('takes the offset at a moment from the device time zone', () {
      for (final moment in [
        DateTime.utc(2026, 1, 15, 12),
        DateTime.utc(2026, 7, 15, 12),
      ]) {
        expect(clock.offsetAtMoment(moment), moment.toLocal().timeZoneOffset);
      }
    });

    test('asks the phone for its time-zone name each time', () async {
      const channel = MethodChannel('flutter_timezone');
      final answers = ['Europe/Bratislava', 'Europe/London'];
      final messenger =
          TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger;
      messenger.setMockMethodCallHandler(
        channel,
        (call) async => answers.removeAt(0),
      );
      addTearDown(() => messenger.setMockMethodCallHandler(channel, null));

      expect(await clock.timeZone(), 'Europe/Bratislava');
      expect(await clock.timeZone(), 'Europe/London');
    });
  });

  test('FixedClock changes offset at 01:00 UTC on the EU dates', () {
    const zone = TestZone.bratislava;

    expect(
      zone.offsetAtMoment(DateTime.utc(2026, 3, 29, 0, 59)),
      const Duration(hours: 1),
    );
    expect(
      zone.offsetAtMoment(DateTime.utc(2026, 3, 29, 1)),
      const Duration(hours: 2),
    );
    expect(
      zone.offsetAtMoment(DateTime.utc(2026, 10, 25, 0, 59)),
      const Duration(hours: 2),
    );
    expect(
      zone.offsetAtMoment(DateTime.utc(2026, 10, 25, 1)),
      const Duration(hours: 1),
    );
  });
}
