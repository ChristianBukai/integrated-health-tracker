import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../models/nutrient_totals.dart';
import '../../services/clock.dart';
import '../database.dart';
import 'repository_support.dart';

/// A saved meal with its food items, in display order.
class SavedMealWithItems {
  const SavedMealWithItems(this.meal, this.items);

  final SavedMeal meal;
  final List<SavedMealItem> items;

  /// The items as food items, to copy into a meal or to edit.
  List<FoodItem> get foods => [
    for (final row in items) FoodItem.fromSavedRow(row),
  ];
}

/// The only code that reads and writes saved meals and their food items.
///
/// Every write runs in a transaction and fails with [SaveFailed], so a saved
/// meal is saved with all of its items or not at all. It has a name and at
/// least one item (AC-11.1). It only ever touches the saved meals: meals
/// already logged are copies and stay as they are (FR-29, FR-30).
class SavedMealRepository {
  SavedMealRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Saves a new saved meal and returns it as stored.
  Future<SavedMealWithItems> save({
    required String name,
    required List<FoodItem> items,
  }) => guardWrite(
    () => _db.transaction(() async {
      _check(name, items);
      final now = _clock.now().millisecondsSinceEpoch;
      final meal = await _db
          .into(_db.savedMeals)
          .insertReturning(
            SavedMealsCompanion.insert(
              id: const Uuid().v4(),
              name: name.trim(),
              createdAtUtc: now,
              updatedAtUtc: now,
            ),
          );
      return SavedMealWithItems(meal, await _insertItems(meal.id, items));
    }),
  );

  /// Replaces the name and the items of the saved meal [id] and returns it as
  /// stored.
  Future<SavedMealWithItems> update(
    String id, {
    required String name,
    required List<FoodItem> items,
  }) => guardWrite(
    () => _db.transaction(() async {
      _check(name, items);
      final rows = await (_db.update(_db.savedMeals)..where(_hasId(id)))
          .writeReturning(
            SavedMealsCompanion(
              name: Value(name.trim()),
              updatedAtUtc: Value(_clock.now().millisecondsSinceEpoch),
            ),
          );
      if (rows.isEmpty) throw StateError('No saved meal to update.');
      // Nothing refers to an item, so the list is simply written anew.
      await (_db.delete(
        _db.savedMealItems,
      )..where((row) => row.savedMealId.equals(id))).go();
      return SavedMealWithItems(rows.single, await _insertItems(id, items));
    }),
  );

  /// Removes the saved meal [id] and, with it, its items. Nothing happens if it
  /// is already gone.
  Future<void> delete(String id) => guardWrite(
    () => _db.transaction(() async {
      await (_db.delete(_db.savedMeals)..where(_hasId(id))).go();
    }),
  );

  /// The saved meal [id], or null if there is none.
  Future<SavedMealWithItems?> getById(String id) async {
    final meals = _withItems(await _select(_db.savedMeals.id.equals(id)).get());
    return meals.firstOrNull;
  }

  /// Every saved meal, by name. A new list arrives after every change.
  Stream<List<SavedMealWithItems>> watchAll() =>
      _select().watch().map(_withItems);

  void _check(String name, List<FoodItem> items) {
    if (name.trim().isEmpty) throw ArgumentError('A saved meal needs a name.');
    if (items.isEmpty) throw ArgumentError('A saved meal needs a food item.');
  }

  Future<List<SavedMealItem>> _insertItems(
    String savedMealId,
    List<FoodItem> items,
  ) async => [
    for (final (position, item) in items.indexed)
      await _db
          .into(_db.savedMealItems)
          .insertReturning(
            SavedMealItemsCompanion.insert(
              id: const Uuid().v4(),
              savedMealId: savedMealId,
              position: position,
              name: item.name.trim(),
              quantity: item.quantity,
              quantityUnit: item.quantityUnit.trim(),
              kcal: Value(item.nutrients[Nutrient.kcal]),
              proteinG: Value(item.nutrients[Nutrient.protein]),
              carbsG: Value(item.nutrients[Nutrient.carbs]),
              fatG: Value(item.nutrients[Nutrient.fat]),
              fibreG: Value(item.nutrients[Nutrient.fibre]),
              sodiumMg: Value(item.nutrients[Nutrient.sodium]),
              potassiumMg: Value(item.nutrients[Nutrient.potassium]),
              calciumMg: Value(item.nutrients[Nutrient.calcium]),
              magnesiumMg: Value(item.nutrients[Nutrient.magnesium]),
              ironMg: Value(item.nutrients[Nutrient.iron]),
              vitaminAUg: Value(item.nutrients[Nutrient.vitaminA]),
              vitaminCMg: Value(item.nutrients[Nutrient.vitaminC]),
              vitaminDUg: Value(item.nutrients[Nutrient.vitaminD]),
              vitaminEMg: Value(item.nutrients[Nutrient.vitaminE]),
              vitaminKUg: Value(item.nutrients[Nutrient.vitaminK]),
              vitaminB6Mg: Value(item.nutrients[Nutrient.vitaminB6]),
              vitaminB12Ug: Value(item.nutrients[Nutrient.vitaminB12]),
              folateUg: Value(item.nutrients[Nutrient.folate]),
            ),
          ),
  ];

  /// The saved meals that match [filter] (all of them without one), one row per
  /// food item, in the order to show. drift runs it again when either table
  /// changes.
  JoinedSelectStatement<HasResultSet, dynamic> _select([
    Expression<bool>? filter,
  ]) {
    final query = _db.select(_db.savedMeals).join([
      leftOuterJoin(
        _db.savedMealItems,
        _db.savedMealItems.savedMealId.equalsExp(_db.savedMeals.id),
      ),
    ]);
    if (filter != null) query.where(filter);
    return query..orderBy([
      // "apple" and "Apple" belong together.
      OrderingTerm.asc(_db.savedMeals.name.collate(Collate.noCase)),
      OrderingTerm.asc(_db.savedMeals.createdAtUtc),
      OrderingTerm.asc(_db.savedMeals.id),
      OrderingTerm.asc(_db.savedMealItems.position),
    ]);
  }

  /// Puts the rows of [_select] back together, one entry per saved meal.
  List<SavedMealWithItems> _withItems(List<TypedResult> rows) {
    // A map keeps the order in which its keys were added.
    final meals = <String, SavedMealWithItems>{};
    for (final row in rows) {
      final meal = row.readTable(_db.savedMeals);
      final entry = meals.putIfAbsent(
        meal.id,
        () => SavedMealWithItems(meal, []),
      );
      final item = row.readTableOrNull(_db.savedMealItems);
      if (item != null) entry.items.add(item);
    }
    return meals.values.toList();
  }

  Expression<bool> Function($SavedMealsTable) _hasId(String id) =>
      (row) => row.id.equals(id);
}
