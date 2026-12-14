import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/repositories/supplement_repository.dart';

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
