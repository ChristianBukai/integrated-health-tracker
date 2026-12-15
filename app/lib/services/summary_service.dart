import '../data/database.dart';
import '../data/repositories/exercise_repository.dart';
import '../data/repositories/glucose_repository.dart';
import '../data/repositories/meal_repository.dart';
import '../data/repositories/sleep_repository.dart';
import '../data/repositories/supplement_repository.dart';
import '../data/repositories/water_repository.dart';
import '../data/repositories/weight_repository.dart';
import '../models/nutrient_totals.dart';
import '../models/summary.dart';
import 'nutrition_calculator.dart';
import 'record_time.dart';
import 'timeline_service.dart';

/// Weekly and monthly figures, worked out from the stored records (DESIGN
/// §3, §6.7). It only describes what was recorded: no figure is rated or
/// compared with anything (FR-46).
///
/// Every figure is calculated when it is needed and never stored (NFR-05).
class SummaryService {
  SummaryService(
    this._meal,
    this._water,
    this._exercise,
    this._sleep,
    this._weight,
    this._supplement,
    this._glucose,
  );

  final MealRepository _meal;
  final WaterRepository _water;
  final ExerciseRepository _exercise;
  final SleepRepository _sleep;
  final WeightRepository _weight;
  final SupplementRepository _supplement;
  final GlucoseRepository _glucose;

  /// The summary of the week or month of [kind] that [day] is in, and a new one
  /// after every change to the records it covers (AC-26.3).
  Stream<PeriodSummary> watch(SummaryKind kind, DateTime day) {
    final period = SummaryPeriod.containing(kind, day);
    final from = period.firstDate;
    final to = period.lastDate;
    return latestOfEach<Object>([
      _meal.watchByDateRange(from, to),
      _water.watchByDateRange(from, to),
      _exercise.watchByDateRange(from, to),
      _sleep.watchByDateRange(from, to),
      _weight.watchByDateRange(from, to),
      _supplement.watchByDateRange(from, to),
      _glucose.watchInRange(from, to),
    ]).map(
      (latest) => summarize(
        period,
        meals: latest[0] as List<MealWithItems>,
        water: latest[1] as List<WaterIntake>,
        exercise: latest[2] as List<ExerciseSession>,
        sleep: latest[3] as List<SleepRecord>,
        weights: latest[4] as List<WeightMeasurement>,
        supplements: latest[5] as List<SupplementIntake>,
        glucose: latest[6] as List<GlucoseReading>,
      ),
    );
  }

  /// The figures of [period] for the records given, which must all be from
  /// that period.
  ///
  /// An average counts only the days that have data for its measure, and says
  /// how many those are (AC-22.3). Nothing is rounded here.
  static PeriodSummary summarize(
    SummaryPeriod period, {
    required List<MealWithItems> meals,
    required List<WaterIntake> water,
    required List<ExerciseSession> exercise,
    required List<SleepRecord> sleep,
    required List<WeightMeasurement> weights,
    required List<SupplementIntake> supplements,
    required List<GlucoseReading> glucose,
  }) {
    PeriodAverage? average(Iterable<double> dailyValues) {
      final values = dailyValues.toList();
      if (values.isEmpty) return null;
      return PeriodAverage(
        values.fold(0.0, (sum, value) => sum + value) / values.length,
        daysWithData: values.length,
        periodDays: period.dayCount,
      );
    }

    // Energy and the macronutrients: for each, the day totals of the days that
    // have a value for it.
    final mealsByDay = <String, List<MealWithItems>>{};
    for (final meal in meals) {
      mealsByDay.putIfAbsent(meal.meal.localDate, () => []).add(meal);
    }
    final dailyTotals = [
      for (final dayMeals in mealsByDay.values)
        NutritionCalculator.dailyTotals(dayMeals),
    ];
    final nutrition = <Nutrient, PeriodAverage>{};
    for (final nutrient in Nutrient.energyAndMacros) {
      final averaged = average([
        for (final totals in dailyTotals) ?totals[nutrient]!.amount,
      ]);
      if (averaged != null) nutrition[nutrient] = averaged;
    }

    final waterByDay = <String, int>{};
    for (final entry in water) {
      waterByDay[entry.localDate] =
          (waterByDay[entry.localDate] ?? 0) + entry.amountMl;
    }

    // A sleep record belongs to the day it ended on (its local_date).
    final sleepByDay = <String, int>{};
    for (final record in sleep) {
      sleepByDay[record.localDate] =
          (sleepByDay[record.localDate] ?? 0) +
          minutesBetween(record.occurredAtUtc, record.endUtc);
    }

    WeightMeasurement? first;
    WeightMeasurement? last;
    for (final weight in weights) {
      if (first == null || weight.occurredAtUtc < first.occurredAtUtc) {
        first = weight;
      }
      if (last == null || weight.occurredAtUtc >= last.occurredAtUtc) {
        last = weight;
      }
    }

    // Glucose: plain statistics of the values as stored, in mg/dL. A reading
    // belongs to the day of its own local_date.
    GlucoseStats? glucoseStats;
    if (glucose.isNotEmpty) {
      var sum = 0.0;
      var lowest = glucose.first.valueMgDl;
      var highest = lowest;
      final days = <String>{};
      for (final reading in glucose) {
        final value = reading.valueMgDl;
        sum += value;
        if (value < lowest) lowest = value;
        if (value > highest) highest = value;
        days.add(reading.localDate);
      }
      glucoseStats = GlucoseStats(
        readingCount: glucose.length,
        mean: sum / glucose.length,
        minimum: lowest,
        maximum: highest,
        daysWithReadings: days.length,
        periodDays: period.dayCount,
      );
    }

    return PeriodSummary(
      period: period,
      nutrition: nutrition,
      water: average(waterByDay.values.map((ml) => ml.toDouble())),
      exerciseSessions: exercise.length,
      exerciseMinutes: exercise.fold(
        0,
        (sum, session) => sum + session.durationMin,
      ),
      sleepMinutes: average(sleepByDay.values.map((min) => min.toDouble())),
      firstWeight: first,
      lastWeight: last,
      supplementRecords: supplements.length,
      glucose: glucoseStats,
    );
  }
}
