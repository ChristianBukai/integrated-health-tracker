import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/exercise_repository.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/tables/exercise.dart';

import '../../test_support/fixed_clock.dart';
import '../../test_support/test_database.dart';

// All names and times are invented test values.
void main() {
  late AppDatabase database;
  late FixedClock clock;
  late ExerciseRepository repository;

  setUp(() {
    database = inMemoryDatabase();
    clock = FixedClock(nowUtc: DateTime.utc(2026, 3, 10, 12));
    repository = ExerciseRepository(database, clock);
  });

  final eight = DateTime.utc(2026, 3, 10, 8);
  int utc(int hour, [int minute = 0]) =>
      DateTime.utc(2026, 3, 10, hour, minute).millisecondsSinceEpoch;

  Future<List<ExerciseSession>> allRows() =>
      database.select(database.exerciseSessions).get();

  Future<ExerciseSession> save({
    DateTime? at,
    String activityType = ActivityType.cardio,
    int durationMin = 45,
  }) => repository.save(
    enteredTime: at ?? eight,
    activityType: activityType,
    durationMin: durationMin,
  );

  test('AC-15.1 a session is saved with everything entered', () async {
    final saved = await repository.save(
      enteredTime: eight,
      activityType: ActivityType.strength,
      customName: '  Test routine  ',
      durationMin: 60,
      intensity: ExerciseIntensity.moderate,
      notes: '  after work  ',
    );

    expect(saved.activityType, 'strength');
    expect(saved.customName, 'Test routine');
    expect(saved.durationMin, 60);
    expect(saved.intensity, 'moderate');
    expect(saved.notes, 'after work');
    expect(saved.occurredAtUtc, utc(7));
    expect(saved.utcOffsetMin, 60);
    expect(saved.localDate, '2026-03-10');
    expect(saved.source, 'manual');
    expect(await repository.getById(saved.id), saved);
  });

  test('AC-15.1 every activity type and intensity can be stored; name, '
      'intensity and notes are optional', () async {
    for (final activityType in ['strength', 'cardio', 'walking', 'other']) {
      final saved = await save(activityType: activityType);
      expect(saved.customName, isNull);
      expect(saved.intensity, isNull);
      expect(saved.notes, isNull);
    }
    for (final intensity in ['low', 'moderate', 'high']) {
      await repository.save(
        enteredTime: eight,
        activityType: ActivityType.walking,
        durationMin: 30,
        intensity: intensity,
      );
    }

    expect(await allRows(), hasLength(7));
  });

  test(
    'AC-26.1 update replaces the values and keeps an unchanged time',
    () async {
      final saved = await repository.save(
        enteredTime: eight,
        activityType: ActivityType.strength,
        customName: 'Test routine',
        durationMin: 60,
        intensity: ExerciseIntensity.high,
        notes: 'note',
      );
      clock
        ..zone = TestZone.london
        ..nowUtc = DateTime.utc(2026, 3, 10, 13);

      final updated = await repository.update(
        saved.id,
        enteredTime: eight,
        activityType: ActivityType.walking,
        durationMin: 20,
      );

      expect(updated.activityType, 'walking');
      expect(updated.durationMin, 20);
      expect(updated.customName, isNull);
      expect(updated.intensity, isNull);
      expect(updated.notes, isNull);
      expect(updated.occurredAtUtc, saved.occurredAtUtc);
      expect(updated.timeZone, 'Europe/Bratislava');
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
        enteredTime: DateTime.utc(2026, 3, 9, 18),
        activityType: ActivityType.cardio,
        durationMin: 45,
      );

      expect(
        updated.occurredAtUtc,
        DateTime.utc(2026, 3, 9, 17).millisecondsSinceEpoch,
      );
      expect(updated.localDate, '2026-03-09');
    },
  );

  test('delete removes only that session, and may be repeated', () async {
    final gone = await save();
    final kept = await save();

    await repository.delete(gone.id);
    await repository.delete(gone.id);

    expect(await repository.getById(gone.id), isNull);
    expect(await allRows(), [kept]);
  });

  test('watchByDate shows one day in time order and follows changes', () async {
    await save(at: DateTime.utc(2026, 3, 9, 8));
    final expectation = expectLater(
      repository
          .watchByDate('2026-03-10')
          .map((rows) => [for (final row in rows) row.durationMin]),
      emitsInOrder([
        isEmpty,
        [60],
        [30, 60],
      ]),
    );
    await pumpEventQueue();

    await save(at: DateTime.utc(2026, 3, 10, 11), durationMin: 60);
    await pumpEventQueue();
    await save(durationMin: 30);

    await expectation;
  });

  test('watchById follows one session until it is gone', () async {
    final saved = await save();
    final expectation = expectLater(
      repository.watchById(saved.id).map((row) => row?.durationMin),
      emitsInOrder([45, 50, null]),
    );
    await pumpEventQueue();

    await repository.update(
      saved.id,
      enteredTime: eight,
      activityType: ActivityType.cardio,
      durationMin: 50,
    );
    await pumpEventQueue();
    await repository.delete(saved.id);

    await expectation;
  });

  group('a failed write throws SaveFailed and changes nothing', () {
    final saveFailed = throwsA(isA<SaveFailed>());

    test('save outside the limits', () async {
      for (final durationMin in [0, -1, 601]) {
        await expectLater(save(durationMin: durationMin), saveFailed);
      }
      await expectLater(save(activityType: 'swimming'), saveFailed);
      await expectLater(
        repository.save(
          enteredTime: eight,
          activityType: ActivityType.cardio,
          durationMin: 30,
          intensity: 'extreme',
        ),
        saveFailed,
      );
      await expectLater(
        repository.save(
          enteredTime: eight,
          activityType: ActivityType.cardio,
          durationMin: 30,
          customName: 'n' * 101,
        ),
        saveFailed,
      );

      expect(await allRows(), isEmpty);
    });

    test('the limits themselves are accepted', () async {
      await save(durationMin: 1);
      await save(durationMin: 600);

      expect(await allRows(), hasLength(2));
    });

    test('update', () async {
      final saved = await save();

      await expectLater(
        repository.update(
          saved.id,
          enteredTime: eight,
          activityType: ActivityType.cardio,
          durationMin: 601,
        ),
        saveFailed,
      );
      await expectLater(
        repository.update(
          'no-such-id',
          enteredTime: eight,
          activityType: ActivityType.cardio,
          durationMin: 30,
        ),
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
