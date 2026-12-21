import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/repositories/saved_supplement_repository.dart';
import 'package:integrated_health_tracker/data/repositories/supplement_repository.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';

import '../../test_support/fixed_clock.dart';
import '../../test_support/test_database.dart';

// All names, amounts and times are invented test values.
void main() {
  late AppDatabase database;
  late FixedClock clock;
  late SupplementRepository repository;

  setUp(() {
    database = inMemoryDatabase();
    clock = FixedClock(nowUtc: DateTime.utc(2026, 3, 10, 12));
    repository = SupplementRepository(database, clock);
  });

  final eight = DateTime.utc(2026, 3, 10, 8);
  int utc(int hour, [int minute = 0]) =>
      DateTime.utc(2026, 3, 10, hour, minute).millisecondsSinceEpoch;

  Future<List<SupplementIntake>> allRows() =>
      database.select(database.supplementIntakes).get();

  Future<SupplementIntake> save({String name = 'Test supplement'}) =>
      repository.save(enteredTime: eight, name: name);

  test('AC-20.1 a record is saved with its name, amount, unit, time and '
      'notes', () async {
    final saved = await repository.save(
      enteredTime: eight,
      name: '  Test supplement  ',
      amount: 1000,
      amountUnit: '  IU  ',
      notes: '  with breakfast  ',
    );

    expect(saved.name, 'Test supplement');
    expect(saved.amount, 1000);
    expect(saved.amountUnit, 'IU');
    expect(saved.notes, 'with breakfast');
    expect(saved.occurredAtUtc, utc(7));
    expect(saved.utcOffsetMin, 60);
    expect(saved.timeZone, 'Europe/Bratislava');
    expect(saved.localDate, '2026-03-10');
    expect(saved.createdAtUtc, utc(12));
    expect(saved.updatedAtUtc, utc(12));
    expect(saved.source, 'manual');
    expect(await repository.getById(saved.id), saved);
  });

  test('AC-20.1 amount, unit and notes are optional: what is left out is '
      'stored as none', () async {
    final saved = await repository.save(
      enteredTime: eight,
      name: 'Test supplement',
      amountUnit: '  ',
      notes: '',
    );

    expect(saved.amount, isNull);
    expect(saved.amountUnit, isNull);
    expect(saved.notes, isNull);
  });

  // The micronutrients of one piece, as test data.
  const perPiece = {
    Nutrient.magnesium: 42.0,
    Nutrient.iron: 7.25,
    Nutrient.vitaminC: 120.0,
    Nutrient.fibre: 0.5,
    Nutrient.folate: 200.0,
  };

  test('AC-21.8 a record stores the micronutrients of one piece, not '
      'multiplied by the amount', () async {
    final saved = await repository.save(
      enteredTime: eight,
      name: 'Test supplement',
      amount: 2,
      amountUnit: 'tablet',
      nutrients: perPiece,
    );

    expect(saved.amount, 2);
    expect(saved.magnesiumMg, 42);
    expect(saved.ironMg, 7.25);
    expect(saved.vitaminCMg, 120);
    expect(saved.fibreG, 0.5);
    expect(saved.folateUg, 200);
    // What was not given is "not recorded", never 0.
    expect(saved.sodiumMg, isNull);
    expect(saved.vitaminDUg, isNull);
    expect(PieceNutrients.ofIntake(saved), perPiece);
    final reread = (await repository.getById(saved.id))!;
    expect(PieceNutrients.ofIntake(reread), perPiece);
  });

  test('AC-21.8 all 14 micronutrients of a logged supplement are stored and '
      'read back, each in its own column', () async {
    // One distinct value per nutrient, typed in with the column it belongs to,
    // so that two swapped columns would show.
    const expected = {
      'fibreG': 1.5,
      'sodiumMg': 2.5,
      'potassiumMg': 3.5,
      'calciumMg': 4.5,
      'magnesiumMg': 5.5,
      'ironMg': 6.5,
      'vitaminAUg': 7.5,
      'vitaminCMg': 8.5,
      'vitaminDUg': 9.5,
      'vitaminEMg': 10.5,
      'vitaminKUg': 11.5,
      'vitaminB6Mg': 12.5,
      'vitaminB12Ug': 13.5,
      'folateUg': 14.5,
    };
    const all = {
      Nutrient.fibre: 1.5,
      Nutrient.sodium: 2.5,
      Nutrient.potassium: 3.5,
      Nutrient.calcium: 4.5,
      Nutrient.magnesium: 5.5,
      Nutrient.iron: 6.5,
      Nutrient.vitaminA: 7.5,
      Nutrient.vitaminC: 8.5,
      Nutrient.vitaminD: 9.5,
      Nutrient.vitaminE: 10.5,
      Nutrient.vitaminK: 11.5,
      Nutrient.vitaminB6: 12.5,
      Nutrient.vitaminB12: 13.5,
      Nutrient.folate: 14.5,
    };
    Map<String, Object?> columns(SupplementIntake row) => {
      for (final name in expected.keys) name: row.toJson()[name],
    };

    final saved = await repository.save(
      enteredTime: eight,
      name: 'Test supplement',
      amount: 2,
      amountUnit: 'tablet',
      nutrients: all,
    );

    expect(Nutrient.micronutrients, hasLength(14));
    expect(columns(saved), expected);
    final reread = (await repository.getById(saved.id))!;
    expect(columns(reread), expected);
    expect(PieceNutrients.ofIntake(reread), all);
    // Energy and macronutrients are not part of a supplement record.
    expect(reread.toJson().keys, isNot(contains('kcal')));
    // A change that gives them again stores the same values.
    final updated = await repository.update(
      saved.id,
      enteredTime: eight,
      name: 'Test supplement',
      amount: 3,
      amountUnit: 'tablet',
      nutrients: all,
    );
    expect(columns(updated), expected);
  });

  test('AC-21.8 a record without micronutrients has none', () async {
    final saved = await save();

    expect(PieceNutrients.ofIntake(saved), isEmpty);
  });

  test('AC-21.8 the amount times the value of one piece is what a record '
      'counts', () async {
    final saved = await repository.save(
      enteredTime: eight,
      name: 'Test supplement',
      amount: 2.5,
      nutrients: perPiece,
    );

    expect(
      PieceNutrients.times(PieceNutrients.ofIntake(saved), saved.amount!),
      {
        Nutrient.magnesium: 105.0,
        Nutrient.iron: 18.125,
        Nutrient.vitaminC: 300.0,
        Nutrient.fibre: 1.25,
        Nutrient.folate: 500.0,
      },
    );
  });

  test('AC-21.8 changing or deleting the saved supplement a record was logged '
      'from leaves its micronutrients as they were', () async {
    final savedSupplements = SavedSupplementRepository(database, clock);
    final entry = await savedSupplements.save(
      name: 'Test supplement',
      amount: 1,
      unit: 'tablet',
      nutrients: perPiece,
    );
    final logged = await repository.save(
      enteredTime: eight,
      name: entry.name,
      amount: 2,
      amountUnit: entry.defaultUnit,
      nutrients: PieceNutrients.ofSaved(entry),
    );

    await savedSupplements.update(
      entry.id,
      name: 'Other supplement',
      unit: 'capsule',
      nutrients: {Nutrient.magnesium: 1},
    );
    expect(await repository.getById(logged.id), logged);

    await savedSupplements.delete(entry.id);
    expect(await repository.getById(logged.id), logged);
    expect(PieceNutrients.ofIntake(logged), perPiece);
  });

  test('AC-21.9 update replaces the micronutrients, keeps them when none are '
      'given, and removes them with an empty map', () async {
    final saved = await repository.save(
      enteredTime: eight,
      name: 'Test supplement',
      amount: 1,
      nutrients: perPiece,
    );

    final kept = await repository.update(
      saved.id,
      enteredTime: eight,
      name: 'Test supplement',
      amount: 2,
    );
    expect(PieceNutrients.ofIntake(kept), perPiece);
    expect(kept.amount, 2);

    final replaced = await repository.update(
      saved.id,
      enteredTime: eight,
      name: 'Test supplement',
      amount: 2,
      nutrients: {Nutrient.vitaminD: 140},
    );
    expect(PieceNutrients.ofIntake(replaced), {Nutrient.vitaminD: 140.0});

    final removed = await repository.update(
      saved.id,
      enteredTime: eight,
      name: 'Other supplement',
      amount: 2,
      nutrients: const {},
    );
    expect(PieceNutrients.ofIntake(removed), isEmpty);
  });

  test(
    'AC-21.8 a negative micronutrient is refused and nothing is saved',
    () async {
      await expectLater(
        repository.save(
          enteredTime: eight,
          name: 'Test supplement',
          amount: 1,
          nutrients: {Nutrient.magnesium: -1},
        ),
        throwsA(isA<SaveFailed>()),
      );
      expect(await allRows(), isEmpty);
    },
  );

  test(
    'AC-26.1 update replaces the values and keeps an unchanged time',
    () async {
      final saved = await repository.save(
        enteredTime: eight,
        name: 'Test supplement',
        amount: 1,
        amountUnit: 'capsule',
        notes: 'note',
      );
      clock
        ..zone = TestZone.london
        ..nowUtc = DateTime.utc(2026, 3, 10, 13);

      final updated = await repository.update(
        saved.id,
        enteredTime: eight,
        name: 'Other supplement',
      );

      expect(updated.name, 'Other supplement');
      expect(updated.amount, isNull);
      expect(updated.amountUnit, isNull);
      expect(updated.notes, isNull);
      expect(updated.occurredAtUtc, saved.occurredAtUtc);
      expect(updated.utcOffsetMin, 60);
      expect(updated.timeZone, 'Europe/Bratislava');
      expect(updated.createdAtUtc, saved.createdAtUtc);
      expect(updated.updatedAtUtc, utc(13));
      expect(await allRows(), [updated]);
    },
  );

  test(
    'AC-26.1 update with a new time recalculates the time columns',
    () async {
      final saved = await save();

      final updated = await repository.update(
        saved.id,
        enteredTime: DateTime.utc(2026, 3, 9, 21, 30),
        name: 'Test supplement',
      );

      expect(
        updated.occurredAtUtc,
        DateTime.utc(2026, 3, 9, 20, 30).millisecondsSinceEpoch,
      );
      expect(updated.localDate, '2026-03-09');
    },
  );

  test('delete removes only that record, and may be repeated', () async {
    final gone = await save(name: 'Gone');
    final kept = await save(name: 'Kept');

    await repository.delete(gone.id);
    await repository.delete(gone.id);

    expect(await repository.getById(gone.id), isNull);
    expect(await allRows(), [kept]);
  });

  test('watchByDate shows one day in time order and follows changes', () async {
    await repository.save(
      enteredTime: DateTime.utc(2026, 3, 9, 8),
      name: 'Other day',
    );
    final expectation = expectLater(
      repository
          .watchByDate('2026-03-10')
          .map((rows) => [for (final row in rows) row.name]),
      emitsInOrder([
        isEmpty,
        ['Later'],
        ['Earlier', 'Later'],
      ]),
    );
    await pumpEventQueue();

    await repository.save(
      enteredTime: DateTime.utc(2026, 3, 10, 11),
      name: 'Later',
    );
    await pumpEventQueue();
    await save(name: 'Earlier');

    await expectation;
  });

  test('watchById follows one record until it is gone', () async {
    final saved = await save(name: 'First');
    final expectation = expectLater(
      repository.watchById(saved.id).map((row) => row?.name),
      emitsInOrder(['First', 'Second', null]),
    );
    await pumpEventQueue();

    await repository.update(saved.id, enteredTime: eight, name: 'Second');
    await pumpEventQueue();
    await repository.delete(saved.id);

    await expectation;
  });

  group('a failed write throws SaveFailed and changes nothing', () {
    final saveFailed = throwsA(isA<SaveFailed>());

    test('save outside the limits', () async {
      for (final write in [
        () => repository.save(enteredTime: eight, name: 'n' * 101),
        () => repository.save(enteredTime: eight, name: 'n', amount: -1),
        () => repository.save(
          enteredTime: eight,
          name: 'n',
          amountUnit: 'u' * 21,
        ),
        () => repository.save(enteredTime: eight, name: 'n', notes: 'n' * 501),
      ]) {
        await expectLater(write(), saveFailed);
      }

      expect(await allRows(), isEmpty);
    });

    test('update', () async {
      final saved = await save();

      await expectLater(
        repository.update(saved.id, enteredTime: eight, name: 'n' * 101),
        saveFailed,
      );
      await expectLater(
        repository.update('no-such-id', enteredTime: eight, name: 'n'),
        saveFailed,
      );

      expect(await allRows(), [saved]);
    });

    test('a database that cannot write', () async {
      await database.customStatement('PRAGMA query_only = ON');

      await expectLater(save(), saveFailed);
      await expectLater(repository.delete('any'), saveFailed);
    });
  });
}
