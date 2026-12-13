import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/repositories/water_repository.dart';

import '../../test_support/fixed_clock.dart';
import '../../test_support/test_database.dart';

void main() {
  late AppDatabase database;
  late FixedClock clock;
  late WaterRepository repository;

  setUp(() {
    database = inMemoryDatabase();
    clock = FixedClock(nowUtc: DateTime.utc(2026, 3, 10, 12));
    repository = WaterRepository(database, clock);
  });

  final eight = DateTime.utc(2026, 3, 10, 8);
  int utc(int hour, [int minute = 0]) =>
      DateTime.utc(2026, 3, 10, hour, minute).millisecondsSinceEpoch;

  Future<List<WaterIntake>> allRows() =>
      database.select(database.waterIntakes).get();

  test('save fills in every column and returns the stored entry', () async {
    final saved = await repository.save(
      enteredTime: eight,
      amountMl: 250,
      notes: '  after a walk  ',
    );

    expect(
      saved.id,
      matches(
        RegExp(
          r'^[0-9a-f]{8}-[0-9a-f]{4}-4[0-9a-f]{3}-[89ab][0-9a-f]{3}-'
          r'[0-9a-f]{12}$',
        ),
      ),
    );
    expect(saved.occurredAtUtc, utc(7));
    expect(saved.utcOffsetMin, 60);
    expect(saved.timeZone, 'Europe/Bratislava');
    expect(saved.localDate, '2026-03-10');
    expect(saved.createdAtUtc, utc(12));
    expect(saved.updatedAtUtc, utc(12));
    expect(saved.source, 'manual');
    expect(saved.notes, 'after a walk');
    expect(saved.amountMl, 250);
    expect(await repository.getById(saved.id), saved);
  });

  test('blank notes are stored as no notes', () async {
    final saved = await repository.save(
      enteredTime: eight,
      amountMl: 250,
      notes: '   ',
    );

    expect(saved.notes, isNull);
  });

  test('a new entry gets its own ID', () async {
    final first = await repository.save(enteredTime: eight, amountMl: 250);
    final second = await repository.save(enteredTime: eight, amountMl: 250);

    expect(first.id, isNot(second.id));
    expect(await allRows(), hasLength(2));
  });

  test(
    'AC-26.1 update with the same time keeps the time columns after travel',
    () async {
      final saved = await repository.save(
        enteredTime: DateTime.utc(2026, 3, 10, 8, 0, 42),
        amountMl: 250,
        notes: 'glass',
      );
      clock
        ..zone = TestZone.london
        ..nowUtc = DateTime.utc(2026, 3, 10, 13);

      // The form shows 08:00 and only the amount is changed.
      final updated = await repository.update(
        saved.id,
        enteredTime: eight,
        amountMl: 500,
      );

      expect(updated.amountMl, 500);
      expect(updated.notes, isNull);
      expect(updated.occurredAtUtc, saved.occurredAtUtc);
      expect(updated.utcOffsetMin, 60);
      expect(updated.timeZone, 'Europe/Bratislava');
      expect(updated.localDate, '2026-03-10');
      expect(updated.createdAtUtc, saved.createdAtUtc);
      expect(updated.updatedAtUtc, utc(13));
      expect(await allRows(), [updated]);
    },
  );

  test(
    'AC-26.1 update with a new time recalculates all four time columns',
    () async {
      final saved = await repository.save(enteredTime: eight, amountMl: 250);
      clock.zone = TestZone.london;

      final updated = await repository.update(
        saved.id,
        enteredTime: DateTime.utc(2026, 3, 9, 21, 30),
        amountMl: 250,
      );

      expect(
        updated.occurredAtUtc,
        DateTime.utc(2026, 3, 9, 21, 30).millisecondsSinceEpoch,
      );
      expect(updated.utcOffsetMin, 0);
      expect(updated.timeZone, 'Europe/London');
      expect(updated.localDate, '2026-03-09');
    },
  );

  test('delete removes only that entry, and may be repeated', () async {
    final gone = await repository.save(enteredTime: eight, amountMl: 250);
    final kept = await repository.save(enteredTime: eight, amountMl: 500);

    await repository.delete(gone.id);
    await repository.delete(gone.id);

    expect(await repository.getById(gone.id), isNull);
    expect(await allRows(), [kept]);
  });

  test('watchByDate shows one day in time order and follows changes', () async {
    final amounts = repository
        .watchByDate('2026-03-10')
        .map((rows) => [for (final row in rows) row.amountMl]);
    final expectation = expectLater(
      amounts,
      emitsInOrder([
        isEmpty,
        [500],
        [250, 500],
        [330, 500],
        [330],
      ]),
    );
    await pumpEventQueue();

    final late = await repository.save(
      enteredTime: DateTime.utc(2026, 3, 10, 11),
      amountMl: 500,
    );
    await pumpEventQueue();
    final early = await repository.save(enteredTime: eight, amountMl: 250);
    await pumpEventQueue();
    await repository.update(early.id, enteredTime: eight, amountMl: 330);
    await pumpEventQueue();
    await repository.delete(late.id);

    await expectation;
  });

  test('watchById follows one entry until it is gone', () async {
    final saved = await repository.save(enteredTime: eight, amountMl: 250);
    await repository.save(enteredTime: eight, amountMl: 500);
    final expectation = expectLater(
      repository.watchById(saved.id).map((row) => row?.amountMl),
      emitsInOrder([250, 330, null]),
    );
    await pumpEventQueue();

    await repository.update(saved.id, enteredTime: eight, amountMl: 330);
    await pumpEventQueue();
    await repository.delete(saved.id);

    await expectation;
  });

  test('watchByDate leaves out other days', () async {
    await repository.save(
      enteredTime: DateTime.utc(2026, 3, 9, 23, 59),
      amountMl: 250,
    );
    await repository.save(
      enteredTime: DateTime.utc(2026, 3, 11),
      amountMl: 250,
    );

    expect(await repository.watchByDate('2026-03-10').first, isEmpty);
  });

  test('entries with the same time are listed in the order created', () async {
    for (final (index, amount) in [500, 250, 330].indexed) {
      clock.nowUtc = DateTime.utc(2026, 3, 10, 12, index);
      await repository.save(enteredTime: eight, amountMl: amount);
    }

    final rows = await repository.watchByDate('2026-03-10').first;

    expect(rows.map((row) => row.amountMl), [500, 250, 330]);
  });

  group('a failed write throws SaveFailed and changes nothing', () {
    final saveFailed = throwsA(isA<SaveFailed>());

    test('save outside the allowed amounts or note length', () async {
      for (final amount in [0, -1, 5001]) {
        await expectLater(
          repository.save(enteredTime: eight, amountMl: amount),
          saveFailed,
        );
      }
      await expectLater(
        repository.save(enteredTime: eight, amountMl: 250, notes: 'n' * 501),
        saveFailed,
      );

      expect(await allRows(), isEmpty);
    });

    test('the limits themselves are accepted', () async {
      await repository.save(enteredTime: eight, amountMl: 1);
      await repository.save(
        enteredTime: eight,
        amountMl: 5000,
        notes: 'n' * 500,
      );

      expect(await allRows(), hasLength(2));
    });

    test('update', () async {
      final saved = await repository.save(enteredTime: eight, amountMl: 250);

      await expectLater(
        repository.update(saved.id, enteredTime: eight, amountMl: 0),
        saveFailed,
      );
      await expectLater(
        repository.update('no-such-id', enteredTime: eight, amountMl: 250),
        saveFailed,
      );

      expect(await allRows(), [saved]);
    });

    test('a database that cannot write', () async {
      await database.customStatement('PRAGMA query_only = ON');

      await expectLater(
        repository.save(enteredTime: eight, amountMl: 250),
        saveFailed,
      );
      await expectLater(repository.delete('any'), saveFailed);
    });
  });
}
