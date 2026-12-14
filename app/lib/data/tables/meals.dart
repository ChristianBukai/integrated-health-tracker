import 'package:drift/drift.dart';

import 'common.dart';

/// The allowed values of the `meal_type` column (DESIGN §6.4).
abstract final class MealType {
  static const breakfast = 'breakfast';
  static const lunch = 'lunch';
  static const dinner = 'dinner';
  static const snack = 'snack';

  static const all = [breakfast, lunch, dinner, snack];
}

/// Meals. What was eaten is in [MealItems] (DESIGN §6.4).
@TableIndex(name: 'meals_local_date', columns: {#localDate})
class Meals extends Table with RecordColumns {
  TextColumn get mealType => text().nullable().check(
    // ignore: recursive_getters
    mealType.isIn(MealType.all),
  )();

  TextColumn get name => text().nullable().check(
    // ignore: recursive_getters
    name.length.isSmallerOrEqualValue(100),
  )();
}

/// The food items of the meals. Deleting a meal deletes its items.
///
/// An empty nutrient column means "not recorded", never zero (FR-25).
@TableIndex(name: 'meal_items_meal_id', columns: {#mealId})
class MealItems extends Table {
  /// UUID version 4.
  TextColumn get id => text()();

  TextColumn get mealId =>
      text().references(Meals, #id, onDelete: KeyAction.cascade)();

  /// The display order, from 0.
  IntColumn get position => integer()();

  TextColumn get name => text().check(
    // ignore: recursive_getters
    name.length.isSmallerOrEqualValue(100),
  )();

  RealColumn get quantity => real().check(
    // ignore: recursive_getters
    quantity.isBiggerThanValue(0),
  )();

  TextColumn get quantityUnit => text().check(
    // ignore: recursive_getters
    quantityUnit.length.isSmallerOrEqualValue(20),
  )();

  // Energy and macronutrients.

  RealColumn get kcal => real().nullable().check(
    // ignore: recursive_getters
    kcal.isBetweenValues(0, 5000),
  )();

  RealColumn get proteinG => real().nullable().check(
    // ignore: recursive_getters
    proteinG.isBetweenValues(0, 1000),
  )();

  RealColumn get carbsG => real().nullable().check(
    // ignore: recursive_getters
    carbsG.isBetweenValues(0, 1000),
  )();

  RealColumn get fatG => real().nullable().check(
    // ignore: recursive_getters
    fatG.isBetweenValues(0, 1000),
  )();

  // The 14 micronutrients of SPEC FR-26, in the units of SPEC §9.3.

  RealColumn get fibreG => real().nullable().check(
    // ignore: recursive_getters
    fibreG.isBiggerOrEqualValue(0),
  )();

  RealColumn get sodiumMg => real().nullable().check(
    // ignore: recursive_getters
    sodiumMg.isBiggerOrEqualValue(0),
  )();

  RealColumn get potassiumMg => real().nullable().check(
    // ignore: recursive_getters
    potassiumMg.isBiggerOrEqualValue(0),
  )();

  RealColumn get calciumMg => real().nullable().check(
    // ignore: recursive_getters
    calciumMg.isBiggerOrEqualValue(0),
  )();

  RealColumn get magnesiumMg => real().nullable().check(
    // ignore: recursive_getters
    magnesiumMg.isBiggerOrEqualValue(0),
  )();

  RealColumn get ironMg => real().nullable().check(
    // ignore: recursive_getters
    ironMg.isBiggerOrEqualValue(0),
  )();

  RealColumn get vitaminAUg => real().nullable().check(
    // ignore: recursive_getters
    vitaminAUg.isBiggerOrEqualValue(0),
  )();

  RealColumn get vitaminCMg => real().nullable().check(
    // ignore: recursive_getters
    vitaminCMg.isBiggerOrEqualValue(0),
  )();

  RealColumn get vitaminDUg => real().nullable().check(
    // ignore: recursive_getters
    vitaminDUg.isBiggerOrEqualValue(0),
  )();

  RealColumn get vitaminEMg => real().nullable().check(
    // ignore: recursive_getters
    vitaminEMg.isBiggerOrEqualValue(0),
  )();

  RealColumn get vitaminKUg => real().nullable().check(
    // ignore: recursive_getters
    vitaminKUg.isBiggerOrEqualValue(0),
  )();

  RealColumn get vitaminB6Mg => real().nullable().check(
    // ignore: recursive_getters
    vitaminB6Mg.isBiggerOrEqualValue(0),
  )();

  RealColumn get vitaminB12Ug => real().nullable().check(
    // ignore: recursive_getters
    vitaminB12Ug.isBiggerOrEqualValue(0),
  )();

  RealColumn get folateUg => real().nullable().check(
    // ignore: recursive_getters
    folateUg.isBiggerOrEqualValue(0),
  )();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
