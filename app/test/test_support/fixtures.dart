// The hand-calculated test data of DESIGN §17.4. All foods and figures are
// invented; none of it is real health data.
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/platform/healthkit_adapter.dart';
import 'package:integrated_health_tracker/services_scope.dart';

import 'fake_healthkit_adapter.dart';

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

/// Monday 9 to Sunday 15 March 2026, the test week of DESIGN §17.4. It
/// includes the test day.
const testWeekFirstDay = '2026-03-09';
const testWeekLastDay = '2026-03-15';

/// Stores the test week of DESIGN §17.4: the test day (with its targets) and
/// the records of the six other days, and the sleep that belongs to the Monday
/// after the week.
Future<void> storeTestWeek(AppServices services) async {
  DateTime at(int day, int hour, [int minute = 0]) =>
      DateTime.utc(2026, 3, day, hour, minute);

  Future<void> oneItemMeal(
    int day,
    double kcal,
    double protein,
    double carbs,
    double fat,
  ) => services.meal.save(
    enteredTime: at(day, 12),
    items: [
      _food('Test meal', 1, 'serving', {
        Nutrient.kcal: kcal,
        Nutrient.protein: protein,
        Nutrient.carbs: carbs,
        Nutrient.fat: fat,
      }),
    ],
  );

  Future<void> water(int day, int amountMl) =>
      services.water.save(enteredTime: at(day, 10), amountMl: amountMl);

  Future<void> exercise(int day, String type, int minutes) => services.exercise
      .save(enteredTime: at(day, 18), activityType: type, durationMin: minutes);

  Future<void> sleep(DateTime start, DateTime end) =>
      services.sleep.save(enteredStart: start, enteredEnd: end);

  Future<void> weight(int day, double kg) =>
      services.weight.save(enteredTime: at(day, 7), weightKg: kg);

  Future<void> supplement(int day, String name) =>
      services.supplement.save(enteredTime: at(day, 8), name: name);

  // Mon 09
  await oneItemMeal(9, 1800, 90, 200, 60);
  await water(9, 1500);
  await exercise(9, 'strength', 60);
  await sleep(at(8, 22, 45), at(9, 6, 15));
  await weight(9, 80.0);
  await supplement(9, 'Vitamin D');
  // Tue 10, the test day
  await storeTestDay(services);
  await sleep(at(9, 23), at(10, 7));
  await supplement(10, 'Vitamin D');
  await supplement(10, 'Magnesium');
  // Wed 11
  await water(11, 2000);
  await exercise(11, 'walking', 45);
  await supplement(11, 'Vitamin D');
  // Thu 12
  await oneItemMeal(12, 2103, 100.5, 250.9, 70.8);
  await sleep(at(12, 0, 15), at(12, 7));
  await weight(12, 79.6);
  // Fri 13
  await water(13, 1750);
  // Sat 14
  await exercise(14, 'cardio', 30);
  await sleep(at(13, 23, 30), at(14, 8, 30));
  // Sun 15
  await water(15, 900);
  await weight(15, 79.2);
  // Ends on Mon 16, so it is not in this week.
  await sleep(at(15, 23), at(16, 7));
}

/// Invented glucose readings for the test week (synthetic values only), as
/// moments in UTC. The clock's zone is Bratislava, UTC+1 in March.
///
/// In the week, 5 readings on 3 days: 100 and 110 on Mon 09, 90 on Tue 10, 180
/// and 130 on Thu 12. That is a mean of 610 / 5 = 122, a lowest value of 90 and
/// a highest of 180 mg/dL.
///
/// Next to the week, not in it: 300 at 21:00 on Sun 08 and 40 at 00:30 on Mon
/// 16 (both local time), and 500 in February. The month of March therefore has
/// 7 readings on 5 days.
Future<void> storeTestGlucoseWeek(AppServices services) async {
  GlucoseSample sample(String id, DateTime momentUtc, double mgPerDl) =>
      fakeSample(id, momentUtc, mgPerDl: mgPerDl);

  await services.glucose.importReadings([
    // In the week.
    sample('g-1', DateTime.utc(2026, 3, 9, 10, 0), 100),
    sample('g-2', DateTime.utc(2026, 3, 9, 10, 5), 110),
    sample('g-3', DateTime.utc(2026, 3, 10, 12, 0), 90),
    sample('g-4', DateTime.utc(2026, 3, 12, 8, 0), 180),
    sample('g-5', DateTime.utc(2026, 3, 12, 14, 0), 130),
    // Just outside, by local date: 20:00 UTC is 21:00 on Sun 08, and 23:30 UTC
    // on Sun 15 is 00:30 on Mon 16.
    sample('g-6', DateTime.utc(2026, 3, 8, 20, 0), 300),
    sample('g-7', DateTime.utc(2026, 3, 15, 23, 30), 40),
    // Another month.
    sample('g-8', DateTime.utc(2026, 2, 20, 12, 0), 500),
  ]);
}
