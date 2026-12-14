import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../models/nutrient_totals.dart';
import '../../services/clock.dart';
import '../database.dart';
import '../tables/targets.dart';
import 'repository_support.dart';

/// The `measure` under which each nutrient's target is stored.
const targetMeasures = <Nutrient, String>{
  Nutrient.kcal: TargetMeasure.kcal,
  Nutrient.protein: TargetMeasure.protein,
  Nutrient.carbs: TargetMeasure.carbs,
  Nutrient.fat: TargetMeasure.fat,
  Nutrient.fibre: TargetMeasure.fibre,
  Nutrient.sodium: TargetMeasure.sodium,
  Nutrient.potassium: TargetMeasure.potassium,
  Nutrient.calcium: TargetMeasure.calcium,
  Nutrient.magnesium: TargetMeasure.magnesium,
  Nutrient.iron: TargetMeasure.iron,
  Nutrient.vitaminA: TargetMeasure.vitaminA,
  Nutrient.vitaminC: TargetMeasure.vitaminC,
  Nutrient.vitaminD: TargetMeasure.vitaminD,
  Nutrient.vitaminE: TargetMeasure.vitaminE,
  Nutrient.vitaminK: TargetMeasure.vitaminK,
  Nutrient.vitaminB6: TargetMeasure.vitaminB6,
  Nutrient.vitaminB12: TargetMeasure.vitaminB12,
  Nutrient.folate: TargetMeasure.folate,
};

/// Every target ever set, of both kinds, the oldest day first.
typedef TargetRows = ({
  List<NutritionTarget> nutrition,
  List<WaterTarget> water,
});

/// The only code that reads and writes the targets.
///
/// Every write runs in a transaction and fails with [SaveFailed]. A measure has
/// one row per day it was changed on, so setting it again on the same day
/// replaces that row and leaves earlier days as they were (FR-33). "No target"
/// is stored as a row without an amount.
///
/// Which target applies on a day is decided by the targets service.
class TargetRepository {
  TargetRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Sets the daily target of [nutrient] from the day [effectiveFrom]
  /// (`YYYY-MM-DD`) on, and returns it as stored. Null means "no target".
  Future<NutritionTarget> setNutritionTarget(
    Nutrient nutrient,
    double? dailyAmount, {
    required String effectiveFrom,
  }) => guardWrite(
    () => _db.transaction(
      () => _writeNutrition(nutrient, dailyAmount, effectiveFrom),
    ),
  );

  /// Sets the daily water target from the day [effectiveFrom] on, and returns
  /// it as stored. Null means "no target".
  Future<WaterTarget> setWaterTarget(
    int? dailyAmountMl, {
    required String effectiveFrom,
  }) => guardWrite(
    () => _db.transaction(() => _writeWater(dailyAmountMl, effectiveFrom)),
  );

  /// Sets several targets at once, all of them or none. Only the measures in
  /// [nutrition] are written, and the water target only if [water] is given;
  /// a null amount in either means "no target".
  Future<void> setAll({
    Map<Nutrient, double?> nutrition = const {},
    ({int? dailyAmountMl})? water,
    required String effectiveFrom,
  }) => guardWrite(
    () => _db.transaction(() async {
      for (final MapEntry(key: nutrient, value: amount) in nutrition.entries) {
        await _writeNutrition(nutrient, amount, effectiveFrom);
      }
      if (water != null) {
        await _writeWater(water.dailyAmountMl, effectiveFrom);
      }
    }),
  );

  /// Every stored target.
  Future<TargetRows> getRows() async => (
    nutrition: await (_db.select(
      _db.nutritionTargets,
    )..orderBy([(row) => OrderingTerm.asc(row.effectiveFrom)])).get(),
    water: await (_db.select(
      _db.waterTargets,
    )..orderBy([(row) => OrderingTerm.asc(row.effectiveFrom)])).get(),
  );

  /// Every stored target, and again after every change to either table.
  Stream<TargetRows> watchRows() => _db
      // Reads nothing itself; it only says when to read.
      .customSelect(
        'SELECT 1',
        readsFrom: {_db.nutritionTargets, _db.waterTargets},
      )
      .watch()
      .asyncMap((_) => getRows());

  Future<NutritionTarget> _writeNutrition(
    Nutrient nutrient,
    double? dailyAmount,
    String effectiveFrom,
  ) {
    final now = _clock.now().millisecondsSinceEpoch;
    return _db
        .into(_db.nutritionTargets)
        .insertReturning(
          NutritionTargetsCompanion.insert(
            id: const Uuid().v4(),
            measure: targetMeasures[nutrient]!,
            dailyAmount: Value(dailyAmount),
            effectiveFrom: effectiveFrom,
            updatedAtUtc: now,
          ),
          // The row of that measure and day, if there is one, is changed.
          onConflict: DoUpdate(
            (_) => NutritionTargetsCompanion(
              dailyAmount: Value(dailyAmount),
              updatedAtUtc: Value(now),
            ),
            target: [
              _db.nutritionTargets.measure,
              _db.nutritionTargets.effectiveFrom,
            ],
          ),
        );
  }

  Future<WaterTarget> _writeWater(int? dailyAmountMl, String effectiveFrom) {
    final now = _clock.now().millisecondsSinceEpoch;
    return _db
        .into(_db.waterTargets)
        .insertReturning(
          WaterTargetsCompanion.insert(
            id: const Uuid().v4(),
            dailyAmountMl: Value(dailyAmountMl),
            effectiveFrom: effectiveFrom,
            updatedAtUtc: now,
          ),
          onConflict: DoUpdate(
            (_) => WaterTargetsCompanion(
              dailyAmountMl: Value(dailyAmountMl),
              updatedAtUtc: Value(now),
            ),
            target: [_db.waterTargets.effectiveFrom],
          ),
        );
  }
}
