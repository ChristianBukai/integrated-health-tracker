import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/meal_repository.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';

import '../../test_support/fixed_clock.dart';
import '../../test_support/test_database.dart';

// All names, amounts and times are invented test values.
void main() {
  late AppDatabase database;
  late FixedClock clock;
  late MealRepository repository;

  setUp(() {
    database = inMemoryDatabase();
    clock = FixedClock(nowUtc: DateTime.utc(2026, 3, 10, 12));
    repository = MealRepository(database, clock);
  });

  final eight = DateTime.utc(2026, 3, 10, 8);
  int utc(int hour, [int minute = 0]) =>
      DateTime.utc(2026, 3, 10, hour, minute).millisecondsSinceEpoch;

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

  Future<List<Meal>> allMeals() => database.select(database.meals).get();
  Future<List<MealItem>> allItems() =>
      database.select(database.mealItems).get();

  Future<MealWithItems> save({String? name, List<FoodItem>? items}) =>
      repository.save(
        enteredTime: eight,
        name: name,
        items: items ?? [food('Apple')],
      );

  List<String> names(List<MealItem> items) => [
    for (final item in items) item.name,
  ];

  test('AC-10.1 a meal is saved with its time, type, name, notes and items in '
      'their order', () async {
    final saved = await repository.save(
      enteredTime: eight,
      mealType: 'breakfast',
      name: '  Test porridge  ',
      notes: '  at home  ',
      items: [
        food('  Oats  ', quantity: 60, unit: '  g  '),
        food('Milk', quantity: 200, unit: 'ml'),
      ],
    );

    expect(saved.meal.mealType, 'breakfast');
    expect(saved.meal.name, 'Test porridge');
    expect(saved.meal.notes, 'at home');
    expect(saved.meal.occurredAtUtc, utc(7));
    expect(saved.meal.utcOffsetMin, 60);
    expect(saved.meal.timeZone, 'Europe/Bratislava');
    expect(saved.meal.localDate, '2026-03-10');
    expect(saved.meal.createdAtUtc, utc(12));
    expect(saved.meal.source, 'manual');
    expect(
      [
        for (final item in saved.items)
          (
            item.mealId == saved.meal.id,
            item.position,
            item.name,
            item.quantity,
            item.quantityUnit,
          ),
      ],
      [(true, 0, 'Oats', 60.0, 'g'), (true, 1, 'Milk', 200.0, 'ml')],
    );
    final read = (await repository.getById(saved.meal.id))!;
    expect(read.meal, saved.meal);
    expect(read.items, saved.items);
  });

  test('AC-10.1 meal type and name are optional', () async {
    final saved = await save(name: '  ');

    expect(saved.meal.mealType, isNull);
    expect(saved.meal.name, isNull);
    expect(saved.meal.notes, isNull);
  });

  test('AC-10.1 AC-10.4 all 18 nutrients of an item are stored, each in its '
      'own column, and an empty one stays empty', () async {
    // A different value for every nutrient, so that a mix-up would show.
    final all = {
      for (final nutrient in Nutrient.values) nutrient: nutrient.index + 1.5,
    };

    final saved = await save(
      items: [
        food('Everything', nutrients: all),
        food('Nothing'),
      ],
    );

    final full = saved.items.first;
    expect(
      [full.kcal, full.proteinG, full.carbsG, full.fatG, full.fibreG],
      [1.5, 2.5, 3.5, 4.5, 5.5],
    );
    expect(
      [
        full.sodiumMg,
        full.potassiumMg,
        full.calciumMg,
        full.magnesiumMg,
        full.ironMg,
      ],
      [6.5, 7.5, 8.5, 9.5, 10.5],
    );
    expect(
      [
        full.vitaminAUg,
        full.vitaminCMg,
        full.vitaminDUg,
        full.vitaminEMg,
        full.vitaminKUg,
        full.vitaminB6Mg,
        full.vitaminB12Ug,
        full.folateUg,
      ],
      [11.5, 12.5, 13.5, 14.5, 15.5, 16.5, 17.5, 18.5],
    );
    expect(FoodItem.fromRow(full).nutrients, all);
    expect(FoodItem.fromRow(saved.items.last).nutrients, isEmpty);
    expect(saved.items.last.kcal, isNull);
  });

  test('AC-26.1 update changes the values, and items can be added, changed and '
      'removed', () async {
    final saved = await repository.save(
      enteredTime: eight,
      mealType: 'breakfast',
      name: 'Test porridge',
      notes: 'note',
      items: [food('Oats'), food('Milk')],
    );
    clock
      ..zone = TestZone.london
      ..nowUtc = DateTime.utc(2026, 3, 10, 13);

    final updated = await repository.update(
      saved.meal.id,
      enteredTime: eight,
      mealType: 'snack',
      items: [food('Milk', quantity: 3), food('Honey')],
    );

    expect(updated.meal.id, saved.meal.id);
    expect(updated.meal.mealType, 'snack');
    expect(updated.meal.name, isNull);
    expect(updated.meal.notes, isNull);
    // The time was left as it was.
    expect(updated.meal.occurredAtUtc, saved.meal.occurredAtUtc);
    expect(updated.meal.timeZone, 'Europe/Bratislava');
    expect(updated.meal.createdAtUtc, saved.meal.createdAtUtc);
    expect(updated.meal.updatedAtUtc, utc(13));
    expect(names(updated.items), ['Milk', 'Honey']);
    expect(updated.items.first.quantity, 3);
    expect(await allMeals(), [updated.meal]);
    expect(names(await allItems()), ['Milk', 'Honey']);
  });

  test(
    'AC-26.1 update with a new time recalculates the time columns',
    () async {
      final saved = await save();

      final updated = await repository.update(
        saved.meal.id,
        enteredTime: DateTime.utc(2026, 3, 9, 21, 30),
        items: [food('Apple')],
      );

      expect(
        updated.meal.occurredAtUtc,
        DateTime.utc(2026, 3, 9, 20, 30).millisecondsSinceEpoch,
      );
      expect(updated.meal.localDate, '2026-03-09');
    },
  );

  test('delete removes only that meal and its items, and may be '
      'repeated', () async {
    final gone = await save(name: 'Gone', items: [food('A'), food('B')]);
    final kept = await save(name: 'Kept', items: [food('C')]);

    await repository.delete(gone.meal.id);
    await repository.delete(gone.meal.id);

    expect(await repository.getById(gone.meal.id), isNull);
    expect(await allMeals(), [kept.meal]);
    // The cascade: no item is left without its meal.
    expect(names(await allItems()), ['C']);
  });

  test('watchByDate shows one day in time order, with each meal\'s items, and '
      'follows changes', () async {
    await repository.save(
      enteredTime: DateTime.utc(2026, 3, 9, 8),
      name: 'Other day',
      items: [food('X')],
    );
    final expectation = expectLater(
      repository
          .watchByDate('2026-03-10')
          .map(
            (meals) => [
              for (final meal in meals)
                '${meal.meal.name}: ${names(meal.items).join(', ')}',
            ],
          ),
      emitsInOrder([
        isEmpty,
        ['Later: C'],
        ['Earlier: B, A', 'Later: C'],
        ['Earlier: B', 'Later: C'],
      ]),
    );
    await pumpEventQueue();

    await repository.save(
      enteredTime: DateTime.utc(2026, 3, 10, 11),
      name: 'Later',
      items: [food('C')],
    );
    await pumpEventQueue();
    final earlier = await save(name: 'Earlier', items: [food('B'), food('A')]);
    await pumpEventQueue();
    await repository.update(
      earlier.meal.id,
      enteredTime: eight,
      name: 'Earlier',
      items: [food('B')],
    );

    await expectation;
  });

  test('watchById follows one meal until it is gone', () async {
    final saved = await save(name: 'First');
    final expectation = expectLater(
      repository.watchById(saved.meal.id).map((meal) => meal?.meal.name),
      emitsInOrder(['First', 'Second', null]),
    );
    await pumpEventQueue();

    await repository.update(
      saved.meal.id,
      enteredTime: eight,
      name: 'Second',
      items: [food('Apple')],
    );
    await pumpEventQueue();
    await repository.delete(saved.meal.id);

    await expectation;
  });

  group('a failed write throws SaveFailed and changes nothing', () {
    final saveFailed = throwsA(isA<SaveFailed>());

    test('AC-10.2 a meal without a food item is not saved', () async {
      await expectLater(save(items: []), saveFailed);

      expect(await allMeals(), isEmpty);
    });

    test('save outside the limits: not even the meal or the good items '
        'remain', () async {
      final bad = [
        food('n' * 101),
        food('x', quantity: 0),
        food('x', unit: 'u' * 21),
        food('x', nutrients: {Nutrient.kcal: 5000.5}),
        food('x', nutrients: {Nutrient.protein: 1000.5}),
        food('x', nutrients: {Nutrient.carbs: 1000.5}),
        food('x', nutrients: {Nutrient.fat: -1}),
        food('x', nutrients: {Nutrient.folate: -1}),
      ];
      for (final item in bad) {
        await expectLater(save(items: [food('Good'), item]), saveFailed);
      }
      await expectLater(
        repository.save(
          enteredTime: eight,
          mealType: 'brunch',
          items: [food('Good')],
        ),
        saveFailed,
      );
      await expectLater(save(name: 'n' * 101), saveFailed);

      expect(await allMeals(), isEmpty);
      expect(await allItems(), isEmpty);
    });

    test('update keeps the meal and its old items', () async {
      final saved = await save(name: 'Kept', items: [food('A'), food('B')]);

      await expectLater(
        repository.update(
          saved.meal.id,
          enteredTime: eight,
          name: 'Changed',
          items: [food('C'), food('x', quantity: -1)],
        ),
        saveFailed,
      );
      await expectLater(
        repository.update(saved.meal.id, enteredTime: eight, items: []),
        saveFailed,
      );
      await expectLater(
        repository.update('no-such-id', enteredTime: eight, items: [food('C')]),
        saveFailed,
      );

      expect(await allMeals(), [saved.meal]);
      expect(await allItems(), saved.items);
    });

    test('a database that cannot write', () async {
      await database.customStatement('PRAGMA query_only = ON');

      await expectLater(save(), saveFailed);
      await expectLater(repository.delete('any'), saveFailed);
    });
  });
}
