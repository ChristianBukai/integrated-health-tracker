/// Nutrients, food items and totals (DESIGN §6.4, §6.7).
library;

import '../data/database.dart';

/// The unit a nutrient is entered, stored and shown in (SPEC §9.3).
enum NutrientUnit { kcal, g, mg, ug }

/// The 18 nutrients of a food item, in the order they are shown: energy, the
/// three macronutrients and the 14 micronutrients of SPEC FR-26.
enum Nutrient {
  kcal(NutrientUnit.kcal),
  protein(NutrientUnit.g),
  carbs(NutrientUnit.g),
  fat(NutrientUnit.g),
  fibre(NutrientUnit.g),
  sodium(NutrientUnit.mg),
  potassium(NutrientUnit.mg),
  calcium(NutrientUnit.mg),
  magnesium(NutrientUnit.mg),
  iron(NutrientUnit.mg),
  vitaminA(NutrientUnit.ug),
  vitaminC(NutrientUnit.mg),
  vitaminD(NutrientUnit.ug),
  vitaminE(NutrientUnit.mg),
  vitaminK(NutrientUnit.ug),
  vitaminB6(NutrientUnit.mg),
  vitaminB12(NutrientUnit.ug),
  folate(NutrientUnit.ug);

  const Nutrient(this.unit);

  final NutrientUnit unit;

  /// Energy and macronutrients. The others are the micronutrients.
  static const energyAndMacros = [kcal, protein, carbs, fat];

  static final micronutrients = List<Nutrient>.unmodifiable(
    values.where((nutrient) => !energyAndMacros.contains(nutrient)),
  );
}

/// One food of a meal, as the user typed it.
class FoodItem {
  const FoodItem({
    required this.name,
    required this.quantity,
    required this.quantityUnit,
    this.nutrients = const {},
  });

  /// A stored food item.
  factory FoodItem.fromRow(MealItem row) => FoodItem(
    name: row.name,
    quantity: row.quantity,
    quantityUnit: row.quantityUnit,
    nutrients: {
      Nutrient.kcal: ?row.kcal,
      Nutrient.protein: ?row.proteinG,
      Nutrient.carbs: ?row.carbsG,
      Nutrient.fat: ?row.fatG,
      Nutrient.fibre: ?row.fibreG,
      Nutrient.sodium: ?row.sodiumMg,
      Nutrient.potassium: ?row.potassiumMg,
      Nutrient.calcium: ?row.calciumMg,
      Nutrient.magnesium: ?row.magnesiumMg,
      Nutrient.iron: ?row.ironMg,
      Nutrient.vitaminA: ?row.vitaminAUg,
      Nutrient.vitaminC: ?row.vitaminCMg,
      Nutrient.vitaminD: ?row.vitaminDUg,
      Nutrient.vitaminE: ?row.vitaminEMg,
      Nutrient.vitaminK: ?row.vitaminKUg,
      Nutrient.vitaminB6: ?row.vitaminB6Mg,
      Nutrient.vitaminB12: ?row.vitaminB12Ug,
      Nutrient.folate: ?row.folateUg,
    },
  );

  /// A food item of a saved meal.
  factory FoodItem.fromSavedRow(SavedMealItem row) => FoodItem(
    name: row.name,
    quantity: row.quantity,
    quantityUnit: row.quantityUnit,
    nutrients: {
      Nutrient.kcal: ?row.kcal,
      Nutrient.protein: ?row.proteinG,
      Nutrient.carbs: ?row.carbsG,
      Nutrient.fat: ?row.fatG,
      Nutrient.fibre: ?row.fibreG,
      Nutrient.sodium: ?row.sodiumMg,
      Nutrient.potassium: ?row.potassiumMg,
      Nutrient.calcium: ?row.calciumMg,
      Nutrient.magnesium: ?row.magnesiumMg,
      Nutrient.iron: ?row.ironMg,
      Nutrient.vitaminA: ?row.vitaminAUg,
      Nutrient.vitaminC: ?row.vitaminCMg,
      Nutrient.vitaminD: ?row.vitaminDUg,
      Nutrient.vitaminE: ?row.vitaminEMg,
      Nutrient.vitaminK: ?row.vitaminKUg,
      Nutrient.vitaminB6: ?row.vitaminB6Mg,
      Nutrient.vitaminB12: ?row.vitaminB12Ug,
      Nutrient.folate: ?row.folateUg,
    },
  );

