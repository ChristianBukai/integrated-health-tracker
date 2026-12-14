import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/services/glucose_chart_data.dart';
import 'package:integrated_health_tracker/services/units_formatter.dart';

import '../test_support/glucose_readings.dart';

// All readings are invented.
void main() {
  /// A reading taken on 10 March 2026, Bratislava time (UTC+1).
  GlucoseReading at(int hour, int minute, {double mgPerDl = 100}) =>
      fakeReading(DateTime.utc(2026, 3, 10, hour - 1, minute), mgPerDl);

  /// The minutes of the day of each piece of line.
  List<List<double>> minutes(List<GlucoseReading> readings) => [
    for (final segment in glucoseSegments(readings, GlucoseUnit.mgDl))
      [for (final point in segment) point.minuteOfDay],
  ];

  test('AC-08.3 the line is broken between readings more than 15 minutes '
      'apart', () {
    expect(minutes([at(8, 0), at(8, 5), at(8, 21), at(8, 26)]), [
      [480, 485],
      [501, 506],
    ]);
  });

  test('AC-08.3 readings exactly 15 minutes apart are still joined', () {
    expect(minutes([at(8, 0), at(8, 15), at(8, 30)]), [
      [480, 495, 510],
    ]);
  });

  test('AC-08.3 a lone reading is a piece of its own, and no readings are no '
      'pieces', () {
    expect(minutes([at(8, 0), at(12, 0), at(16, 0)]), [
      [480],
      [720],
      [960],
    ]);
    expect(minutes([]), isEmpty);
  });

  test('AC-08.1 a reading is placed by the time the clock showed, from '
      'midnight', () {
    expect(minutes([at(0, 0)]), [
      [0],
    ]);
    expect(minutes([at(23, 55)]), [
      [1435],
    ]);
  });

  test('AC-08.3 the hour that daylight saving skips is not a gap', () {
    // 29 March 2026: 01:58 is followed by 03:03, five minutes later.
    final readings = [
      fakeReading(DateTime.utc(2026, 3, 29, 0, 58), 100),
      fakeReading(DateTime.utc(2026, 3, 29, 1, 3), 100, utcOffsetMin: 120),
    ];

    expect(minutes(readings), [
      [118, 183],
    ]);
  });

  test('the line does not run backwards when the clock is set back', () {
    // 25 October 2026: 02:58 is followed by 02:03, five minutes later.
    final readings = [
      fakeReading(DateTime.utc(2026, 10, 25, 0, 58), 100, utcOffsetMin: 120),
      fakeReading(DateTime.utc(2026, 10, 25, 1, 3), 100),
    ];

    expect(minutes(readings), [
      [178],
      [123],
    ]);
  });

  test('AC-08.4 the values are in the chosen unit', () {
    final readings = [at(8, 0, mgPerDl: 90.08)];

    double value(GlucoseUnit unit) =>
        glucoseSegments(readings, unit).single.single.value;

    expect(value(GlucoseUnit.mgDl), 90.08);
    expect(value(GlucoseUnit.mmolL), closeTo(5.0, 0.000001));
  });

  group('the value axis', () {
    test('AC-08.4 holds all the values, in round numbers', () {
      expect(glucoseAxis([72, 191], GlucoseUnit.mgDl), (
        min: 50.0,
        max: 200.0,
        interval: 50.0,
      ));
      expect(glucoseAxis([4.1, 7.9], GlucoseUnit.mmolL), (
        min: 4.0,
        max: 8.0,
        interval: 1.0,
      ));
      expect(glucoseAxis([3.2, 18.4], GlucoseUnit.mmolL), (
        min: 0.0,
        max: 20.0,
        interval: 5.0,
      ));
    });

    test('has a height even if there is only one value', () {
      expect(glucoseAxis([100], GlucoseUnit.mgDl), (
        min: 100.0,
        max: 120.0,
        interval: 20.0,
      ));
    });
  });
}
