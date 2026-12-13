import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/repositories/weight_repository.dart';

import '../../test_support/fixed_clock.dart';
import '../../test_support/test_database.dart';

// All weights and times are invented test values.
void main() {
  late AppDatabase database;
  late FixedClock clock;
  late WeightRepository repository;

  setUp(() {
    database = inMemoryDatabase();
    clock = FixedClock(nowUtc: DateTime.utc(2026, 3, 10, 17));
    repository = WeightRepository(database, clock);
  });

  final eight = DateTime.utc(2026, 3, 10, 8);

  Future<List<WeightMeasurement>> allRows() =>
      database.select(database.weightMeasurements).get();

  Future<WeightMeasurement> save({DateTime? at, double weightKg = 80}) =>
      repository.save(enteredTime: at ?? eight, weightKg: weightKg);

  test('AC-18.1 a weight is saved with its time and notes', () async {
    final saved = await repository.save(
      enteredTime: eight,
      weightKg: 80.5,
      notes: '  morning  ',
    );

    expect(saved.weightKg, 80.5);
    expect(saved.notes, 'morning');
    expect(
      saved.occurredAtUtc,
      DateTime.utc(2026, 3, 10, 7).millisecondsSinceEpoch,
    );
    expect(saved.utcOffsetMin, 60);
    expect(saved.localDate, '2026-03-10');
    expect(saved.source, 'manual');
    expect(await repository.getById(saved.id), saved);
  });

  test('AC-18.1 a weight is stored rounded to 2 decimals', () async {
    final saved = await save(weightKg: 80.01297);

    expect(saved.weightKg, 80.01);

    final updated = await repository.update(
      saved.id,
      enteredTime: eight,
      weightKg: 79.996,
    );
    expect(updated.weightKg, 80.0);
  });

  test(
    'AC-26.1 update replaces the values and keeps an unchanged time',
    () async {
      final saved = await repository.save(
        enteredTime: eight,
        weightKg: 80,
        notes: 'note',
      );
      clock
        ..zone = TestZone.london
        ..nowUtc = DateTime.utc(2026, 3, 10, 18);

      final updated = await repository.update(
        saved.id,
        enteredTime: eight,
        weightKg: 79.5,
      );

      expect(updated.weightKg, 79.5);
      expect(updated.notes, isNull);
      expect(updated.occurredAtUtc, saved.occurredAtUtc);
      expect(updated.timeZone, 'Europe/Bratislava');
      expect(await allRows(), [updated]);
    },
  );

  test(
    'AC-26.1 update with a new time recalculates the time columns',
    () async {
      final saved = await save();

      final updated = await repository.update(
        saved.id,
        enteredTime: DateTime.utc(2026, 3, 9, 7),
        weightKg: 80,
      );

      expect(
        updated.occurredAtUtc,
        DateTime.utc(2026, 3, 9, 6).millisecondsSinceEpoch,
      );
      expect(updated.localDate, '2026-03-09');
    },
  );

  test('delete removes only that weight, and may be repeated', () async {
    final gone = await save();
    final kept = await save();

    await repository.delete(gone.id);
    await repository.delete(gone.id);

    expect(await repository.getById(gone.id), isNull);
    expect(await allRows(), [kept]);
  });

  test('watchByDate shows one day in time order', () async {
    await save(at: DateTime.utc(2026, 3, 9, 7), weightKg: 81);
    await save(at: DateTime.utc(2026, 3, 10, 9), weightKg: 79);
    await save(weightKg: 80);

    final day = await repository.watchByDate('2026-03-10').first;

    expect([for (final row in day) row.weightKg], [80, 79]);
  });

  test('AC-18.4 watchAll lists every weight, newest first, and follows '
      'changes', () async {
    final expectation = expectLater(
      repository.watchAll().map(
        (rows) => [for (final row in rows) row.weightKg],
      ),
      emitsInOrder([
        isEmpty,
        [80.0],
        [80.0, 81.0],
        [79.0, 80.0, 81.0],
      ]),
    );
    await pumpEventQueue();

    // Saved in another order than they were measured.
    await save(weightKg: 80);
    await pumpEventQueue();
    await save(at: DateTime.utc(2026, 1, 5, 7), weightKg: 81);
    await pumpEventQueue();
    await save(at: DateTime.utc(2026, 3, 10, 12), weightKg: 79);

    await expectation;
  });

  test('watchById follows one weight until it is gone', () async {
    final saved = await save();
    final expectation = expectLater(
      repository.watchById(saved.id).map((row) => row?.weightKg),
      emitsInOrder([80.0, 79.0, null]),
    );
    await pumpEventQueue();

    await repository.update(saved.id, enteredTime: eight, weightKg: 79);
    await pumpEventQueue();
    await repository.delete(saved.id);

    await expectation;
  });

  group('a failed write throws SaveFailed and changes nothing', () {
    final saveFailed = throwsA(isA<SaveFailed>());

    test('save outside the limits', () async {
      for (final weightKg in [0.0, -80.0, 19.99, 400.01]) {
        await expectLater(save(weightKg: weightKg), saveFailed);
      }

      expect(await allRows(), isEmpty);
    });

    test('the limits themselves are accepted', () async {
      await save(weightKg: 20);
      await save(weightKg: 400);

      expect(await allRows(), hasLength(2));
    });

    test('update', () async {
      final saved = await save();

      await expectLater(
        repository.update(saved.id, enteredTime: eight, weightKg: 401),
        saveFailed,
      );
      await expectLater(
        repository.update('no-such-id', enteredTime: eight, weightKg: 80),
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
