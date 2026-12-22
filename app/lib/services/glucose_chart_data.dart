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

/// One hour's readings as the week and month graphs draw them: their average.
/// It exists only for drawing (DESIGN §14, TR-9); nothing stores or lists it.
class GlucoseHourPoint {
  const GlucoseHourPoint({required this.hour, required this.value});

  /// The hour a clock showed, counted from midnight at the start of the
  /// period: 25 is 01:00 – 02:00 on the second day.
  final int hour;

  /// The average of the hour's readings in the chosen unit, not rounded.
  final double value;
}

/// The [readings] of the period that begins on [firstDay] (midnight UTC), one
/// averaged point for each hour that has any, cut into the pieces of line to
/// draw. An hour belongs to the day of the reading's `local_date`.
///
/// Two hours are joined only if the last reading of one and the first of the
/// next are at most [glucoseGap] apart (the rule of AC-08.3), so an hour or a
/// day without readings stays empty.
List<List<GlucoseHourPoint>> glucoseHourlySegments(
  List<GlucoseReading> readings,
  GlucoseUnit unit, {
  required DateTime firstDay,
}) {
  final hours = <int, ({double sum, int count, int firstUtc, int lastUtc})>{};
  for (final reading in readings) {
    final day = DateTime.parse('${reading.localDate}T00:00:00Z');
    final hour =
        day.difference(firstDay).inDays * Duration.hoursPerDay +
        wallTimeOf(reading.occurredAtUtc, reading.utcOffsetMin).hour;
    final at = reading.occurredAtUtc;
    final so = hours[hour];
    hours[hour] = (
      sum: (so?.sum ?? 0) + reading.valueMgDl,
      count: (so?.count ?? 0) + 1,
      firstUtc: so == null ? at : math.min(so.firstUtc, at),
      lastUtc: so == null ? at : math.max(so.lastUtc, at),
    );
  }

  final segments = <List<GlucoseHourPoint>>[];
  int? previousUtc;
  for (final hour in hours.keys.toList()..sort()) {
    final (:sum, :count, :firstUtc, :lastUtc) = hours[hour]!;
    final point = GlucoseHourPoint(
      hour: hour,
      value: UnitsFormatter.glucoseValue(sum / count, unit),
    );
    // Negative where the phone changed its time zone: not joined either.
    final gap = previousUtc == null ? null : firstUtc - previousUtc;
    if (gap != null && gap >= 0 && gap <= glucoseGap.inMilliseconds) {
      segments.last.add(point);
    } else {
      segments.add([point]);
    }
    previousUtc = lastUtc;
  }
  return segments;
}
