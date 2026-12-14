import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/services/nutrition_calculator.dart';

// All foods and values are invented. The meals are those of DESIGN §17.4.
void main() {
  FoodItem food([Map<Nutrient, double> nutrients = const {}]) => FoodItem(
    name: 'Test food',
    quantity: 1,
    quantityUnit: 'piece',
    nutrients: nutrients,
  );

  test('there are 4 energy and macro values and 14 micronutrients', () {
    expect(Nutrient.values, hasLength(18));
    expect(Nutrient.micronutrients, hasLength(14));
  });

  test('AC-10.5 meal total is the sum of its items, 200 and 350 kcal giving '
      '550', () {
    final totals = NutritionCalculator.totals([
      food({Nutrient.kcal: 200}),
      food({Nutrient.kcal: 350}),
    ]);

    expect(totals[Nutrient.kcal], const NutrientTotal(550, incomplete: false));
  });

  test('AC-10.5 the same applies to every nutrient', () {
    final totals = NutritionCalculator.totals([
      food({for (final nutrient in Nutrient.values) nutrient: 2}),
      food({for (final nutrient in Nutrient.values) nutrient: 3.5}),
    ]);

    expect(totals.keys, Nutrient.values);
    expect(totals.values.toSet(), {
      const NutrientTotal(5.5, incomplete: false),
    });
  });

  test('AC-10.6 a total is marked incomplete if one item has no value', () {
    for (final items in [
      [
        food({Nutrient.kcal: 200}),
        food(),
      ],
      // In either order.
      [
        food(),
        food({Nutrient.kcal: 200}),
      ],
    ]) {
      expect(
        NutritionCalculator.totals(items)[Nutrient.kcal],
        const NutrientTotal(200, incomplete: true),
      );
    }
  });

  test('AC-10.6 a total with no value at all is "not recorded", not 0', () {
    final totals = NutritionCalculator.totals([food(), food()]);

    expect(totals[Nutrient.kcal], const NutrientTotal.notRecorded());
    expect(totals[Nutrient.kcal]!.amount, isNull);
  });

  test('AC-10.6 a recorded 0 is a value, not a missing one', () {
    final totals = NutritionCalculator.totals([
      food({Nutrient.carbs: 0}),
    ]);

    expect(totals[Nutrient.carbs], const NutrientTotal(0, incomplete: false));
  });

  test('AC-11.3 1.5 servings of 400 kcal and 20 g protein are 600 kcal and '
      '30 g', () {
    final scaled = NutritionCalculator.scale([
      food({Nutrient.kcal: 400, Nutrient.protein: 20}),
    ], 1.5);

    final totals = NutritionCalculator.totals(scaled);
    expect(totals[Nutrient.kcal], const NutrientTotal(600, incomplete: false));
    expect(
      totals[Nutrient.protein],
      const NutrientTotal(30, incomplete: false),
    );
  });

  test('AC-11.3 every quantity and nutrient of every item is multiplied, and '
      'a missing value stays missing', () {
    final items = [
      FoodItem(
        name: 'First food',
        quantity: 60,
        quantityUnit: 'g',
        nutrients: {for (final nutrient in Nutrient.values) nutrient: 4},
      ),
      const FoodItem(name: 'Second food', quantity: 2, quantityUnit: 'piece'),
    ];

    final scaled = NutritionCalculator.scale(items, 2.5);

    expect(
      [
        for (final item in scaled)
          (item.name, item.quantity, item.quantityUnit),
      ],
      [('First food', 150.0, 'g'), ('Second food', 5.0, 'piece')],
    );
    expect(scaled.first.nutrients.keys, Nutrient.values);
    expect(scaled.first.nutrients.values.toSet(), {10.0});
    expect(scaled.last.nutrients, isEmpty);
    // The items copied from are left as they were.
    expect(items.first.quantity, 60);
    expect(items.first.nutrients[Nutrient.kcal], 4);
  });

  test('AC-11.3 servings must be more than 0 and at most 10', () {
    final items = [
      food({Nutrient.kcal: 100}),
    ];

    expect(NutritionCalculator.scale(items, 10).single.quantity, 10);
    for (final servings in [0.0, -1.0, 10.01, double.nan]) {
      expect(
        () => NutritionCalculator.scale(items, servings),
        throwsArgumentError,
      );
    }
  });

  test('AC-10.5 AC-10.6 the meals of the hand-calculated test day', () {
    final breakfast = NutritionCalculator.totals([
      food({
        Nutrient.kcal: 228,
        Nutrient.protein: 8.0,
        Nutrient.carbs: 40.0,
        Nutrient.fat: 4.0,
        Nutrient.fibre: 6.0,
      }),
      food({
        Nutrient.kcal: 92,
        Nutrient.protein: 6.6,
        Nutrient.carbs: 9.6,
        Nutrient.fat: 3.0,
        Nutrient.calcium: 240,
      }),
    ]);
    final lunch = NutritionCalculator.totals([
      food({
        Nutrient.kcal: 248,
        Nutrient.protein: 46.5,
        Nutrient.carbs: 0.0,
        Nutrient.fat: 5.4,
      }),
      food({
        Nutrient.kcal: 234,
        Nutrient.protein: 4.9,
        Nutrient.carbs: 51.5,
        Nutrient.fat: 0.5,
      }),
      food({Nutrient.carbs: 6.0, Nutrient.fibre: 3.0}),
    ]);

    expect(
      breakfast[Nutrient.kcal],
      const NutrientTotal(320, incomplete: false),
    );
    expect(
      breakfast[Nutrient.calcium],
      const NutrientTotal(240, incomplete: true),
    );
    expect(lunch[Nutrient.kcal], const NutrientTotal(482, incomplete: true));
    expect(lunch[Nutrient.carbs]!.amount, closeTo(57.5, 1e-9));
    expect(lunch[Nutrient.carbs]!.incomplete, isFalse);
    expect(lunch[Nutrient.iron], const NutrientTotal.notRecorded());
  });
}
