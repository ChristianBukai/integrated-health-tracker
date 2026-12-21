import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/reminder_settings_repository.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/repositories/saved_supplement_repository.dart';
import 'package:integrated_health_tracker/data/repositories/settings_repository.dart';
import 'package:integrated_health_tracker/data/repositories/supplement_repository.dart';
import 'package:integrated_health_tracker/models/daily_check.dart';
import 'package:integrated_health_tracker/services/reminder_service.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../test_support/fake_notifications_adapter.dart';
import '../test_support/fixed_clock.dart';
import '../test_support/test_database.dart';

// All times are invented test values. Times of day are minutes after midnight.
void main() {
  // A test may start again with other settings, on a second database.
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late AppDatabase database;
  late FixedClock clock;
  late FakeNotificationsAdapter adapter;
  late SettingsRepository settings;
  late ReminderSettingsRepository repository;
  late SavedSupplementRepository savedSupplements;
  late SupplementRepository supplements;
  late ReminderService service;

  void build({bool available = true, bool userAllows = true}) {
    database = inMemoryDatabase();
    clock = FixedClock();
    adapter = FakeNotificationsAdapter(
      isAvailable: available,
      userAllows: userAllows,
    );
    settings = SettingsRepository(database);
    repository = ReminderSettingsRepository(database, clock);
    savedSupplements = SavedSupplementRepository(database, clock);
    supplements = SupplementRepository(database, clock);
    service = ReminderService(
      adapter,
      repository,
      settings,
      savedSupplements,
      supplements,
      clock,
    );
  }

  setUp(build);

  const water = WaterReminder(enabled: true);
  const meal = MealReminder(enabled: true, times: [8 * 60, 13 * 60]);

  List<int> waterScheduled() => adapter.minutesIn(1000, 1099);
  List<int> mealScheduled() => adapter.minutesIn(2000, 2099);

  group('the times of day', () {
    test('AC-27.1 from 08:00 to 20:00 every 120 minutes the reminders are at '
        '08:00, 10:00 ... 20:00', () {
      expect(
        ReminderService.waterSlots(const WaterReminder()),
        [8, 10, 12, 14, 16, 18, 20].map((hour) => hour * 60),
      );
    });

    test('AC-27.1 every offered interval gives a reminder at the start, one '
        'per interval, and one at the end only if it falls exactly on it', () {
      const expected = {
        30: 25,
        60: 13,
        90: 9, // 08:00 ... 20:00 in steps of 1 h 30 min
        120: 7,
        180: 5, // 08:00, 11:00, 14:00, 17:00, 20:00
        240: 4, // 08:00, 12:00, 16:00, 20:00
      };
      for (final MapEntry(key: interval, value: count) in expected.entries) {
        final slots = ReminderService.waterSlots(
          WaterReminder(intervalMin: interval),
        );

        expect(slots, hasLength(count), reason: '$interval min');
        expect(slots.first, 8 * 60);
        expect(slots.last <= 20 * 60, isTrue);
        for (final (index, slot) in slots.indexed) {
          expect(slot, 8 * 60 + index * interval);
        }
      }
      // The end is not reached by a whole number of intervals.
      expect(
        ReminderService.waterSlots(
          const WaterReminder(intervalMin: 240, toMinute: 19 * 60),
        ),
        [8 * 60, 12 * 60, 16 * 60],
      );
    });

    test('AC-27.1 the most slots are 48, far below the 100 ids of a kind, and '
        'with the meals under the 64 iOS allows', () {
      final slots = ReminderService.waterSlots(
        const WaterReminder(intervalMin: 30, fromMinute: 0, toMinute: 1439),
      );

      expect(slots, hasLength(48));
      expect(48 + 6 < 64, isTrue);
      expect(slots.length <= ReminderService.idsPerKind, isTrue);
    });

    test('AC-27.2 a meal reminder is at each time that was set, once, earliest '
        'first', () {
      expect(
        ReminderService.mealSlots(
          const MealReminder(times: [18 * 60, 8 * 60, 18 * 60]),
        ),
        [8 * 60, 18 * 60],
      );
    });
  });

  group('saving a reminder', () {
    test('AC-27.1 an enabled water reminder is scheduled at every slot, every '
        'day', () async {
      final result = await service.saveWater(water);

      expect(result, ReminderResult.scheduled);
      expect(waterScheduled(), [8, 10, 12, 14, 16, 18, 20].map((h) => h * 60));
      expect(adapter.scheduled.keys, [
        1000,
        1001,
        1002,
        1003,
        1004,
        1005,
        1006,
      ]);
      expect(mealScheduled(), isEmpty);
      expect((await repository.get()).water, water);
    });

    test(
      'AC-27.1 a new interval or new hours replace the old reminders',
      () async {
        await service.saveWater(water);
        await service.saveWater(water.copyWith(intervalMin: 240));
        expect(waterScheduled(), [8, 12, 16, 20].map((h) => h * 60));

        await service.saveWater(
          water.copyWith(
            fromMinute: 9 * 60,
            toMinute: 11 * 60,
            intervalMin: 60,
          ),
        );
        expect(waterScheduled(), [9 * 60, 10 * 60, 11 * 60]);
        expect(adapter.scheduled.keys, [1000, 1001, 1002]);
      },
    );

    test('AC-27.2 an enabled meal reminder is scheduled at each time, every '
        'day', () async {
      final result = await service.saveMeal(
        const MealReminder(enabled: true, times: [13 * 60, 8 * 60, 19 * 60]),
      );

      expect(result, ReminderResult.scheduled);
      expect(mealScheduled(), [8 * 60, 13 * 60, 19 * 60]);
      expect(adapter.scheduled.keys, [2000, 2001, 2002]);
      expect(waterScheduled(), isEmpty);
    });

    test('AC-27.2 six times are scheduled', () async {
      await service.saveMeal(
        const MealReminder(
          enabled: true,
          times: [6 * 60, 9 * 60, 12 * 60, 15 * 60, 18 * 60, 21 * 60],
        ),
      );

      expect(mealScheduled(), hasLength(6));
    });

    test('AC-27.1 AC-27.2 a reminder that is switched off schedules nothing '
        'and removes what it had', () async {
      await service.saveWater(water);
      await service.saveMeal(meal);

      expect(
        await service.saveWater(water.copyWith(enabled: false)),
        ReminderResult.off,
      );
      expect(waterScheduled(), isEmpty);
      expect(mealScheduled(), [8 * 60, 13 * 60]);

      expect(
        await service.saveMeal(meal.copyWith(enabled: false)),
        ReminderResult.off,
      );
      expect(adapter.scheduled, isEmpty);
      // The settings are kept for the next time it is switched on.
      expect((await repository.get()).meal.times, [8 * 60, 13 * 60]);
    });

    test('AC-27.7 saving cancels every notification of that kind before it '
        'schedules them again, and leaves the other kind alone', () async {
      await service.saveMeal(meal);
      await service.saveWater(water);
      adapter.log.clear();

      await service.saveWater(water.copyWith(intervalMin: 240));

      expect(adapter.log.first, 'cancel 1000-1099');
      expect(adapter.log.skip(1), [
        'schedule 1000 at 480',
        'schedule 1001 at 720',
        'schedule 1002 at 960',
        'schedule 1003 at 1200',
      ]);
      expect(mealScheduled(), [8 * 60, 13 * 60]);

      adapter.log.clear();
      await service.saveMeal(meal.copyWith(times: [10 * 60]));

      expect(adapter.log, ['cancel 2000-2099', 'schedule 2000 at 600']);
      expect(waterScheduled(), [8, 12, 16, 20].map((h) => h * 60));
    });

    test('AC-27.7 a reminder that could not be stored changes nothing that is '
        'scheduled', () async {
      await service.saveWater(water);
      adapter.log.clear();
      await database.customStatement(
        'CREATE TRIGGER no_reminders BEFORE UPDATE ON reminder_settings '
        "BEGIN SELECT RAISE(ABORT, 'synthetic'); END",
      );

      await expectLater(
        service.saveWater(water.copyWith(intervalMin: 30)),
        throwsA(isA<SaveFailed>()),
      );

      expect(adapter.log, isEmpty);
      expect(waterScheduled(), [8, 10, 12, 14, 16, 18, 20].map((h) => h * 60));
      expect((await repository.get()).water.intervalMin, 120);
    });
  });

  group('permission', () {
    test('AC-27.3 iOS is not asked before the first reminder is switched on, '
        'whatever else is saved', () async {
      await service.saveWater(const WaterReminder(intervalMin: 60));
      await service.saveMeal(const MealReminder(times: [8 * 60]));
      await service.saveWater(const WaterReminder(fromMinute: 60));
      await service.rebuildAll();

      expect(adapter.permissionRequests, 0);
      expect((await settings.get()).notificationsRequested, isFalse);
    });

    test('AC-27.3 switching on the first reminder asks once and notes it, '
        'before the reminder is stored', () async {
      await service.saveMeal(meal);

      expect(adapter.permissionRequests, 1);
      expect((await settings.get()).notificationsRequested, isTrue);

      // Later reminders, of either kind, do not ask again.
      await service.saveWater(water);
      await service.saveMeal(meal.copyWith(enabled: false));
      await service.saveMeal(meal);
      await service.rebuildAll();

      expect(adapter.permissionRequests, 1);
    });

    test('AC-27.3 a reminder that was saved while off, then switched on, asks '
        'then', () async {
      await service.saveWater(const WaterReminder(intervalMin: 60));
      expect(adapter.permissionRequests, 0);

      await service.saveWater(
        const WaterReminder(intervalMin: 60, enabled: true),
      );

      expect(adapter.permissionRequests, 1);
    });

    test('AC-27.4 after the user declined, saving says so, and the screen can '
        'ask whether notifications are declined', () async {
      build(userAllows: false);
      expect(await service.notificationsDeclined(), isFalse);

      final result = await service.saveWater(water);

      expect(result, ReminderResult.permissionNotGranted);
      expect(await service.notificationsDeclined(), isTrue);
      // The settings are kept, so that they work once notifications are on.
      expect((await repository.get()).water.enabled, isTrue);
      expect(adapter.permissionRequests, 1);

      // Switching a reminder off and on again does not ask again.
      await service.saveWater(water.copyWith(enabled: false));
      await service.saveWater(water);
      expect(adapter.permissionRequests, 1);
    });

    test('AC-27.4 once the user allows notifications in the iPhone Settings, '
        'they are no longer declined', () async {
      build(userAllows: false);
      await service.saveWater(water);
      expect(await service.notificationsDeclined(), isTrue);

      adapter.setAllowedInSettings(true);

      expect(await service.notificationsDeclined(), isFalse);
    });

    test(
      'AC-27.3 before iOS was asked, notifications are not declined',
      () async {
        expect(await service.notificationsDeclined(), isFalse);
      },
    );

    test('AC-27.3 off the iPhone nothing is asked, scheduled or declined, and '
        'the settings are still stored', () async {
      build(available: false);

      expect(service.isAvailable, isFalse);
      await service.saveWater(water);
      await service.saveMeal(meal);
      await service.rebuildAll();

      expect(adapter.permissionRequests, 0);
      expect(adapter.scheduled, isEmpty);
      expect(await service.notificationsDeclined(), isFalse);
      expect((await settings.get()).notificationsRequested, isFalse);
      expect((await repository.get()).water.enabled, isTrue);
    });
  });

  group('rebuilding at launch', () {
    test('AC-27.7 at launch every reminder of both kinds is cancelled and '
        'scheduled again from the stored settings', () async {
      await service.saveWater(water);
      await service.saveMeal(meal);
      // Notifications that the settings no longer ask for, and a missing one.
      adapter.scheduled[1050] = (
        minuteOfDay: 1,
        title: 'old',
        body: 'old',
        date: null,
      );
      adapter.scheduled[2010] = (
        minuteOfDay: 2,
        title: 'old',
        body: 'old',
        date: null,
      );
      adapter.scheduled.remove(1003);
      adapter.log.clear();

      await service.rebuildAll();

      expect(adapter.log.where((entry) => entry.startsWith('cancel')), [
        'cancel 1000-1099',
        'cancel 2000-2099',
        'cancel 3000-3006',
      ]);
      expect(waterScheduled(), [8, 10, 12, 14, 16, 18, 20].map((h) => h * 60));
      expect(mealScheduled(), [8 * 60, 13 * 60]);
      expect(adapter.scheduled.keys.toSet(), {
        1000, 1001, 1002, 1003, 1004, 1005, 1006, 2000, 2001, //
      });
    });

    test('AC-27.7 at launch, reminders that are off stay off, and nothing is '
        'asked', () async {
      await service.rebuildAll();

      expect(adapter.scheduled, isEmpty);
      expect(adapter.permissionRequests, 0);
    });

    test('AC-27.7 launching twice gives the same schedule as once', () async {
      await service.saveWater(water);
      await service.saveMeal(meal);
      final once = Map.of(adapter.scheduled);

      await service.rebuildAll();
      await service.rebuildAll();

      expect(adapter.scheduled, once);
    });
  });

  group('what the notifications say', () {
    test('AC-27.6 the text is the generic text, with the app name as title and '
        'no health data', () async {
      await service.saveWater(water);
      await service.saveMeal(meal);

      for (final id in adapter.scheduled.keys) {
        final notification = adapter.scheduled[id]!;

        expect(notification.title, Strings.appTitle);
        expect(
          notification.body,
          id < 2000 ? 'Time to drink some water' : 'Time to log your meal',
        );
      }
      expect(adapter.scheduled, hasLength(9));
    });

    test('AC-27.8 AC-27.6 only the water and the meal reminders schedule '
        'anything, only in their own ids, and only the reminder service '
        'does it', () async {
      await service.saveWater(
        water.copyWith(intervalMin: 30, fromMinute: 0, toMinute: 1439),
      );
      await service.saveMeal(
        const MealReminder(
          enabled: true,
          times: [6 * 60, 9 * 60, 12 * 60, 15 * 60, 18 * 60, 21 * 60],
        ),
      );

      expect(adapter.scheduled, hasLength(54));
      expect(adapter.scheduled.length < 64, isTrue);
      for (final id in adapter.scheduled.keys) {
        expect(
          (id >= 1000 && id <= 1099) || (id >= 2000 && id <= 2099),
          isTrue,
        );
      }

      // A source check, standing in for the review check R-08: nothing but the
      // notifications adapter touches the plug-in, and nothing but the
      // reminder service asks it to schedule.
      final scheduling = <String>[];
      final plugin = <String>[];
      for (final file in Directory('lib').listSync(recursive: true)) {
        if (file is! File || !file.path.endsWith('.dart')) continue;
        final path = file.path.replaceAll(r'\', '/');
        final text = file.readAsStringSync();
        if (text.contains('.scheduleDaily(')) scheduling.add(path);
        if (text.contains('flutter_local_notifications.dart')) plugin.add(path);
      }
      expect(scheduling, ['lib/services/reminder_service.dart']);
      // The same for the single notifications of the daily check.
      expect(
        [
          for (final file in Directory('lib').listSync(recursive: true))
            if (file is File &&
                file.path.endsWith('.dart') &&
                file.readAsStringSync().contains('.scheduleOnce('))
              file.path.replaceAll(r'\', '/'),
        ],
        ['lib/services/reminder_service.dart'],
      );
      expect(plugin, ['lib/platform/notifications_adapter.dart']);
    });
  });

  group('the daily-check reminder', () {
    // The clock shows 18:00 on Tuesday 10 March 2026 in Bratislava. A new
    // database has the daily check on for Creatine only.
    const evening = 20 * 60;
    const morning = 8 * 60;
    const one = 'Did you take your Creatine today?';
    const many = 'Did you take your supplements today?';

    /// The notifications with the ids 3000 - 3006, by id: the day, the time of
    /// day and the text.
    Map<int, (String, int, String)> dailyCheckScheduled() => {
      for (final MapEntry(:key, :value) in adapter.scheduled.entries)
        if (key >= 3000 && key <= 3006)
          key: (
            '${value.date!.year}-'
                '${value.date!.month.toString().padLeft(2, '0')}-'
                '${value.date!.day.toString().padLeft(2, '0')}',
            value.minuteOfDay,
            value.body,
          ),
    };

    /// Today's tick: a record of the supplement with this name, today.
    Future<SupplementIntake> tick([String name = 'Creatine']) =>
        supplements.save(enteredTime: DateTime.utc(2026, 3, 10, 9), name: name);

    test('AC-27.9 the reminder is off until a time is set, and then nothing is '
        'scheduled at launch', () async {
      await service.rebuildAll();

      expect(await settings.get().then((row) => row.dailyCheckTime), null);
      expect(dailyCheckScheduled(), isEmpty);
      expect(await service.watchDailyCheckTime().first, null);
      expect(adapter.permissionRequests, 0);
    });

    test('AC-27.9 with a time that is still ahead, one reminder is scheduled '
        'for that time on today and each of the next 6 days', () async {
      final result = await service.saveDailyCheckTime(evening);

      expect(result, ReminderResult.scheduled);
      expect(dailyCheckScheduled(), {
        for (final (index, day) in [10, 11, 12, 13, 14, 15, 16].indexed)
          3000 + index: ('2026-03-$day', evening, one),
      });
      expect(await service.watchDailyCheckTime().first, evening);
      expect((await settings.get()).dailyCheckTime, '20:00');
    });

    test('AC-27.9 a time that has passed today starts tomorrow, and the days '
        'keep their ids', () async {
      await service.saveDailyCheckTime(morning);

      expect(dailyCheckScheduled().keys, [3001, 3002, 3003, 3004, 3005, 3006]);
      expect(dailyCheckScheduled()[3001], ('2026-03-11', morning, one));
      expect(dailyCheckScheduled()[3006], ('2026-03-16', morning, one));
    });

    test('AC-27.9 the time of this very minute is not ahead', () async {
      await service.saveDailyCheckTime(18 * 60);

      expect(dailyCheckScheduled().keys, isNot(contains(3000)));
      await service.saveDailyCheckTime(18 * 60 + 1);
      expect(dailyCheckScheduled().keys, contains(3000));
    });

    test('AC-27.9 a new time replaces the old one, and switching the reminder '
        'off removes all of it and leaves the other kinds alone', () async {
      await service.saveWater(water);
      await service.saveMeal(meal);
      await service.saveDailyCheckTime(evening);
      adapter.log.clear();

      await service.saveDailyCheckTime(21 * 60);
      expect(adapter.log.first, 'cancel 3000-3006');
      expect({for (final v in dailyCheckScheduled().values) v.$2}, {21 * 60});
      expect(dailyCheckScheduled(), hasLength(7));

      final result = await service.saveDailyCheckTime(null);

      expect(result, ReminderResult.off);
      expect(dailyCheckScheduled(), isEmpty);
      expect((await settings.get()).dailyCheckTime, null);
      expect(waterScheduled(), hasLength(7));
      expect(mealScheduled(), hasLength(2));
    });

    test('AC-27.9 with no daily check nothing is scheduled, although the time '
        'is kept', () async {
      await database.customStatement(
        'UPDATE saved_supplements SET daily_check = 0',
      );

      final result = await service.saveDailyCheckTime(evening);

      expect(result, ReminderResult.scheduled);
      expect(dailyCheckScheduled(), isEmpty);
      expect((await settings.get()).dailyCheckTime, '20:00');
    });

    test(
      'AC-27.3 AC-27.9 switching the daily-check reminder on is a first '
      'reminder: iOS is asked once, and not for the time being off',
      () async {
        await service.saveDailyCheckTime(null);
        expect(adapter.permissionRequests, 0);

        await service.saveDailyCheckTime(evening);
        expect(adapter.permissionRequests, 1);
        expect((await settings.get()).notificationsRequested, isTrue);

        await service.saveDailyCheckTime(null);
        await service.saveDailyCheckTime(evening);
        await service.saveWater(water);
        expect(adapter.permissionRequests, 1);
      },
    );

    test('AC-27.4 AC-27.9 after the user declined, the reminder is stored but '
        'says that notifications are not allowed', () async {
      build(userAllows: false);

      final result = await service.saveDailyCheckTime(evening);

      expect(result, ReminderResult.permissionNotGranted);
      expect(await service.notificationsDeclined(), isTrue);
      expect((await settings.get()).dailyCheckTime, '20:00');
    });

    test('AC-27.9 off the iPhone the time is stored and nothing is scheduled '
        'or asked', () async {
      build(available: false);

      await service.saveDailyCheckTime(evening);
      await service.rebuildAll();

      expect(adapter.scheduled, isEmpty);
      expect(adapter.permissionRequests, 0);
      expect((await settings.get()).dailyCheckTime, '20:00');
    });

    test('AC-27.9 a time that could not be stored changes nothing that is '
        'scheduled', () async {
      await service.saveDailyCheckTime(evening);
      adapter.log.clear();
      await database.customStatement('PRAGMA query_only = ON');

      await expectLater(
        service.saveDailyCheckTime(21 * 60),
        throwsA(isA<SaveFailed>()),
      );

      expect(adapter.log, isEmpty);
      expect(dailyCheckScheduled(), hasLength(7));
    });

    test('AC-27.9 the reminder is renewed at launch: a missing day is added, '
        'and a day later the 7 days start from the new today', () async {
      await service.saveDailyCheckTime(evening);
      adapter.scheduled.remove(3002);
      adapter.scheduled[3005] = (
        minuteOfDay: 1,
        title: 'old',
        body: 'old',
        date: DateTime.utc(2026, 1, 1),
      );

      await service.rebuildAll();
      expect(dailyCheckScheduled()[3002], ('2026-03-12', evening, one));
      expect(dailyCheckScheduled()[3005], ('2026-03-15', evening, one));

      clock.nowUtc = clock.nowUtc.add(const Duration(days: 1));
      await service.rebuildAll();

      expect(dailyCheckScheduled(), {
        for (final (index, day) in [11, 12, 13, 14, 15, 16, 17].indexed)
          3000 + index: ('2026-03-$day', evening, one),
      });
    });

    test('AC-27.10 AC-27.6 one open daily check is named as it is in the list, '
        'and several are not named; the title is the app name', () async {
      await service.saveDailyCheckTime(evening);
      expect(dailyCheckScheduled().values.map((v) => v.$3).toSet(), {one});

      final second = await savedSupplements.save(
        name: 'Test powder',
        dailyCheck: true,
      );
      await service.rebuildDailyCheck();
      expect(dailyCheckScheduled().values.map((v) => v.$3).toSet(), {many});

      // Renamed in the list: the text follows the list.
      await savedSupplements.delete(second.id);
      final creatine = (await savedSupplements.getDailyChecks()).single;
      await savedSupplements.update(creatine.id, name: 'Creatine (test)');
      await service.rebuildDailyCheck();
      expect(dailyCheckScheduled().values.map((v) => v.$3).toSet(), {
        'Did you take your Creatine (test) today?',
      });
      for (final id in dailyCheckScheduled().keys) {
        expect(adapter.scheduled[id]!.title, Strings.appTitle);
      }
    });

    test(
      'AC-27.10 AC-27.11 today names the check that is still open, the other '
      'days count every daily check as open',
      () async {
        await savedSupplements.save(name: 'Test powder', dailyCheck: true);
        await service.saveDailyCheckTime(evening);
        expect(dailyCheckScheduled()[3000]!.$3, many);

        await tick();
        await service.rebuildDailyCheck();

        expect(
          dailyCheckScheduled()[3000]!.$3,
          'Did you take your Test powder today?',
        );
        for (var id = 3001; id <= 3006; id++) {
          expect(dailyCheckScheduled()[id]!.$3, many);
        }
      },
    );

    test('AC-27.11 when the last open daily check of today is ticked before '
        'the reminder time, no reminder comes today and the other days stay; '
        'unticked, it is back', () async {
      await service.saveDailyCheckTime(evening);
      expect(dailyCheckScheduled(), hasLength(7));

      final record = await tick();
      await service.rebuildDailyCheck();

      expect(dailyCheckScheduled().keys, [3001, 3002, 3003, 3004, 3005, 3006]);

      await supplements.delete(record.id);
      await service.rebuildDailyCheck();

      expect(dailyCheckScheduled(), hasLength(7));
      expect(dailyCheckScheduled()[3000], ('2026-03-10', evening, one));
    });

    test('AC-27.11 a record of another day or another name does not tick the '
        'check, and one that differs in letter case does', () async {
      await service.saveDailyCheckTime(evening);

      await supplements.save(
        enteredTime: DateTime.utc(2026, 3, 9, 9),
        name: 'Creatine',
      );
      await supplements.save(
        enteredTime: DateTime.utc(2026, 3, 10, 9),
        name: 'Creatine 5 g',
      );
      await service.rebuildDailyCheck();
      expect(dailyCheckScheduled().keys, contains(3000));

      await tick('  creatine ');
      await service.rebuildDailyCheck();
      expect(dailyCheckScheduled().keys, isNot(contains(3000)));
    });

    test('AC-27.11 the reminder follows a change of the supplements without '
        'being asked: a tick, an untick and an edit of the list', () async {
      await service.saveDailyCheckTime(evening);
      service.keepDailyCheckCurrent();
      addTearDown(service.stopKeepingDailyCheckCurrent);
      await pumpEventQueue(times: 100);

      final record = await tick();
      await pumpEventQueue(times: 100);
      expect(dailyCheckScheduled().keys, isNot(contains(3000)));

      await supplements.delete(record.id);
      await pumpEventQueue(times: 100);
      expect(dailyCheckScheduled().keys, contains(3000));

      await savedSupplements.save(name: 'Test powder', dailyCheck: true);
      await pumpEventQueue(times: 100);
      expect({for (final v in dailyCheckScheduled().values) v.$3}, {many});

      service.stopKeepingDailyCheckCurrent();
      await savedSupplements.save(name: 'Other powder', dailyCheck: true);
      await pumpEventQueue(times: 100);
      expect({for (final v in dailyCheckScheduled().values) v.$3}, {many});
    });

    test('AC-27.9 the most notifications of all reminders together stay below '
        'the 64 iOS allows', () async {
      await service.saveWater(
        water.copyWith(intervalMin: 30, fromMinute: 0, toMinute: 1439),
      );
      await service.saveMeal(
        const MealReminder(
          enabled: true,
          times: [6 * 60, 9 * 60, 12 * 60, 15 * 60, 18 * 60, 21 * 60],
        ),
      );
      await service.saveDailyCheckTime(evening);

      expect(adapter.scheduled, hasLength(48 + 6 + 7));
      expect(adapter.scheduled.length < 64, isTrue);
      expect(
        adapter.scheduled.keys.where((id) => id >= 3000 && id <= 3099),
        hasLength(7),
      );
    });

    test('AC-27.10 AC-27.11 the slots of one day, as a pure function', () {
      final creatine = DailyCheck(
        SavedSupplement(
          id: 'a',
          name: 'Creatine',
          dailyCheck: true,
          createdAtUtc: 0,
          updatedAtUtc: 0,
        ),
        const [],
      );

      expect(
        ReminderService.dailyCheckSlots(
          minuteOfDay: evening,
          minuteNow: 18 * 60,
          checks: [creatine],
        ),
        [for (var day = 0; day < 7; day++) (dayOffset: day, body: one)],
      );
      expect(
        ReminderService.dailyCheckSlots(
          minuteOfDay: evening,
          minuteNow: 18 * 60,
          checks: const [],
        ),
        isEmpty,
      );
      expect(
        ReminderService.dailyCheckSlots(
          minuteOfDay: morning,
          minuteNow: 18 * 60,
          checks: [creatine],
        ).first.dayOffset,
        1,
      );
    });
  });
}
