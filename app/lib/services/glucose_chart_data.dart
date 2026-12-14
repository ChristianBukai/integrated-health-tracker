import 'dart:math' as math;

import '../data/database.dart';
import 'record_time.dart';
import 'units_formatter.dart';

/// Readings further apart than this are not joined by a line: what happened in
/// between is not known (AC-08.3). Dexcom records about every 5 minutes.
const glucoseGap = Duration(minutes: 15);

/// The width of a day's graph, from midnight to midnight, in minutes.
const minutesPerDay = 24 * 60;

/// One reading as the day graph draws it.
class GlucosePoint {
  const GlucosePoint({
    required this.reading,
    required this.minuteOfDay,
    required this.value,
  });

  final GlucoseReading reading;

  /// Where it sits from left to right: the minutes since midnight that a clock
  /// showed when it was taken.
  final double minuteOfDay;

  /// Its value in the chosen unit, not rounded.
  final double value;
}

/// One day's [readings], oldest first, cut into the pieces of line to draw.
///
/// A new piece starts after a gap of more than [glucoseGap], and also where
/// the clock was set back, so that a line never runs backwards.
List<List<GlucosePoint>> glucoseSegments(
  List<GlucoseReading> readings,
  GlucoseUnit unit,
) {
  final segments = <List<GlucosePoint>>[];
  for (final reading in readings) {
    final wall = wallTimeOf(reading.occurredAtUtc, reading.utcOffsetMin);
    final point = GlucosePoint(
      reading: reading,
      minuteOfDay:
          wall.hour * 60 +
          wall.minute +
          (wall.second * 1000 + wall.millisecond) /
              Duration.millisecondsPerMinute,
      value: UnitsFormatter.glucoseValue(reading.valueMgDl, unit),
    );
    final previous = segments.isEmpty ? null : segments.last.last;
    final joined =
        previous != null &&
        reading.occurredAtUtc - previous.reading.occurredAtUtc <=
            glucoseGap.inMilliseconds &&
        point.minuteOfDay >= previous.minuteOfDay;
    if (joined) {
      segments.last.add(point);
    } else {
      segments.add([point]);
    }
  }
  return segments;
}

/// The bottom, top and label spacing of the graph's value axis.
typedef GlucoseAxis = ({double min, double max, double interval});

/// An axis in round numbers that holds all of [values], which are in [unit]
/// and not empty. It follows the values alone and marks no level.
GlucoseAxis glucoseAxis(Iterable<double> values, GlucoseUnit unit) {
  final low = values.reduce(math.min);
  final high = values.reduce(math.max);
  final steps = switch (unit) {
    GlucoseUnit.mgDl => const [20.0, 50.0, 100.0, 200.0],
    GlucoseUnit.mmolL => const [1.0, 2.0, 5.0, 10.0],
  };
  late GlucoseAxis axis;
  for (final step in steps) {
    final min = (low / step).floorToDouble() * step;
    var max = (high / step).ceilToDouble() * step;
    if (max <= min) max = min + step;
    axis = (min: min, max: max, interval: step);
    // The smallest step that needs no more than five spaces.
    if ((max - min) / step <= 5) break;
  }
  return axis;
}
