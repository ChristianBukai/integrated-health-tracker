import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/insulin_repository.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';

import '../../test_support/fixed_clock.dart';
import '../../test_support/test_database.dart';

// All amounts, names and times are invented test values.
void main() {
  late AppDatabase database;
  late FixedClock clock;
  late InsulinRepository repository;

  setUp(() {
    database = inMemoryDatabase();
    clock = FixedClock(nowUtc: DateTime.utc(2026, 3, 10, 12));
    repository = InsulinRepository(database, clock);
  });

  final eight = DateTime.utc(2026, 3, 10, 8);
  int utc(int hour, [int minute = 0]) =>
      DateTime.utc(2026, 3, 10, hour, minute).millisecondsSinceEpoch;

  Future<List<InsulinEvent>> allRows() =>
      database.select(database.insulinEvents).get();

  test(
    'AC-14.1 an event is saved with its amount, time, type and notes',
    () async {
      final saved = await repository.save(
        enteredTime: eight,
        units: 4.5,
        insulinType: '  Test type A  ',
        notes: '  with breakfast  ',
      );

      expect(saved.units, 4.5);
      expect(saved.insulinType, 'Test type A');
      expect(saved.notes, 'with breakfast');
      expect(saved.occurredAtUtc, utc(7));
      expect(saved.utcOffsetMin, 60);
      expect(saved.timeZone, 'Europe/Bratislava');
      expect(saved.localDate, '2026-03-10');
      expect(saved.createdAtUtc, utc(12));
      expect(saved.updatedAtUtc, utc(12));
      expect(saved.source, 'manual');
      expect(await repository.getById(saved.id), saved);
    },
  );

  test(
    'AC-14.1 type and notes are optional: blank text is stored as none',
    () async {
      final saved = await repository.save(
        enteredTime: eight,
        units: 100,
        insulinType: '  ',
        notes: '',
      );

      expect(saved.units, 100);
      expect(saved.insulinType, isNull);
      expect(saved.notes, isNull);
    },
  );

  test(
    'AC-26.1 update replaces the values and keeps an unchanged time',
    () async {
      final saved = await repository.save(
        enteredTime: eight,
        units: 4.5,
        insulinType: 'Test type A',
        notes: 'note',
      );
      clock
        ..zone = TestZone.london
        ..nowUtc = DateTime.utc(2026, 3, 10, 13);

      final updated = await repository.update(
        saved.id,
        enteredTime: eight,
        units: 6,
      );

      expect(updated.units, 6);
      expect(updated.insulinType, isNull);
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
      final saved = await repository.save(enteredTime: eight, units: 4.5);

      final updated = await repository.update(
        saved.id,
        enteredTime: DateTime.utc(2026, 3, 9, 21, 30),
        units: 4.5,
      );

      expect(
        updated.occurredAtUtc,
        DateTime.utc(2026, 3, 9, 20, 30).millisecondsSinceEpoch,
      );
      expect(updated.localDate, '2026-03-09');
    },
  );

  test('delete removes only that event, and may be repeated', () async {
    final gone = await repository.save(enteredTime: eight, units: 4.5);
    final kept = await repository.save(enteredTime: eight, units: 6);

    await repository.delete(gone.id);
    await repository.delete(gone.id);

    expect(await repository.getById(gone.id), isNull);
    expect(await allRows(), [kept]);
  });

  test('watchByDate shows one day in time order and follows changes', () async {
    await repository.save(enteredTime: DateTime.utc(2026, 3, 9, 8), units: 1);
    final expectation = expectLater(
      repository
          .watchByDate('2026-03-10')
          .map((rows) => [for (final row in rows) row.units]),
      emitsInOrder([
        isEmpty,
        [6.0],
        [4.0, 6.0],
      ]),
    );
    await pumpEventQueue();

    await repository.save(enteredTime: DateTime.utc(2026, 3, 10, 11), units: 6);
    await pumpEventQueue();
    await repository.save(enteredTime: eight, units: 4);

    await expectation;
  });

  test('watchById follows one event until it is gone', () async {
    final saved = await repository.save(enteredTime: eight, units: 4);
    final expectation = expectLater(
      repository.watchById(saved.id).map((row) => row?.units),
      emitsInOrder([4.0, 5.0, null]),
    );
    await pumpEventQueue();

    await repository.update(saved.id, enteredTime: eight, units: 5);
    await pumpEventQueue();
    await repository.delete(saved.id);

    await expectation;
  });

  group('a failed write throws SaveFailed and changes nothing', () {
    final saveFailed = throwsA(isA<SaveFailed>());

    test('save outside the limits', () async {
      for (final units in [0.0, -1.0, 100.01]) {
        await expectLater(
          repository.save(enteredTime: eight, units: units),
          saveFailed,
        );
      }
      await expectLater(
        repository.save(enteredTime: eight, units: 1, insulinType: 't' * 101),
        saveFailed,
      );
      await expectLater(
        repository.save(enteredTime: eight, units: 1, notes: 'n' * 501),
        saveFailed,
      );

      expect(await allRows(), isEmpty);
    });

    test('update', () async {
      final saved = await repository.save(enteredTime: eight, units: 4);

      await expectLater(
        repository.update(saved.id, enteredTime: eight, units: 0),
        saveFailed,
      );
      await expectLater(
        repository.update('no-such-id', enteredTime: eight, units: 4),
        saveFailed,
      );

      expect(await allRows(), [saved]);
    });

    test('a database that cannot write', () async {
      await database.customStatement('PRAGMA query_only = ON');

      await expectLater(
        repository.save(enteredTime: eight, units: 4),
        saveFailed,
      );
      await expectLater(repository.delete('any'), saveFailed);
    });
  });
}
