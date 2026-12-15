import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/reminder_settings_repository.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';

import '../../test_support/fixed_clock.dart';
import '../../test_support/test_database.dart';

// All times are invented test values.
void main() {
  late AppDatabase database;
  late FixedClock clock;
  late ReminderSettingsRepository repository;

  setUp(() {
    database = inMemoryDatabase();
    clock = FixedClock(nowUtc: DateTime.utc(2026, 3, 10, 12));
    repository = ReminderSettingsRepository(database, clock);
  });

  test('AC-27.1 AC-27.2 before anything is saved both reminders are off, with '
      'the starting values', () async {
    final reminders = await repository.get();

    expect(reminders.water.enabled, isFalse);
    expect(reminders.water.intervalMin, 120);
    expect(reminders.water.fromMinute, 8 * 60);
    expect(reminders.water.toMinute, 20 * 60);
    expect(reminders.meal.enabled, isFalse);
    expect(reminders.meal.times, isEmpty);
    expect(await database.select(database.reminderSettings).get(), isEmpty);
  });

  test('AC-27.1 a water reminder is stored with its interval and its hours, '
      'as HH:MM', () async {
    final stored = await repository.saveWater(
      const WaterReminder(
        enabled: true,
        intervalMin: 90,
        fromMinute: 7 * 60 + 5,
        toMinute: 21 * 60 + 30,
      ),
    );

    final row = await database.select(database.reminderSettings).getSingle();

    expect(stored.enabled, isTrue);
    expect(stored.intervalMin, 90);
    expect(stored.fromMinute, 7 * 60 + 5);
    expect(stored.toMinute, 21 * 60 + 30);
    expect(
      (row.kind, row.enabled, row.intervalMin, row.activeFrom, row.activeTo),
      ('water', true, 90, '07:05', '21:30'),
    );
    expect(row.fixedTimes, isNull);
    expect(row.updatedAtUtc, clock.now().millisecondsSinceEpoch);
  });

  test('AC-27.2 the times of a meal reminder are stored in order, as a JSON '
      'list', () async {
    await repository.saveMeal(
      const MealReminder(enabled: true, times: [18 * 60 + 30, 8 * 60, 13 * 60]),
    );

    final row = await database.select(database.reminderSettings).getSingle();

    expect(row.kind, 'meal');
    expect(row.fixedTimes, '["08:00","13:00","18:30"]');
    expect((await repository.get()).meal.times, [
      8 * 60,
      13 * 60,
      18 * 60 + 30,
    ]);
    expect(row.intervalMin, isNull);
    expect(row.activeFrom, isNull);
  });

  test('AC-27.7 saving a kind again replaces its settings and leaves the other '
      'kind as it was', () async {
    await repository.saveMeal(const MealReminder(enabled: true, times: [480]));
    await repository.saveWater(const WaterReminder(enabled: true));
    clock.nowUtc = clock.nowUtc.add(const Duration(minutes: 5));
    await repository.saveWater(
      const WaterReminder(intervalMin: 30, fromMinute: 60, toMinute: 120),
    );
    await repository.saveMeal(const MealReminder(times: [600, 660]));

    final reminders = await repository.get();
    final rows = await database.select(database.reminderSettings).get();

    expect(rows, hasLength(2));
    expect(
      reminders,
      const Reminders(
        water: WaterReminder(intervalMin: 30, fromMinute: 60, toMinute: 120),
        meal: MealReminder(times: [600, 660]),
      ),
    );
    expect(
      rows.every(
        (row) => row.updatedAtUtc == clock.now().millisecondsSinceEpoch,
      ),
      isTrue,
    );
  });

  test('AC-27.1 AC-27.2 watch gives the settings now and after every '
      'change', () async {
    final seen = <Reminders>[];
    final subscription = repository.watch().listen(seen.add);
    addTearDown(subscription.cancel);
    await pumpEventQueue();

    await repository.saveWater(const WaterReminder(enabled: true));
    await pumpEventQueue();
    await repository.saveMeal(const MealReminder(enabled: true, times: [720]));
    await pumpEventQueue();

    expect(seen.first, const Reminders());
    expect(seen.last.water.enabled, isTrue);
    expect(seen.last.meal.times, [720]);
  });

  test(
    'times are read and written as HH:MM, and nothing else is read as one',
    () {
      expect(ReminderSettingsRepository.timeText(0), '00:00');
      expect(ReminderSettingsRepository.timeText(23 * 60 + 59), '23:59');
      expect(ReminderSettingsRepository.parseTime('07:05'), 7 * 60 + 5);
      for (final bad in [
        null,
        '',
        '7:05',
        '24:00',
        '07:60',
        'ab:cd',
        '07:05 ',
      ]) {
        expect(
          ReminderSettingsRepository.parseTime(bad),
          isNull,
          reason: '$bad',
        );
      }
    },
  );

  test('a stored list that cannot be read is read as no times', () async {
    await database.customStatement(
      'INSERT INTO reminder_settings (kind, enabled, fixed_times, '
      "updated_at_utc) VALUES ('meal', 1, 'not json', 0)",
    );

    expect((await repository.get()).meal.times, isEmpty);
  });

  test('a write that fails ends in SaveFailed and stores nothing', () async {
    await database.customStatement(
      'CREATE TRIGGER no_reminders BEFORE INSERT ON reminder_settings '
      "BEGIN SELECT RAISE(ABORT, 'synthetic'); END",
    );

    await expectLater(
      repository.saveWater(const WaterReminder(enabled: true)),
      throwsA(isA<SaveFailed>()),
    );
    await expectLater(
      repository.saveMeal(const MealReminder(times: [480])),
      throwsA(isA<SaveFailed>()),
    );

    expect(await database.select(database.reminderSettings).get(), isEmpty);
  });
}
