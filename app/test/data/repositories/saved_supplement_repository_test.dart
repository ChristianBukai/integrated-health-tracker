import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/repositories/saved_supplement_repository.dart';
import 'package:integrated_health_tracker/data/repositories/supplement_repository.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';

import '../../test_support/fixed_clock.dart';
import '../../test_support/test_database.dart';

// All names, amounts and times are invented test values, except the starter
// list, which is the one of DESIGN §6.8 (typed in again below, so that a
// mistake in the code cannot also be in the test).
void main() {
  late AppDatabase database;
  late FixedClock clock;
  late SavedSupplementRepository repository;

  setUp(() {
    database = inMemoryDatabase();
    clock = FixedClock(nowUtc: DateTime.utc(2026, 3, 10, 12));
    repository = SavedSupplementRepository(database, clock);
  });

  Future<List<SavedSupplement>> allRows() =>
      database.select(database.savedSupplements).get();

  /// The micronutrient columns that hold a value, by column name.
  Map<String, double> nutrientsOf(SavedSupplement row) {
    final json = row.toJson();
    return {
      for (final column in const [
        'fibreG',
        'sodiumMg',
        'potassiumMg',
        'calciumMg',
        'magnesiumMg',
        'ironMg',
        'vitaminAUg',
        'vitaminCMg',
        'vitaminDUg',
        'vitaminEMg',
        'vitaminKUg',
        'vitaminB6Mg',
        'vitaminB12Ug',
        'folateUg',
      ])
        if (json[column] != null) column: (json[column] as num).toDouble(),
    };
  }

  test('AC-21.1 a saved supplement is stored with its name, usual amount and '
      'unit', () async {
    final saved = await repository.save(
      name: '  Test supplement  ',
      amount: 2,
      unit: '  tablet  ',
    );

    expect(saved.name, 'Test supplement');
    expect(saved.defaultAmount, 2);
    expect(saved.defaultUnit, 'tablet');
    expect(
      saved.createdAtUtc,
      DateTime.utc(2026, 3, 10, 12).millisecondsSinceEpoch,
    );
    expect(saved.updatedAtUtc, saved.createdAtUtc);
    expect(nutrientsOf(saved), isEmpty);
    expect(await repository.getById(saved.id), saved);
    expect(await repository.watchAll().first, contains(saved));
  });

  test('AC-21.1 the amount and the unit are optional', () async {
    final saved = await repository.save(name: 'Test supplement', unit: '  ');

    expect(saved.defaultAmount, isNull);
    expect(saved.defaultUnit, isNull);
  });

  test('AC-21.1 a saved supplement can be changed and deleted', () async {
    final saved = await repository.save(name: 'Test supplement');
    clock.nowUtc = DateTime.utc(2026, 3, 11, 12);

    final changed = await repository.update(
      saved.id,
      name: 'Other supplement',
      amount: 1.5,
      unit: 'capsule',
    );

    expect(changed.id, saved.id);
    expect(changed.name, 'Other supplement');
    expect(changed.defaultAmount, 1.5);
    expect(changed.defaultUnit, 'capsule');
    expect(changed.createdAtUtc, saved.createdAtUtc);
    expect(
      changed.updatedAtUtc,
      DateTime.utc(2026, 3, 11, 12).millisecondsSinceEpoch,
    );

    await repository.delete(saved.id);
    expect(await repository.getById(saved.id), isNull);
    // Deleting what is gone is not an error.
    await repository.delete(saved.id);
  });

  test('AC-21.1 a saved supplement needs a name, and a refused write changes '
      'nothing', () async {
    final before = await allRows();

    for (final write in [
      () => repository.save(name: ' '),
      () => repository.save(name: 'n' * 101),
      () => repository.save(name: 'Test supplement', amount: -1),
      () => repository.save(name: 'Test supplement', unit: 'u' * 21),
    ]) {
      await expectLater(write(), throwsA(isA<SaveFailed>()));
    }
    await expectLater(
      repository.update(before.first.id, name: ''),
      throwsA(isA<SaveFailed>()),
    );
    await expectLater(
      repository.update('missing', name: 'Test supplement'),
      throwsA(isA<SaveFailed>()),
    );

    expect(await allRows(), before);
  });

  test('AC-21.2 the list is sorted by name, ignoring letter case', () async {
    await database.delete(database.savedSupplements).go();
    await repository.save(name: 'banana');
    await repository.save(name: 'Cherry');
    await repository.save(name: 'Apple');

    final names = (await repository.watchAll().first).map((row) => row.name);

    expect(names, ['Apple', 'banana', 'Cherry']);
  });

  test('AC-21.3 changing or deleting a saved supplement leaves the supplement '
      'logged from it as it was', () async {
    final saved = await repository.save(
      name: 'Test supplement',
      amount: 1,
      unit: 'tablet',
    );
    final logged = await SupplementRepository(database, clock).save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      name: saved.name,
      amount: 2,
      amountUnit: saved.defaultUnit,
    );
    Future<List<SupplementIntake>> intakes() =>
        database.select(database.supplementIntakes).get();

    await repository.update(
      saved.id,
      name: 'Other supplement',
      unit: 'capsule',
    );
    expect(await intakes(), [logged]);

    await repository.delete(saved.id);
    expect(await intakes(), [logged]);
  });

  test('AC-21.4 a new database holds the starter list of DESIGN §6.8, one '
      'piece each', () async {
    final rows = await allRows();

    expect(
      {
        for (final row in rows)
          row.name: [row.defaultAmount, row.defaultUnit, nutrientsOf(row)],
      },
      {
        'Ashwagandha 500 mg (GymBeam)': [1.0, 'capsule', <String, double>{}],
        'Creatine': [null, 'g', <String, double>{}],
        'Magnesium bisglycinate (GymBeam)': [
          1.0,
          'capsule',
          {'magnesiumMg': 75.0},
        ],
        "Men's Essentials (GymBeam)": [
          1.0,
          'tablet',
          {
            'magnesiumMg': 42.0,
            'ironMg': 7.25,
            'vitaminAUg': 250.0,
            'vitaminCMg': 120.0,
            'vitaminDUg': 2.5,
            'vitaminEMg': 10.0,
            'vitaminKUg': 37.5,
            'vitaminB6Mg': 2.8,
            'vitaminB12Ug': 5.0,
            'folateUg': 200.0,
          },
        ],
        'Omega 3 (GymBeam)': [
          1.0,
          'capsule',
          {'vitaminEMg': 1.0},
        ],
        'Vitality Complex (GymBeam)': [
          1.0,
          'tablet',
          {
            'magnesiumMg': 60.0,
            'ironMg': 3.5,
            'vitaminAUg': 200.0,
            'vitaminCMg': 250.0,
            'vitaminEMg': 12.0,
            'vitaminB6Mg': 1.4,
            'vitaminB12Ug': 2.5,
            'folateUg': 200.0,
          },
        ],
        'Vitamin D3 Plus 5600 IU (My Power Way)': [
          1.0,
          'capsule',
          {'vitaminDUg': 140.0},
        ],
      },
    );
    expect(rows.map((row) => row.id).toSet(), hasLength(7));
  });

  test('AC-21.5 an edited and a deleted starter entry stay so when the '
      'database is closed and opened again', () async {
    final file = temporaryDatabaseFile();
    final first = openDatabaseFile(file);
    final firstRepository = SavedSupplementRepository(first, clock);
    final starter = await firstRepository.watchAll().first;
    final creatine = starter.singleWhere((row) => row.name == 'Creatine');
    final omega = starter.singleWhere((row) => row.name == 'Omega 3 (GymBeam)');
    await firstRepository.update(
      creatine.id,
      name: 'Creatine powder',
      amount: 5,
      unit: 'g',
    );
    await firstRepository.delete(omega.id);
    final before = await first.select(first.savedSupplements).get();
    await first.close();

    final second = openDatabaseFile(file);
    addTearDown(second.close);
    final after = await SavedSupplementRepository(
      second,
      clock,
    ).watchAll().first;

    expect(before, hasLength(6));
    expect(after.map((row) => row.name), [
      'Ashwagandha 500 mg (GymBeam)',
      'Creatine powder',
      'Magnesium bisglycinate (GymBeam)',
      "Men's Essentials (GymBeam)",
      'Vitality Complex (GymBeam)',
      'Vitamin D3 Plus 5600 IU (My Power Way)',
    ]);
    expect(after.singleWhere((row) => row.id == creatine.id).defaultAmount, 5);
    expect(after.any((row) => row.id == omega.id), isFalse);
    expect(await second.select(second.savedSupplements).get(), hasLength(6));
  });

  test(
    'AC-21.5 editing a starter entry keeps the micronutrients it holds',
    () async {
      final starter = await repository.watchAll().first;
      final essentials = starter.singleWhere(
        (row) => row.name == "Men's Essentials (GymBeam)",
      );

      final changed = await repository.update(
        essentials.id,
        name: 'Test multivitamin',
        amount: 2,
        unit: 'tablet',
      );

      expect(nutrientsOf(changed), nutrientsOf(essentials));
      expect(nutrientsOf(changed), hasLength(10));
    },
  );
  // The micronutrients of one piece, as test data.
  const perPiece = {
    Nutrient.magnesium: 42.0,
    Nutrient.iron: 7.25,
    Nutrient.vitaminC: 120.0,
    Nutrient.fibre: 0.5,
    Nutrient.folate: 200.0,
  };

  test('AC-21.7 the 14 micronutrients of one piece are kept and read again, '
      'a missing one staying missing', () async {
    final all = {
      for (final (index, nutrient) in Nutrient.micronutrients.indexed)
        nutrient: index + 0.5,
    };

    final saved = await repository.save(
      name: 'Test supplement',
      amount: 1,
      unit: 'tablet',
      nutrients: all,
    );

    expect(Nutrient.micronutrients, hasLength(14));
    expect(PieceNutrients.ofSaved(saved), all);
    expect(PieceNutrients.ofSaved((await repository.getById(saved.id))!), all);
    final partial = await repository.save(
      name: 'Other supplement',
      unit: 'tablet',
      nutrients: perPiece,
    );
    expect(PieceNutrients.ofSaved(partial), perPiece);
    expect(partial.sodiumMg, isNull);
    expect(PieceNutrients.ofSaved(await repository.save(name: 'Plain')), {});
  });

  test('AC-21.7 a recorded 0 is a value, not a missing one', () async {
    final saved = await repository.save(
      name: 'Test supplement',
      unit: 'tablet',
      nutrients: {Nutrient.iron: 0},
    );

    expect(PieceNutrients.ofSaved(saved), {Nutrient.iron: 0.0});
  });

  test('AC-21.7 update replaces the micronutrients when they are given, and '
      'keeps them when they are not', () async {
    final saved = await repository.save(
      name: 'Test supplement',
      unit: 'tablet',
      nutrients: perPiece,
    );

    final renamed = await repository.update(
      saved.id,
      name: 'Other supplement',
      unit: 'tablet',
    );
    expect(PieceNutrients.ofSaved(renamed), perPiece);

    final replaced = await repository.update(
      saved.id,
      name: 'Other supplement',
      unit: 'tablet',
      nutrients: {Nutrient.vitaminD: 140},
    );
    expect(PieceNutrients.ofSaved(replaced), {Nutrient.vitaminD: 140.0});

    final emptied = await repository.update(
      saved.id,
      name: 'Other supplement',
      unit: 'tablet',
      nutrients: const {},
    );
    expect(PieceNutrients.ofSaved(emptied), isEmpty);
  });

  test(
    'AC-21.7 a negative micronutrient is refused, and nothing changes',
    () async {
      final saved = await repository.save(
        name: 'Test supplement',
        unit: 'tablet',
        nutrients: perPiece,
      );
      final before = await allRows();

      await expectLater(
        repository.save(
          name: 'Other supplement',
          unit: 'tablet',
          nutrients: {Nutrient.iron: -1},
        ),
        throwsA(isA<SaveFailed>()),
      );
      await expectLater(
        repository.update(
          saved.id,
          name: 'Test supplement',
          unit: 'tablet',
          nutrients: {Nutrient.iron: -1},
        ),
        throwsA(isA<SaveFailed>()),
      );

      expect(await allRows(), before);
    },
  );

  group('the daily check', () {
    test('AC-21.10 a saved supplement has the daily check off unless it is '
        'turned on, and a change keeps or changes it', () async {
      final plain = await repository.save(name: 'Test supplement');
      final checked = await repository.save(
        name: 'Other supplement',
        dailyCheck: true,
      );
      expect((plain.dailyCheck, checked.dailyCheck), (false, true));

      // Without a value the daily check stays as it was.
      final kept = await repository.update(checked.id, name: 'Renamed');
      expect(kept.dailyCheck, isTrue);
      final off = await repository.update(
        checked.id,
        name: 'Renamed',
        dailyCheck: false,
      );
      expect(off.dailyCheck, isFalse);
      final on = await repository.update(
        plain.id,
        name: 'Test supplement',
        dailyCheck: true,
      );
      expect(on.dailyCheck, isTrue);
      expect((await repository.getById(plain.id))!.dailyCheck, isTrue);
      expect((await repository.getById(checked.id))!.dailyCheck, isFalse);
    });

    test('AC-21.10 a new database has the daily check on for Creatine and '
        'for no other starter entry', () async {
      final rows = await allRows();

      expect(rows.where((row) => row.dailyCheck).map((row) => row.name), [
        'Creatine',
      ]);
      expect(rows, hasLength(7));
    });

    test('AC-21.10 only the saved supplements with the daily check are '
        'listed as daily checks, by name', () async {
      await repository.save(name: 'banana powder', dailyCheck: true);
      await repository.save(name: 'Apple extract', dailyCheck: true);
      await repository.save(name: 'Zinc');

      final checks = await repository.getDailyChecks();

      expect(checks.map((row) => row.name), [
        'Apple extract',
        'banana powder',
        'Creatine',
      ]);
    });

    test('AC-21.10 the daily check is kept when the database is closed and '
        'opened again, also after Creatine was edited', () async {
      final file = temporaryDatabaseFile();
      final first = openDatabaseFile(file);
      final firstRepository = SavedSupplementRepository(first, clock);
      final creatine = (await firstRepository.getDailyChecks()).single;
      await firstRepository.update(
        creatine.id,
        name: 'Creatine',
        unit: 'g',
        dailyCheck: false,
      );
      await firstRepository.save(name: 'Test supplement', dailyCheck: true);
      await first.close();

      final second = openDatabaseFile(file);
      addTearDown(second.close);

      expect(
        (await SavedSupplementRepository(
          second,
          clock,
        ).getDailyChecks()).map((row) => row.name),
        ['Test supplement'],
      );
    });
  });
}
