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
