import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../models/nutrient_totals.dart';
import '../../services/clock.dart';
import '../../services/record_time.dart';
import '../database.dart';
import '../tables/common.dart';
import 'repository_support.dart';

/// A meal with its food items, in display order.
class MealWithItems {
  const MealWithItems(this.meal, this.items);

  final Meal meal;
  final List<MealItem> items;
}

/// The only code that reads and writes meals and their food items.
///
/// Every write runs in a transaction and fails with [SaveFailed], so a meal is
/// saved with all of its items or not at all. A meal has at least one item.
/// An `enteredTime` is the wall time the user chose (see [Clock]).
class MealRepository {
  MealRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Saves a new meal and returns it as stored.
  Future<MealWithItems> save({
    required DateTime enteredTime,
    required List<FoodItem> items,
    String? mealType,
    String? name,
    String? notes,
  }) => guardWrite(
    () => _db.transaction(() async {
      _checkHasItems(items);
      final time = await recordTimeFor(enteredTime, _clock);
      final now = _clock.now().millisecondsSinceEpoch;
      final meal = await _db
          .into(_db.meals)
          .insertReturning(
            MealsCompanion.insert(
              id: const Uuid().v4(),
              occurredAtUtc: time.occurredAtUtc,
              utcOffsetMin: time.utcOffsetMin,
              timeZone: time.timeZone,
              localDate: time.localDate,
              createdAtUtc: now,
              updatedAtUtc: now,
              source: RecordSource.manual,
              notes: Value(trimmedOrNull(notes)),
              mealType: Value(mealType),
              name: Value(trimmedOrNull(name)),
            ),
          );
      return MealWithItems(meal, await _insertItems(meal.id, items));
    }),
  );

  /// Replaces the values and the items of the meal [id] and returns it as
  /// stored. The time is kept if it was left as it was (see
  /// [changedRecordTime]).
  Future<MealWithItems> update(
    String id, {
    required DateTime enteredTime,
    required List<FoodItem> items,
    String? mealType,
    String? name,
    String? notes,
  }) => guardWrite(
    () => _db.transaction(() async {
      _checkHasItems(items);
      final stored = await (_db.select(
        _db.meals,
      )..where(_hasId(id))).getSingleOrNull();
      if (stored == null) throw StateError('No meal to update.');
      final time = await changedRecordTime(
        enteredTime,
        occurredAtUtc: stored.occurredAtUtc,
        utcOffsetMin: stored.utcOffsetMin,
        clock: _clock,
      );
      final rows = await (_db.update(_db.meals)..where(_hasId(id)))
          .writeReturning(
            MealsCompanion(
              occurredAtUtc: Value.absentIfNull(time?.occurredAtUtc),
              utcOffsetMin: Value.absentIfNull(time?.utcOffsetMin),
              timeZone: Value.absentIfNull(time?.timeZone),
              localDate: Value.absentIfNull(time?.localDate),
              updatedAtUtc: Value(_clock.now().millisecondsSinceEpoch),
              notes: Value(trimmedOrNull(notes)),
              mealType: Value(mealType),
              name: Value(trimmedOrNull(name)),
            ),
          );
      // Nothing refers to an item, so the list is simply written anew.
      await (_db.delete(
        _db.mealItems,
      )..where((row) => row.mealId.equals(id))).go();
      return MealWithItems(rows.single, await _insertItems(id, items));
    }),
  );

  /// Removes the meal [id] and, with it, its items. Nothing happens if it is
  /// already gone.
  Future<void> delete(String id) => guardWrite(
    () => _db.transaction(() async {
      await (_db.delete(_db.meals)..where(_hasId(id))).go();
    }),
  );

  /// The meal [id], or null if there is none.
  Future<MealWithItems?> getById(String id) async {
    final meals = _withItems(await _select(_db.meals.id.equals(id)).get());
    return meals.firstOrNull;
  }

  /// The meal [id], or null once there is none. A new value arrives after
  /// every change.
  Stream<MealWithItems?> watchById(String id) =>
      _select(_db.meals.id.equals(id))
          .watch()
          .map((rows) => _withItems(rows).firstOrNull);

  /// The meals of one `local_date`, oldest first (DESIGN §6.6, rule 4). A new
  /// list arrives after every change.
  Stream<List<MealWithItems>> watchByDate(String localDate) =>
      _select(_db.meals.localDate.equals(localDate)).watch().map(_withItems);

  /// The meals from the `local_date` [from] to [to], both included, oldest
  /// first. A new list arrives after every change. Used by the summaries.
  Stream<List<MealWithItems>> watchByDateRange(String from, String to) =>
      _select(_db.meals.localDate.isBetweenValues(from, to))
          .watch()
          .map(_withItems);

  void _checkHasItems(List<FoodItem> items) {
    if (items.isEmpty) throw ArgumentError('A meal needs a food item.');
  }

  Future<List<MealItem>> _insertItems(
    String mealId,
    List<FoodItem> items,
  ) async => [
    for (final (position, item) in items.indexed)
      await _db
          .into(_db.mealItems)
          .insertReturning(
            MealItemsCompanion.insert(
              id: const Uuid().v4(),
              mealId: mealId,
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

  /// The meals that match [filter], one row per food item, in the order to
  /// show. drift runs it again when either table changes.
  JoinedSelectStatement<HasResultSet, dynamic> _select(
    Expression<bool> filter,
  ) =>
      _db.select(_db.meals).join([
          leftOuterJoin(
            _db.mealItems,
            _db.mealItems.mealId.equalsExp(_db.meals.id),
          ),
        ])
        ..where(filter)
        ..orderBy([
          OrderingTerm.asc(_db.meals.occurredAtUtc),
          OrderingTerm.asc(_db.meals.createdAtUtc),
          OrderingTerm.asc(_db.meals.id),
          OrderingTerm.asc(_db.mealItems.position),
        ]);

  /// Puts the rows of [_select] back together, one entry per meal.
  List<MealWithItems> _withItems(List<TypedResult> rows) {
    // A map keeps the order in which its keys were added.
    final meals = <String, MealWithItems>{};
    for (final row in rows) {
      final meal = row.readTable(_db.meals);
      final entry = meals.putIfAbsent(meal.id, () => MealWithItems(meal, []));
      final item = row.readTableOrNull(_db.mealItems);
      if (item != null) entry.items.add(item);
    }
    return meals.values.toList();
  }

  Expression<bool> Function($MealsTable) _hasId(String id) =>
      (row) => row.id.equals(id);
}
