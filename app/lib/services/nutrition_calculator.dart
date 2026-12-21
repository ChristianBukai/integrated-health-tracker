import '../data/database.dart';
import '../data/repositories/meal_repository.dart';
import '../models/nutrient_totals.dart';

/// The totals of DESIGN §6.7, as pure functions. They are calculated when they
/// are needed and never stored (NFR-05).
abstract final class NutritionCalculator {
  /// The total of every nutrient over [items], for example the items of one
  /// meal. Nothing is rounded here.
  static Map<Nutrient, NutrientTotal> totals(Iterable<FoodItem> items) {
    final all = items.toList();
    return {
      for (final nutrient in Nutrient.values) nutrient: total(all, nutrient),
    };
  }

  /// The total of every nutrient over all food items of all [meals], for
  /// example the meals of one `local_date`, plus the micronutrients of the
  /// [supplements] of that day (DESIGN §6.7).
  ///
  /// A supplement adds its amount times the value of one piece, to the 14
  /// micronutrients only: energy and the macronutrients are meals only. A
  /// supplement without a value for a nutrient (or without an amount) adds
  /// nothing, and does not make the total incomplete; only a food item without
  /// a value does (AC-13.5).
  static Map<Nutrient, NutrientTotal> dailyTotals(
    Iterable<MealWithItems> meals, {
    Iterable<SupplementIntake> supplements = const [],
  }) {
    final foods = [
      for (final meal in meals)
        for (final item in meal.items) FoodItem.fromRow(item),
    ];
    final fromFood = totals(foods);
    final pieces = [
      for (final supplement in supplements)
        if (supplement.amount case final amount?)
          PieceNutrients.times(PieceNutrients.ofIntake(supplement), amount),
    ];
    return {
      for (final nutrient in Nutrient.values)
        nutrient: Nutrient.energyAndMacros.contains(nutrient)
            ? fromFood[nutrient]!
            : _withSupplements(
                fromFood[nutrient]!,
                foods.any((food) => !food.nutrients.containsKey(nutrient)),
                [for (final piece in pieces) ?piece[nutrient]],
              ),
    };
  }

  /// A micronutrient's total over the food items, with the [supplementValues]
  /// added. It is incomplete if a food item has no value ([foodMissing]).
  static NutrientTotal _withSupplements(
    NutrientTotal fromFood,
    bool foodMissing,
    List<double> supplementValues,
  ) {
    if (supplementValues.isEmpty) return fromFood;
    final sum = supplementValues.fold(fromFood.amount ?? 0.0, (a, b) => a + b);
    return NutrientTotal(sum, incomplete: foodMissing);
  }

  /// What is left of [target] after [consumed], or by how much it is exceeded
  /// (AC-13.2). Nothing is rounded here.
  static Progress progress(double consumed, double? target) {
    if (target == null) return const NoTarget();
    final remaining = target - consumed;
    // Adding decimals in binary can leave a total a hair above a target that
    // it meets exactly. Such a hair is not "exceeded".
    if (remaining.abs() < 1e-9) return const Remaining(0);
    return remaining > 0 ? Remaining(remaining) : Exceeded(-remaining);
  }

  /// The most servings of a saved meal that can be logged at once (§6.7).
  static const maxServings = 10.0;

  /// Copies of [items] with every quantity and nutrient value multiplied by
  /// [servings], 0 < servings ≤ 10 (AC-11.3). Nothing is rounded here, and a
  /// value that is not recorded stays not recorded.
  static List<FoodItem> scale(Iterable<FoodItem> items, double servings) {
    if (!(servings > 0 && servings <= maxServings)) {
      throw ArgumentError.value(servings, 'servings');
    }
    return [
      for (final item in items)
        FoodItem(
          name: item.name,
          quantity: item.quantity * servings,
          quantityUnit: item.quantityUnit,
          nutrients: {
            for (final MapEntry(key: nutrient, value: amount)
                in item.nutrients.entries)
              nutrient: amount * servings,
          },
        ),
    ];
  }

  /// The sum of the values there are. It is "not recorded" if there are none,
  /// and incomplete if at least one item has none (AC-10.6).
  static NutrientTotal total(Iterable<FoodItem> items, Nutrient nutrient) {
    double? sum;
    var missing = false;
    for (final item in items) {
      final value = item.nutrients[nutrient];
      if (value == null) {
        missing = true;
      } else {
        sum = (sum ?? 0) + value;
      }
    }
    return sum == null
        ? const NutrientTotal.notRecorded()
        : NutrientTotal(sum, incomplete: missing);
  }
}
