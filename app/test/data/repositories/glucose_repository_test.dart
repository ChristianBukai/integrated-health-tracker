import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/glucose_repository.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/platform/healthkit_adapter.dart';

import '../../test_support/fixed_clock.dart';
import '../../test_support/test_database.dart';

void main() {
  // Invented readings (synthetic data only). The clock stands at 10 March
  // 2026, 17:00 UTC, which is 18:00 in Bratislava.
  GlucoseSample sample(String uuid, DateTime time, {double mgPerDl = 100}) =>
      GlucoseSample(
        uuid: uuid,
        mgPerDl: mgPerDl,
        time: time,
        sourceName: 'Dexcom G6',
      );

  late AppDatabase database;
  late FixedClock clock;
  late GlucoseRepository repository;

  setUp(() {
    database = inMemoryDatabase();
    clock = FixedClock();
    repository = GlucoseRepository(database, clock);
  });

  Future<List<GlucoseReading>> stored() =>
      repository.watchInRange('2000-01-01', '2100-01-01').first;

  test('AC-06.2 a reading keeps its value, time, source name and Apple Health '
      'identifier unchanged', () async {
    final time = DateTime.utc(2026, 3, 10, 7, 4, 37, 250);

    await repository.importReadings([sample('hk-1', time, mgPerDl: 123.456)]);

    final reading = (await stored()).single;
    expect(reading.healthkitUuid, 'hk-1');
    expect(reading.valueMgDl, 123.456);
    expect(reading.occurredAtUtc, time.millisecondsSinceEpoch);
    expect(reading.sourceName, 'Dexcom G6');
    expect(reading.source, 'apple_health');
    expect(reading.importedAtUtc, clock.now().millisecondsSinceEpoch);
    expect(reading.id, isNot('hk-1'));
  });

  test('takes the offset, zone and day from the phone at the time of the '
      'reading', () async {
    await repository.importReadings([
      // 00:30 on 10 March in Bratislava, still 9 March in UTC.
      sample('winter', DateTime.utc(2026, 3, 9, 23, 30)),
      sample('summer', DateTime.utc(2026, 7, 9, 22, 30)),
      // Both show 02:30 on the night the clocks go back.
      sample('first 02:30', DateTime.utc(2026, 10, 25, 0, 30)),
      sample('second 02:30', DateTime.utc(2026, 10, 25, 1, 30)),
    ]);

    expect(
      [
        for (final reading in await stored())
          (reading.healthkitUuid, reading.localDate, reading.utcOffsetMin),
      ],
      [
        ('winter', '2026-03-10', 60),
        ('summer', '2026-07-10', 120),
        ('first 02:30', '2026-10-25', 120),
        ('second 02:30', '2026-10-25', 60),
      ],
    );
    expect((await stored()).map((reading) => reading.timeZone).toSet(), {
      'Europe/Bratislava',
    });
  });

  test('AC-06.3 readings imported again are not stored twice, and the stored '
      'ones stay as they are', () async {
    final eight = DateTime.utc(2026, 3, 10, 7);
    final first = [
      sample('a', eight),
      sample('b', eight.add(const Duration(minutes: 5))),
    ];
    expect(await repository.importReadings(first), 2);
    final before = await stored();
    clock.nowUtc = clock.nowUtc.add(const Duration(hours: 1));
    clock.zone = TestZone.london;

    expect(await repository.importReadings(first), 0);
    // One already stored, one new, and the new one twice in the same list.
    final added = sample('c', eight.add(const Duration(minutes: 10)));
    expect(await repository.importReadings([first.last, added, added]), 1);

    final after = await stored();
    expect(after, hasLength(3));
    expect(after.take(2), before);
  });

  test('AC-06.3 the database itself refuses a second reading with the same '
      'identifier', () async {
    await repository.importReadings([sample('a', clock.now())]);
    final reading = (await stored()).single;

    await expectLater(
      database
          .into(database.glucoseReadings)
          .insert(reading.copyWith(id: 'another')),
      throwsA(anything),
    );
  });

  test('watches the days asked for, oldest first', () async {
    await repository.importReadings([
      sample('12th', DateTime.utc(2026, 3, 12, 7)),
      sample('10th late', DateTime.utc(2026, 3, 10, 9)),
      sample('9th', DateTime.utc(2026, 3, 9, 7)),
      sample('10th early', DateTime.utc(2026, 3, 10, 8)),
      sample('11th', DateTime.utc(2026, 3, 11, 7)),
    ]);

    final days = await repository
        .watchInRange('2026-03-10', '2026-03-11')
        .first;

    expect(days.map((reading) => reading.healthkitUuid), [
      '10th early',
      '10th late',
      '11th',
    ]);
  });

  test('knows when the newest stored reading was taken', () async {
    expect(await repository.newestReadingAtUtc(), isNull);
    expect((await repository.getStatus()).newestReadingAtUtc, isNull);

    final newest = DateTime.utc(2026, 3, 10, 9);
    await repository.importReadings([
      sample('new', newest),
      sample('old', DateTime.utc(2026, 3, 1, 9)),
    ]);

    expect(
      await repository.newestReadingAtUtc(),
      newest.millisecondsSinceEpoch,
    );
    expect(
      (await repository.getStatus()).newestReadingAtUtc,
      newest.millisecondsSinceEpoch,
    );
  });

  test('keeps the last good time when a later update fails, and clears the '
      'error after a good one', () async {
    final first = clock.now().millisecondsSinceEpoch;
    await repository.recordAttempt();
    await repository.recordSuccess();

    clock.nowUtc = clock.nowUtc.add(const Duration(hours: 1));
    final second = clock.now().millisecondsSinceEpoch;
    await repository.recordAttempt();
    await repository.recordFailure('synthetic failure');

    var status = await repository.getStatus();
    expect(status.lastAttemptAtUtc, second);
    expect(status.lastSuccessAtUtc, first);
    expect(status.lastError, 'synthetic failure');

    await repository.recordSuccess();
    status = await repository.watchStatus().first;
    expect(status.lastSuccessAtUtc, second);
    expect(status.lastError, isNull);
  });

  test('a write that fails ends in SaveFailed and stores nothing', () async {
    await database.customStatement(
      'CREATE TRIGGER no_status BEFORE UPDATE ON glucose_sync_state '
      "BEGIN SELECT RAISE(ABORT, 'synthetic'); END",
    );

    await expectLater(
      repository.importReadings([sample('a', clock.now())]),
      throwsA(isA<SaveFailed>()),
    );

    // The readings and the status are written in one transaction.
    expect(await stored(), isEmpty);
  });
}
