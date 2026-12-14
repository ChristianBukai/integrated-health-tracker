import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/meal_repository.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/repositories/saved_meal_repository.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/services/nutrition_calculator.dart';

import '../../test_support/fixed_clock.dart';
import '../../test_support/test_database.dart';

// All names, amounts and times are invented test values.
void main() {
  late AppDatabase database;
  late FixedClock clock;
  late SavedMealRepository repository;
  late MealRepository meals;

  setUp(() {
    database = inMemoryDatabase();
    clock = FixedClock(nowUtc: DateTime.utc(2026, 3, 10, 12));
    repository = SavedMealRepository(database, clock);
    meals = MealRepository(database, clock);
  });

  final eight = DateTime.utc(2026, 3, 10, 8);

  FoodItem food(
    String name, {
    double quantity = 1,
    String unit = 'piece',
    Map<Nutrient, double> nutrients = const {},
  }) => FoodItem(
    name: name,
    quantity: quantity,
    quantityUnit: unit,
    nutrients: nutrients,
  );

  Future<List<SavedMeal>> allSaved() =>
      database.select(database.savedMeals).get();
  Future<List<SavedMealItem>> allSavedItems() =>
      database.select(database.savedMealItems).get();

  /// Everything about some food items, to compare two lists of them.
  List<Object> values(List<FoodItem> items) => [
    for (final item in items)
      [item.name, item.quantity, item.quantityUnit, item.nutrients],
  ];

  group('AC-11.1 saving a saved meal', () {
    test('AC-11.1 a saved meal has the name, items and values it was made '
        'from', () async {
      final everything = {
        for (final (index, nutrient) in Nutrient.values.indexed)
          nutrient: index + 0.5,
      };
      final saved = await repository.save(
        name: '  Test porridge  ',
        items: [
          food('  Oats  ', quantity: 60, unit: '  g  ', nutrients: everything),
          food('Milk', quantity: 200, unit: 'ml'),
        ],
      );

      expect(saved.meal.name, 'Test porridge');
      expect(saved.meal.createdAtUtc, clock.now().millisecondsSinceEpoch);
      expect(saved.meal.updatedAtUtc, clock.now().millisecondsSinceEpoch);

      final stored = (await repository.getById(saved.meal.id))!;
      expect(stored.meal, saved.meal);
      expect([for (final item in stored.items) item.position], [0, 1]);
      expect(
        values(stored.foods),
        values([
          food('Oats', quantity: 60, unit: 'g', nutrients: everything),
          food('Milk', quantity: 200, unit: 'ml'),
        ]),
      );
    });

    test('AC-11.1 a logged meal can be saved as a saved meal', () async {
      final logged = await meals.save(
        enteredTime: eight,
        items: [
          food('Oats', nutrients: {Nutrient.kcal: 228}),
        ],
      );
      final items = [for (final row in logged.items) FoodItem.fromRow(row)];

      final saved = await repository.save(name: 'Porridge', items: items);

      expect(values(saved.foods), values(items));
    });

    test('AC-11.1 without a name or without a food item nothing is '
        'saved', () async {
      for (final name in ['', '   ']) {
        await expectLater(
          repository.save(name: name, items: [food('Oats')]),
          throwsA(isA<SaveFailed>()),
        );
      }
      await expectLater(
        repository.save(name: 'Porridge', items: []),
        throwsA(isA<SaveFailed>()),
      );

      expect(await allSaved(), isEmpty);
      expect(await allSavedItems(), isEmpty);
    });

    test('a failed item leaves no half-saved meal behind', () async {
      await expectLater(
        repository.save(
          name: 'Porridge',
          items: [food('Oats'), food('Milk', quantity: 0)],
        ),
        throwsA(isA<SaveFailed>()),
      );

      expect(await allSaved(), isEmpty);
      expect(await allSavedItems(), isEmpty);
    });
  });

  test('AC-11.4 a meal logged from a saved meal keeps its values when the '
      'saved meal is edited', () async {
    final saved = await repository.save(
      name: 'Porridge',
      items: [
        food('Oats', quantity: 60, unit: 'g', nutrients: {Nutrient.kcal: 228}),
      ],
    );
    final logged = await meals.save(
      enteredTime: eight,
      name: saved.meal.name,
      items: NutritionCalculator.scale(saved.foods, 1),
    );

    await repository.update(
      saved.meal.id,
      name: 'Other porridge',
      items: [
        food('Rye', quantity: 90, unit: 'g', nutrients: {Nutrient.kcal: 999}),
        food('Milk'),
      ],
    );

    final after = (await meals.getById(logged.meal.id))!;
    expect(after.meal, logged.meal);
    expect(after.items, logged.items);
    expect(after.items.single.name, 'Oats');
    expect(after.items.single.kcal, 228);
  });

  group('AC-11.5 renaming, editing and deleting', () {
    test('AC-11.5 a new name and new items are stored', () async {
      final saved = await repository.save(
        name: 'Porridge',
        items: [food('Oats'), food('Milk')],
      );
      clock.nowUtc = DateTime.utc(2026, 3, 11, 12);

      final updated = await repository.update(
        saved.meal.id,
        name: '  Breakfast bowl ',
        items: [
          food('Rye', nutrients: {Nutrient.protein: 3}),
        ],
      );

      final stored = (await repository.getById(saved.meal.id))!;
      expect(stored.meal, updated.meal);
      expect(stored.meal.name, 'Breakfast bowl');
      expect(stored.meal.createdAtUtc, saved.meal.createdAtUtc);
      expect(stored.meal.updatedAtUtc, clock.now().millisecondsSinceEpoch);
      expect([for (final item in stored.items) item.name], ['Rye']);
      expect(await allSavedItems(), hasLength(1));
    });

    test('AC-11.5 an edit that fails changes nothing', () async {
      final saved = await repository.save(
        name: 'Porridge',
        items: [food('Oats')],
      );

      for (final write in [
        () => repository.update(saved.meal.id, name: ' ', items: [food('A')]),
        () => repository.update(saved.meal.id, name: 'New', items: []),
        () => repository.update(
          saved.meal.id,
          name: 'New',
          items: [food('A', quantity: 0)],
        ),
        () => repository.update('missing', name: 'New', items: [food('A')]),
      ]) {
        await expectLater(write(), throwsA(isA<SaveFailed>()));
      }

      expect(await allSaved(), [saved.meal]);
      expect(await allSavedItems(), saved.items);
    });

    test('AC-11.5 deleting a saved meal removes its items and no logged '
        'meal', () async {
      final saved = await repository.save(
        name: 'Porridge',
        items: [food('Oats'), food('Milk')],
      );
      final other = await repository.save(name: 'Soup', items: [food('Leek')]);
      final logged = await meals.save(enteredTime: eight, items: saved.foods);

      await repository.delete(saved.meal.id);
      // Deleting again does nothing.
      await repository.delete(saved.meal.id);

      expect(await allSaved(), [other.meal]);
      expect(await allSavedItems(), other.items);
      expect(await repository.getById(saved.meal.id), isNull);
      final after = (await meals.getById(logged.meal.id))!;
      expect(after.meal, logged.meal);
      expect(after.items, logged.items);
    });
  });

  test('AC-11.2 the saved meals are watched by name, whatever the capitals, '
      'and follow every change', () async {
    List<String> names(List<SavedMealWithItems> list) => [
      for (final entry in list) entry.meal.name,
    ];
    final seen = <List<String>>[];
    final subscription = repository.watchAll().map(names).listen(seen.add);
    addTearDown(subscription.cancel);
    Future<void> next() => pumpEventQueue();

    await next();
    await repository.save(name: 'Soup', items: [food('Leek')]);
    await next();
    final apple = await repository.save(
      name: 'apple snack',
      items: [food('Apple')],
    );
    await next();
    await repository.delete(apple.meal.id);
    await next();

    expect(seen, [
      <String>[],
      ['Soup'],
      ['apple snack', 'Soup'],
      ['Soup'],
    ]);
  });
}
