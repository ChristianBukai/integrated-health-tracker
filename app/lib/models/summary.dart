/// The periods and figures of the summaries (DESIGN §6.7).
library;

import '../data/database.dart';
import 'nutrient_totals.dart';

/// Whether a summary covers a week or a calendar month.
enum SummaryKind { week, month }

/// One week (Monday to Sunday, SPEC OQ-14) or one calendar month.
///
/// Days are held as midnight UTC, so that adding a day is never thrown off by
/// daylight saving (see `DateHeader`).
class SummaryPeriod {
  const SummaryPeriod._(this.kind, this.firstDay, this.lastDay);

  /// The period of [kind] that [day] is in.
  factory SummaryPeriod.containing(SummaryKind kind, DateTime day) {
    switch (kind) {
      case SummaryKind.week:
        final first = DateTime.utc(
          day.year,
          day.month,
          day.day - (day.weekday - DateTime.monday),
        );
        return SummaryPeriod._(
          kind,
          first,
          DateTime.utc(first.year, first.month, first.day + 6),
        );
      case SummaryKind.month:
        return SummaryPeriod._(
          kind,
          DateTime.utc(day.year, day.month),
          // Day 0 of the next month is the last day of this one.
          DateTime.utc(day.year, day.month + 1, 0),
        );
    }
  }

  final SummaryKind kind;

  /// The first day, as midnight UTC.
  final DateTime firstDay;

  /// The last day, as midnight UTC.
  final DateTime lastDay;

  /// N: the number of days in the period.
  int get dayCount => lastDay.difference(firstDay).inDays + 1;

  /// The first and the last day as `local_date` texts, `YYYY-MM-DD`. Such
  /// texts sort as the days do.
  String get firstDate => _dateText(firstDay);
  String get lastDate => _dateText(lastDay);

  /// The period just before this one.
  SummaryPeriod get previous => SummaryPeriod.containing(
    kind,
    DateTime.utc(firstDay.year, firstDay.month, firstDay.day - 1),
  );

  /// The period just after this one.
  SummaryPeriod get next => SummaryPeriod.containing(
    kind,
    DateTime.utc(lastDay.year, lastDay.month, lastDay.day + 1),
  );

  @override
  bool operator ==(Object other) =>
      other is SummaryPeriod &&
      other.kind == kind &&
      other.firstDay == firstDay &&
      other.lastDay == lastDay;

  @override
  int get hashCode => Object.hash(kind, firstDay, lastDay);

  static String _dateText(DateTime day) {
    String pad(int number, int width) => number.toString().padLeft(width, '0');
    return '${pad(day.year, 4)}-${pad(day.month, 2)}-${pad(day.day, 2)}';
  }
}

/// An average over the days that have data for a measure, with how many days
/// those are: "avg over [daysWithData] of [periodDays] days" (AC-22.3).
class PeriodAverage {
  const PeriodAverage(
    this.value, {
    required this.daysWithData,
    required this.periodDays,
  });

  /// Not rounded.
  final double value;
  final int daysWithData;
  final int periodDays;

  @override
  bool operator ==(Object other) =>
      other is PeriodAverage &&
      other.value == value &&
      other.daysWithData == daysWithData &&
      other.periodDays == periodDays;

  @override
  int get hashCode => Object.hash(value, daysWithData, periodDays);

  @override
  String toString() => 'PeriodAverage($value, $daysWithData of $periodDays)';
}

/// The glucose readings of one period as plain statistics (FR-45): how many
/// there are, their mean, lowest and highest value, and on how many days there
/// is at least one. All values are in mg/dL as stored and not rounded; they are
/// converted for display only. Nothing here rates them (AC-23.3).
class GlucoseStats {
  const GlucoseStats({
    required this.readingCount,
    required this.mean,
    required this.minimum,
    required this.maximum,
    required this.daysWithReadings,
    required this.periodDays,
  });

  final int readingCount;
  final double mean;
  final double minimum;
  final double maximum;

  /// The number of days of the period with at least one reading.
  final int daysWithReadings;

  /// N: the number of days in the period.
  final int periodDays;

  @override
  bool operator ==(Object other) =>
      other is GlucoseStats &&
      other.readingCount == readingCount &&
      other.mean == mean &&
      other.minimum == minimum &&
      other.maximum == maximum &&
      other.daysWithReadings == daysWithReadings &&
      other.periodDays == periodDays;

  @override
  int get hashCode => Object.hash(
    readingCount,
    mean,
    minimum,
    maximum,
    daysWithReadings,
    periodDays,
  );

  @override
  String toString() =>
      'GlucoseStats($readingCount readings, mean $mean, $minimum – $maximum, '
      '$daysWithReadings of $periodDays days)';
}

/// What the records of one period add up to. Nothing here rates the figures:
/// they are counts, sums and averages only (FR-46).
class PeriodSummary {
  const PeriodSummary({
    required this.period,
    required this.nutrition,
    required this.water,
    required this.exerciseSessions,
    required this.exerciseMinutes,
    required this.sleepMinutes,
    required this.firstWeight,
    required this.lastWeight,
    required this.supplementRecords,
    required this.glucose,
  });

  final SummaryPeriod period;

  /// The daily average of energy and each macronutrient. A nutrient with no
  /// value on any day of the period is not in the map: it is "not recorded".
  final Map<Nutrient, PeriodAverage> nutrition;

  /// The daily average of water in ml, or null if no day has an entry.
  final PeriodAverage? water;

  final int exerciseSessions;

  /// The sum of the minutes of all sessions.
  final int exerciseMinutes;

  /// The daily average of the time slept, in minutes (not rounded), or null if
  /// no day has a sleep record.
  final PeriodAverage? sleepMinutes;

  /// The earliest and the latest weight of the period, or null if there is
  /// none. With one weight they are the same.
  final WeightMeasurement? firstWeight;
  final WeightMeasurement? lastWeight;

  final int supplementRecords;

  /// The statistics of the imported glucose readings, or null if the period
  /// has none.
  final GlucoseStats? glucose;

  /// False if there is nothing at all to show: "No records in this period."
  bool get hasData =>
      nutrition.isNotEmpty ||
      water != null ||
      exerciseSessions > 0 ||
      sleepMinutes != null ||
      firstWeight != null ||
      supplementRecords > 0 ||
      glucose != null;
}
