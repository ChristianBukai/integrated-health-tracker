// The hand-calculated test data of DESIGN §17.4. All foods and figures are
// invented; none of it is real health data.
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/services_scope.dart';

/// Tuesday 10 March 2026, the date `FixedClock` shows unless told otherwise.
const testDay = '2026-03-10';

FoodItem _food(
  String name,
  double quantity,
  String unit,
  Map<Nutrient, double> nutrients,
) => FoodItem(
  name: name,
  quantity: quantity,
  quantityUnit: unit,
  nutrients: nutrients,
);

/// The breakfast, lunch and snack of the test day, as they were typed in.
final testDayMeals = [
  (
    time: DateTime.utc(2026, 3, 10, 7, 30),
    mealType: 'breakfast',
    items: [
      _food('Oats', 60, 'g', {
        Nutrient.kcal: 228,
        Nutrient.protein: 8.0,
        Nutrient.carbs: 40.0,
        Nutrient.fat: 4.0,
        Nutrient.fibre: 6.0,
      }),
      _food('Milk', 200, 'ml', {
        Nutrient.kcal: 92,
        Nutrient.protein: 6.6,
        Nutrient.carbs: 9.6,
        Nutrient.fat: 3.0,
        Nutrient.calcium: 240,
      }),
    ],
  ),
  (
    time: DateTime.utc(2026, 3, 10, 12, 45),
    mealType: 'lunch',
    items: [
      _food('Chicken', 150, 'g', {
        Nutrient.kcal: 248,
        Nutrient.protein: 46.5,
        Nutrient.carbs: 0.0,
        Nutrient.fat: 5.4,
      }),
      _food('Rice', 180, 'g', {
        Nutrient.kcal: 234,
        Nutrient.protein: 4.9,
        Nutrient.carbs: 51.5,
        Nutrient.fat: 0.5,
      }),
      _food('Salad', 1, 'bowl', {Nutrient.carbs: 6.0, Nutrient.fibre: 3.0}),
    ],
  ),
  (
    time: DateTime.utc(2026, 3, 10, 16),
    mealType: 'snack',
    items: [
      _food('Apple', 1, 'piece', {
        Nutrient.kcal: 95,
        Nutrient.protein: 0.5,
        Nutrient.carbs: 25.0,
        Nutrient.fat: 0.3,
        Nutrient.fibre: 4.4,
      }),
    ],
  ),
];

/// The water entries of the test day, 1,080 ml together.
final testDayWater = [
  (time: DateTime.utc(2026, 3, 10, 8), amountMl: 250),
  (time: DateTime.utc(2026, 3, 10, 11), amountMl: 500),
  (time: DateTime.utc(2026, 3, 10, 15, 30), amountMl: 330),
];

/// Stores the targets of the test day, with their history: 2,000 kcal from
/// 1 March, changed to 1,800 on 10 March. Fat has none.
Future<void> storeTestTargets(AppServices services) async {
  await services.targets.setTargets(
    nutrition: {
      Nutrient.kcal: 2000,
      Nutrient.protein: 120,
      Nutrient.carbs: 250,
    },
    water: (dailyAmountMl: 2000),
    effectiveFrom: '2026-03-01',
  );
  await services.targets.setNutritionTarget(
    Nutrient.kcal,
    1800,
    effectiveFrom: testDay,
  );
}

/// Stores the test day's meals, water entries and targets.
Future<void> storeTestDay(AppServices services) async {
  for (final meal in testDayMeals) {
    await services.meal.save(
      enteredTime: meal.time,
      mealType: meal.mealType,
      items: meal.items,
    );
  }
  for (final water in testDayWater) {
    await services.water.save(
      enteredTime: water.time,
      amountMl: water.amountMl,
    );
  }
  await storeTestTargets(services);
}
