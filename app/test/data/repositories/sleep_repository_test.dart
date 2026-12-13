import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/repositories/sleep_repository.dart';

import '../../test_support/fixed_clock.dart';
import '../../test_support/test_database.dart';

// All times are invented test values.
void main() {
  late AppDatabase database;
  late FixedClock clock;
  late SleepRepository repository;

  setUp(() {
    database = inMemoryDatabase();
    clock = FixedClock(nowUtc: DateTime.utc(2026, 3, 10, 17));
    repository = SleepRepository(database, clock);
  });

  DateTime wall(int day, int hour, [int minute = 0]) =>
      DateTime.utc(2026, 3, day, hour, minute);

  /// The moment of a wall time in Bratislava's winter (UTC+1).
  int utc(int day, int hour, [int minute = 0]) =>
      DateTime.utc(2026, 3, day, hour - 1, minute).millisecondsSinceEpoch;

  Future<List<SleepRecord>> allRows() =>
      database.select(database.sleepRecords).get();

  Future<SleepRecord> save(DateTime start, DateTime end) =>
      repository.save(enteredStart: start, enteredEnd: end);

  test('AC-17.1 a record from 23:00 on 3 March to 07:00 on 4 March is saved, '
      'eight hours long, on the wake-up day', () async {
    final saved = await save(wall(3, 23), wall(4, 7));

    expect(saved.occurredAtUtc, utc(3, 23));
    expect(saved.utcOffsetMin, 60);
    expect(saved.endUtc, utc(4, 7));
    expect(saved.endUtcOffsetMin, 60);
    expect(saved.endUtc - saved.occurredAtUtc, 8 * 60 * 60 * 1000);
    expect(saved.timeZone, 'Europe/Bratislava');
    expect(saved.localDate, '2026-03-04');
    expect(saved.source, 'manual');
    expect(saved.notes, isNull);
    expect(await repository.getById(saved.id), saved);
  });

  test('AC-17.1 the start and the end keep their own offsets across the clock '
      'change', () async {
    // The clocks jump from 02:00 to 03:00 on 29 March 2026.
    final saved = await save(wall(28, 23), wall(29, 7));

    expect(saved.utcOffsetMin, 60);
    expect(saved.endUtcOffsetMin, 120);
    expect(saved.endUtc - saved.occurredAtUtc, 7 * 60 * 60 * 1000);
    expect(saved.localDate, '2026-03-29');
  });

  test('AC-17.5 notes are trimmed and saved with the record', () async {
    final notes = 'n' * 500;
    final saved = await repository.save(
      enteredStart: wall(3, 23),
      enteredEnd: wall(4, 7),
      notes: '  $notes  ',
    );

    expect(saved.notes, notes);
    expect((await allRows()).single.notes, notes);
  });

  group('AC-17.4 the overlap query', () {
    late SleepRecord night;

    setUp(() async {
      // 23:00 to 07:00.
      night = await save(wall(3, 23), wall(4, 7));
    });

    Future<List<SleepRecord>> over(int start, int end, {String? exceptId}) =>
        repository.overlapping(start, end, exceptId: exceptId);

    test('AC-17.4 finds a record that shares some time', () async {
      for (final (start, end) in [
        (utc(3, 22), utc(3, 23, 1)), // over the start
        (utc(4, 6, 59), utc(4, 8)), // over the end
        (utc(4, 1), utc(4, 2)), // inside
        (utc(3, 22), utc(4, 8)), // around
        (utc(3, 23), utc(4, 7)), // the same
      ]) {
        expect(await over(start, end), [night], reason: '$start $end');
      }
    });

    test('AC-17.4 one may end as the next one starts', () async {
      expect(await over(utc(3, 22), utc(3, 23)), isEmpty);
      expect(await over(utc(4, 7), utc(4, 8)), isEmpty);
      expect(await over(utc(5, 1), utc(5, 2)), isEmpty);
    });

    test('AC-17.4 leaves out the record being changed', () async {
      expect(await over(utc(3, 23), utc(4, 6), exceptId: night.id), isEmpty);
      expect(await over(utc(3, 23), utc(4, 6), exceptId: 'other'), [night]);
    });
  });

  test('AC-26.1 update replaces the notes and keeps unchanged times', () async {
    final saved = await repository.save(
      enteredStart: wall(3, 23),
      enteredEnd: wall(4, 7),
      notes: 'note',
    );
    clock
      ..zone = TestZone.london
      ..nowUtc = DateTime.utc(2026, 3, 10, 18);

    final updated = await repository.update(
      saved.id,
      enteredStart: wall(3, 23),
      enteredEnd: wall(4, 7),
    );

    expect(updated.notes, isNull);
    expect(updated.occurredAtUtc, saved.occurredAtUtc);
    expect(updated.endUtc, saved.endUtc);
    expect(updated.utcOffsetMin, 60);
    expect(updated.endUtcOffsetMin, 60);
    expect(updated.timeZone, 'Europe/Bratislava');
    expect(updated.localDate, '2026-03-04');
    expect(
      updated.updatedAtUtc,
      DateTime.utc(2026, 3, 10, 18).millisecondsSinceEpoch,
    );
    expect(await allRows(), [updated]);
  });

  test('AC-26.1 a changed start leaves the end and the day alone', () async {
    final saved = await save(wall(3, 23), wall(4, 7));

    final updated = await repository.update(
      saved.id,
      enteredStart: wall(3, 22, 30),
      enteredEnd: wall(4, 7),
    );

    expect(updated.occurredAtUtc, utc(3, 22, 30));
    expect(updated.endUtc, saved.endUtc);
    expect(updated.localDate, '2026-03-04');
  });

  test('AC-26.1 a changed end date moves the record to that day', () async {
    final saved = await save(wall(3, 23), wall(4, 7));

    final updated = await repository.update(
      saved.id,
      enteredStart: wall(3, 13),
      enteredEnd: wall(3, 14),
    );

    expect(updated.occurredAtUtc, utc(3, 13));
    expect(updated.endUtc, utc(3, 14));
    expect(updated.localDate, '2026-03-03');
  });

  test('delete removes only that record, and may be repeated', () async {
    final gone = await save(wall(3, 23), wall(4, 7));
    final kept = await save(wall(4, 23), wall(5, 7));

    await repository.delete(gone.id);
    await repository.delete(gone.id);

    expect(await repository.getById(gone.id), isNull);
    expect(await allRows(), [kept]);
  });

  test('watchByDate shows the records that ended that day, earliest end '
      'first', () async {
    await save(wall(8, 23), wall(9, 7));
    final expectation = expectLater(
      repository
          .watchByDate('2026-03-10')
          .map((rows) => [for (final row in rows) row.endUtc]),
      emitsInOrder([
        isEmpty,
        [utc(10, 15)],
        [utc(10, 7), utc(10, 15)],
      ]),
    );
    await pumpEventQueue();

    await save(wall(10, 14), wall(10, 15));
    await pumpEventQueue();
    await save(wall(9, 23), wall(10, 7));

    await expectation;
  });

  test('watchById follows one record until it is gone', () async {
    final saved = await save(wall(3, 23), wall(4, 7));
    final expectation = expectLater(
      repository.watchById(saved.id).map((row) => row?.endUtc),
      emitsInOrder([utc(4, 7), utc(4, 8), null]),
    );
    await pumpEventQueue();

    await repository.update(
      saved.id,
      enteredStart: wall(3, 23),
      enteredEnd: wall(4, 8),
    );
    await pumpEventQueue();
    await repository.delete(saved.id);

    await expectation;
  });

  group('a failed write throws SaveFailed and changes nothing', () {
    final saveFailed = throwsA(isA<SaveFailed>());

    test('a span the database refuses', () async {
      await expectLater(save(wall(4, 7), wall(4, 7)), saveFailed);
      await expectLater(save(wall(4, 7), wall(4, 6)), saveFailed);
      await expectLater(save(wall(3, 7), wall(4, 7, 1)), saveFailed);

      expect(await allRows(), isEmpty);
    });

    test('the limits themselves are accepted', () async {
      await save(wall(3, 7), wall(4, 7));
      await save(wall(4, 8), wall(4, 8, 1));

      expect(await allRows(), hasLength(2));
    });

    test('update', () async {
      final saved = await save(wall(3, 23), wall(4, 7));

      await expectLater(
        repository.update(
          saved.id,
          enteredStart: wall(4, 8),
          enteredEnd: wall(4, 7),
        ),
        saveFailed,
      );
      await expectLater(
        repository.update(
          'no-such-id',
          enteredStart: wall(3, 23),
          enteredEnd: wall(4, 7),
        ),
        saveFailed,
      );

      expect(await allRows(), [saved]);
    });

    test('a database that cannot write', () async {
      await database.customStatement('PRAGMA query_only = ON');

      await expectLater(save(wall(3, 23), wall(4, 7)), saveFailed);
      await expectLater(repository.delete('any'), saveFailed);
    });
  });
}
