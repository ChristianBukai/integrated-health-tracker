import '../data/database.dart';
import '../data/repositories/target_repository.dart';
import '../models/nutrient_totals.dart';

/// The targets in effect on one day. A measure without a target is not there.
class DailyTargets {
  const DailyTargets({this.nutrition = const {}, this.waterMl});

  /// In the unit of each nutrient.
  final Map<Nutrient, double> nutrition;

  final int? waterMl;
}

/// Stores dated targets and tells which ones apply on a day (DESIGN §6.7).
///
/// It only hands back what the user set: it never suggests, calculates or
/// judges a target (FR-31).
///
/// Days are `local_date` texts, `YYYY-MM-DD`.
class TargetsService {
  TargetsService(this._targets);

  final TargetRepository _targets;

  /// The targets in effect on [localDate], and again after every change.
  Stream<DailyTargets> watchOn(String localDate) =>
      _targets.watchRows().map((rows) => inEffect(rows, localDate));

  /// The targets in effect on [localDate].
  Future<DailyTargets> getOn(String localDate) async =>
      inEffect(await _targets.getRows(), localDate);

  /// Sets the daily target of [nutrient] from [effectiveFrom] (today) on. Null
  /// means "no target". Fails with `SaveFailed`.
  Future<NutritionTarget> setNutritionTarget(
    Nutrient nutrient,
    double? dailyAmount, {
    required String effectiveFrom,
  }) => _targets.setNutritionTarget(
    nutrient,
    dailyAmount,
    effectiveFrom: effectiveFrom,
  );

  /// Sets the daily water target from [effectiveFrom] (today) on. Null means
  /// "no target". Fails with `SaveFailed`.
  Future<WaterTarget> setWaterTarget(
    int? dailyAmountMl, {
    required String effectiveFrom,
  }) => _targets.setWaterTarget(dailyAmountMl, effectiveFrom: effectiveFrom);

  /// Sets several targets at once, all of them or none. See
  /// [TargetRepository.setAll].
  Future<void> setTargets({
    Map<Nutrient, double?> nutrition = const {},
    ({int? dailyAmountMl})? water,
    required String effectiveFrom,
  }) => _targets.setAll(
    nutrition: nutrition,
    water: water,
    effectiveFrom: effectiveFrom,
  );

  /// For each measure, the row with the newest `effective_from` that is not
  /// after [localDate] counts. If it has no amount, or there is no such row,
  /// there is no target.
  static DailyTargets inEffect(TargetRows rows, String localDate) {
    final nutrition = _newest(
      rows.nutrition,
      localDate,
      measure: (row) => row.measure,
      from: (row) => row.effectiveFrom,
    );
    final water = _newest(
      rows.water,
      localDate,
      measure: (_) => '',
      from: (row) => row.effectiveFrom,
    );
    return DailyTargets(
      nutrition: {
        for (final MapEntry(key: nutrient, value: measure)
            in targetMeasures.entries)
          nutrient: ?nutrition[measure]?.dailyAmount,
      },
      waterMl: water['']?.dailyAmountMl,
    );
  }

  /// The newest row of each measure up to [localDate], in any order of [rows].
  static Map<String, T> _newest<T>(
    Iterable<T> rows,
    String localDate, {
    required String Function(T row) measure,
    required String Function(T row) from,
  }) {
    final newest = <String, T>{};
    for (final row in rows) {
      // `YYYY-MM-DD` texts sort as the days do.
      if (from(row).compareTo(localDate) > 0) continue;
      final current = newest[measure(row)];
      if (current == null || from(row).compareTo(from(current)) > 0) {
        newest[measure(row)] = row;
      }
    }
    return newest;
  }
}
