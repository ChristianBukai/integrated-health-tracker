import 'package:drift/drift.dart';

/// The allowed values of the `measure` column of a nutrition target: the names
/// of the 18 nutrient columns of a food item (DESIGN §6.4).
abstract final class TargetMeasure {
  static const kcal = 'kcal';
  static const protein = 'protein_g';
  static const carbs = 'carbs_g';
  static const fat = 'fat_g';
  static const fibre = 'fibre_g';
  static const sodium = 'sodium_mg';
  static const potassium = 'potassium_mg';
  static const calcium = 'calcium_mg';
  static const magnesium = 'magnesium_mg';
  static const iron = 'iron_mg';
  static const vitaminA = 'vitamin_a_ug';
  static const vitaminC = 'vitamin_c_mg';
  static const vitaminD = 'vitamin_d_ug';
  static const vitaminE = 'vitamin_e_mg';
  static const vitaminK = 'vitamin_k_ug';
  static const vitaminB6 = 'vitamin_b6_mg';
  static const vitaminB12 = 'vitamin_b12_ug';
  static const folate = 'folate_ug';

  static const all = [
    kcal,
    protein,
    carbs,
    fat,
    fibre,
    sodium,
    potassium,
    calcium,
    magnesium,
    iron,
    vitaminA,
    vitaminC,
    vitaminD,
    vitaminE,
    vitaminK,
    vitaminB6,
    vitaminB12,
    folate,
  ];
}

/// The user's daily nutrition targets, each with the day it applies from
/// (DESIGN §6.4, §6.7). There is at most one per measure and day.
class NutritionTargets extends Table {
  /// UUID version 4.
  TextColumn get id => text()();

  TextColumn get measure => text().check(
    // ignore: recursive_getters
    measure.isIn(TargetMeasure.all),
  )();

  /// In the unit of the measure. Empty means "no target from this date on".
  RealColumn get dailyAmount => real().nullable().check(
    // ignore: recursive_getters
    dailyAmount.isBiggerThanValue(0),
  )();

  /// `YYYY-MM-DD`.
  TextColumn get effectiveFrom => text()();

  IntColumn get updatedAtUtc => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};

  @override
  List<Set<Column<Object>>> get uniqueKeys => [
    {measure, effectiveFrom},
  ];
}

/// The user's daily water target, with the day it applies from. There is at
/// most one per day.
class WaterTargets extends Table {
  /// UUID version 4.
  TextColumn get id => text()();

  /// Empty means "no target from this date on".
  IntColumn get dailyAmountMl => integer().nullable().check(
    // ignore: recursive_getters
    dailyAmountMl.isBiggerThanValue(0),
  )();

  /// `YYYY-MM-DD`.
  TextColumn get effectiveFrom => text().unique()();

  IntColumn get updatedAtUtc => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
