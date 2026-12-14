import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/repositories/target_repository.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';

import '../../test_support/fixed_clock.dart';
import '../../test_support/test_database.dart';

// All amounts and days are invented test values.
void main() {
  late AppDatabase database;
  late FixedClock clock;
  late TargetRepository repository;

  setUp(() {
    database = inMemoryDatabase();
    clock = FixedClock(nowUtc: DateTime.utc(2026, 3, 10, 12));
    repository = TargetRepository(database, clock);
  });

  /// (measure, amount, day) of every stored nutrition target.
  Future<List<(String, double?, String)>> nutritionRows() async => [
    for (final row in (await repository.getRows()).nutrition)
      (row.measure, row.dailyAmount, row.effectiveFrom),
  ];

  Future<List<(int?, String)>> waterRows() async => [
    for (final row in (await repository.getRows()).water)
      (row.dailyAmountMl, row.effectiveFrom),
  ];

  group('nutrition targets', () {
    test('AC-12.1 a target of each of the 18 nutrients is stored under its '
        'measure', () async {
      for (final (index, nutrient) in Nutrient.values.indexed) {
        await repository.setNutritionTarget(
          nutrient,
          index + 0.5,
          effectiveFrom: '2026-03-10',
        );
      }

      final rows = await nutritionRows();

      expect(rows, hasLength(18));
      expect(
        {for (final (measure, amount, _) in rows) measure: amount},
        {
          'kcal': 0.5,
          'protein_g': 1.5,
          'carbs_g': 2.5,
          'fat_g': 3.5,
          'fibre_g': 4.5,
          'sodium_mg': 5.5,
          'potassium_mg': 6.5,
          'calcium_mg': 7.5,
          'magnesium_mg': 8.5,
          'iron_mg': 9.5,
          'vitamin_a_ug': 10.5,
          'vitamin_c_mg': 11.5,
          'vitamin_d_ug': 12.5,
          'vitamin_e_mg': 13.5,
          'vitamin_k_ug': 14.5,
          'vitamin_b6_mg': 15.5,
          'vitamin_b12_ug': 16.5,
          'folate_ug': 17.5,
        },
      );
    });

    test('AC-12.1 changing a target on a later day adds a row and keeps the '
        'earlier one', () async {
      await repository.setNutritionTarget(
        Nutrient.kcal,
        2000,
        effectiveFrom: '2026-03-01',
      );
      await repository.setNutritionTarget(
        Nutrient.kcal,
        1800,
        effectiveFrom: '2026-03-10',
      );

      expect(await nutritionRows(), [
        ('kcal', 2000.0, '2026-03-01'),
        ('kcal', 1800.0, '2026-03-10'),
      ]);
    });

    test('AC-12.1 AC-12.4 changing a target again on the same day replaces the '
        'row', () async {
      final first = await repository.setNutritionTarget(
        Nutrient.protein,
        100,
        effectiveFrom: '2026-03-10',
      );
      clock.nowUtc = clock.nowUtc.add(const Duration(hours: 1));
      final second = await repository.setNutritionTarget(
        Nutrient.protein,
        120,
        effectiveFrom: '2026-03-10',
      );

      expect(second.id, first.id);
      expect(second.dailyAmount, 120);
      expect(second.updatedAtUtc, clock.now().millisecondsSinceEpoch);
      expect(await nutritionRows(), [('protein_g', 120.0, '2026-03-10')]);
    });

    test(
      'AC-12.1 clearing a target stores "no target" from that day',
      () async {
        await repository.setNutritionTarget(
          Nutrient.fat,
          70,
          effectiveFrom: '2026-03-01',
        );

        final cleared = await repository.setNutritionTarget(
          Nutrient.fat,
          null,
          effectiveFrom: '2026-03-10',
        );

        expect(cleared.dailyAmount, isNull);
        expect(await nutritionRows(), [
          ('fat_g', 70.0, '2026-03-01'),
          ('fat_g', null, '2026-03-10'),
        ]);
      },
    );

    test('AC-12.6 the database refuses a target of 0 or less', () async {
      for (final amount in [0.0, -1.0]) {
        await expectLater(
          repository.setNutritionTarget(
            Nutrient.kcal,
            amount,
            effectiveFrom: '2026-03-10',
          ),
          throwsA(isA<SaveFailed>()),
        );
      }

      expect(await nutritionRows(), isEmpty);
    });
  });

  group('the water target', () {
    test('AC-16.3 it is set, changed and cleared with a date, like a nutrition '
        'target', () async {
      await repository.setWaterTarget(2000, effectiveFrom: '2026-03-01');
      await repository.setWaterTarget(2500, effectiveFrom: '2026-03-05');
      // Twice on one day: the last value is kept.
      await repository.setWaterTarget(3000, effectiveFrom: '2026-03-05');
      await repository.setWaterTarget(null, effectiveFrom: '2026-03-10');

      expect(await waterRows(), [
        (2000, '2026-03-01'),
        (3000, '2026-03-05'),
        (null, '2026-03-10'),
      ]);
    });

    test('AC-16.3 AC-12.6 the database refuses a water target of 0 or '
        'less', () async {
      for (final amount in [0, -250]) {
        await expectLater(
          repository.setWaterTarget(amount, effectiveFrom: '2026-03-10'),
          throwsA(isA<SaveFailed>()),
        );
      }

      expect(await waterRows(), isEmpty);
    });
  });

  group('several targets at once', () {
    test('AC-12.1 AC-16.3 only the measures given are written', () async {
      await repository.setAll(
        nutrition: {Nutrient.kcal: 2000, Nutrient.iron: 14},
        water: (dailyAmountMl: 2000),
        effectiveFrom: '2026-03-01',
      );
      await repository.setAll(
        nutrition: {Nutrient.iron: null},
        effectiveFrom: '2026-03-10',
      );

      expect(
        await nutritionRows(),
        unorderedEquals([
          ('kcal', 2000.0, '2026-03-01'),
          ('iron_mg', 14.0, '2026-03-01'),
          ('iron_mg', null, '2026-03-10'),
        ]),
      );
      expect(await waterRows(), [(2000, '2026-03-01')]);
    });

    test('AC-12.1 they are stored all together or not at all', () async {
      await expectLater(
        repository.setAll(
          nutrition: {Nutrient.kcal: 2000, Nutrient.protein: -1},
          water: (dailyAmountMl: 2000),
          effectiveFrom: '2026-03-10',
        ),
        throwsA(isA<SaveFailed>()),
      );

      expect(await nutritionRows(), isEmpty);
      expect(await waterRows(), isEmpty);
    });
  });

  test('AC-12.1 the watched targets arrive again after every change', () async {
    final seen = repository
        .watchRows()
        .map((rows) => (rows.nutrition.length, rows.water.length))
        .distinct();
    final expectation = expectLater(
      seen,
      emitsInOrder([(0, 0), (1, 0), (1, 1)]),
    );
    await pumpEventQueue();

    await repository.setNutritionTarget(
      Nutrient.kcal,
      2000,
      effectiveFrom: '2026-03-10',
    );
    await pumpEventQueue();
    await repository.setWaterTarget(2000, effectiveFrom: '2026-03-10');

    await expectation;
  });
}
