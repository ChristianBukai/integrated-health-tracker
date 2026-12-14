import 'package:drift/drift.dart';

/// Meals saved to be logged again (FR-28). What is in one is in
/// [SavedMealItems] (DESIGN §6.4).
///
/// A logged meal is a copy and has no link back to the saved meal.
class SavedMeals extends Table {
  /// UUID version 4.
  TextColumn get id => text()();

  TextColumn get name => text().check(
    // ignore: recursive_getters
    name.length.isSmallerOrEqualValue(100),
  )();

  IntColumn get createdAtUtc => integer()();

  IntColumn get updatedAtUtc => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// The food items of the saved meals. Deleting a saved meal deletes its items.
///
/// The columns are those of `meal_items`, with `saved_meal_id` in place of
/// `meal_id`. An empty nutrient column means "not recorded", never zero.
@TableIndex(name: 'saved_meal_items_saved_meal_id', columns: {#savedMealId})
class SavedMealItems extends Table {
  /// UUID version 4.
  TextColumn get id => text()();

  TextColumn get savedMealId =>
      text().references(SavedMeals, #id, onDelete: KeyAction.cascade)();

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