  final String name;
  final double quantity;
  final String quantityUnit;

  /// Only the nutrients that were recorded. A missing one means "not
  /// recorded", never zero (FR-25).
  final Map<Nutrient, double> nutrients;
}

/// The micronutrients of **one piece** (one tablet, one capsule) of a
/// supplement, as stored on a saved supplement and copied onto a record
/// (DESIGN §6.8). Only the nutrients that were recorded are in a map: a missing
/// one means "not recorded", never zero (FR-25).
abstract final class PieceNutrients {
  /// The micronutrients stored on a logged supplement.
  static Map<Nutrient, double> ofIntake(SupplementIntake row) => {
    Nutrient.fibre: ?row.fibreG,
    Nutrient.sodium: ?row.sodiumMg,
    Nutrient.potassium: ?row.potassiumMg,
    Nutrient.calcium: ?row.calciumMg,
    Nutrient.magnesium: ?row.magnesiumMg,
    Nutrient.iron: ?row.ironMg,
    Nutrient.vitaminA: ?row.vitaminAUg,
    Nutrient.vitaminC: ?row.vitaminCMg,
    Nutrient.vitaminD: ?row.vitaminDUg,
    Nutrient.vitaminE: ?row.vitaminEMg,
    Nutrient.vitaminK: ?row.vitaminKUg,
    Nutrient.vitaminB6: ?row.vitaminB6Mg,
    Nutrient.vitaminB12: ?row.vitaminB12Ug,
    Nutrient.folate: ?row.folateUg,
  };

  /// The micronutrients stored on a saved supplement.
  static Map<Nutrient, double> ofSaved(SavedSupplement row) => {
    Nutrient.fibre: ?row.fibreG,
    Nutrient.sodium: ?row.sodiumMg,
    Nutrient.potassium: ?row.potassiumMg,
    Nutrient.calcium: ?row.calciumMg,
    Nutrient.magnesium: ?row.magnesiumMg,
    Nutrient.iron: ?row.ironMg,
    Nutrient.vitaminA: ?row.vitaminAUg,
    Nutrient.vitaminC: ?row.vitaminCMg,
    Nutrient.vitaminD: ?row.vitaminDUg,
    Nutrient.vitaminE: ?row.vitaminEMg,
    Nutrient.vitaminK: ?row.vitaminKUg,
    Nutrient.vitaminB6: ?row.vitaminB6Mg,
    Nutrient.vitaminB12: ?row.vitaminB12Ug,
    Nutrient.folate: ?row.folateUg,
  };

  /// What [amount] pieces hold: the value of one piece times [amount], for each
  /// nutrient recorded. Nothing is rounded here.
  static Map<Nutrient, double> times(
    Map<Nutrient, double> perPiece,
    double amount,
  ) => {
    for (final MapEntry(key: nutrient, value: value) in perPiece.entries)
      nutrient: value * amount,
  };
}

/// The total of one nutrient over some food items.
class NutrientTotal {
  const NutrientTotal(this.amount, {required this.incomplete});

  /// No item has a value for this nutrient.
  const NutrientTotal.notRecorded() : amount = null, incomplete = false;

  /// The unrounded sum, or null if it was not recorded.
  final double? amount;

  /// Some items have a value and at least one has none, so the real total may
  /// be higher.
  final bool incomplete;

  @override
  bool operator ==(Object other) =>
      other is NutrientTotal &&
      other.amount == amount &&
      other.incomplete == incomplete;

  @override
  int get hashCode => Object.hash(amount, incomplete);

  @override
  String toString() => 'NutrientTotal($amount, incomplete: $incomplete)';
}

/// How an amount consumed compares with the user's own daily target
/// (DESIGN §6.7). It is arithmetic only: nothing here judges the result.
sealed class Progress {
  const Progress();
}

/// The user has set no target.
final class NoTarget extends Progress {
  const NoTarget();
}

/// The target is not yet passed: [amount] is left, and it may be 0.
final class Remaining extends Progress {
  const Remaining(this.amount);

  final double amount;
}

/// The target is passed by [amount].
final class Exceeded extends Progress {
  const Exceeded(this.amount);

  final double amount;
}
