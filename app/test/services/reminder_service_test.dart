import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/reminder_settings_repository.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/repositories/settings_repository.dart';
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
  late FakeNotificationsAdapter adapter;
  late SettingsRepository settings;
  late ReminderSettingsRepository repository;
  late ReminderService service;

  void build({bool available = true, bool userAllows = true}) {
    database = inMemoryDatabase();
    adapter = FakeNotificationsAdapter(
      isAvailable: available,
      userAllows: userAllows,
    );
    settings = SettingsRepository(database);
    repository = ReminderSettingsRepository(database, FixedClock());
    service = ReminderService(adapter, repository, settings);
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
      adapter.scheduled[1050] = (minuteOfDay: 1, title: 'old', body: 'old');
      adapter.scheduled[2010] = (minuteOfDay: 2, title: 'old', body: 'old');
      adapter.scheduled.remove(1003);
      adapter.log.clear();

      await service.rebuildAll();

      expect(adapter.log.where((entry) => entry.startsWith('cancel')), [
        'cancel 1000-1099',
        'cancel 2000-2099',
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
      expect(plugin, ['lib/platform/notifications_adapter.dart']);
    });
  });
}
