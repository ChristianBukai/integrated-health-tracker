import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/repositories/reminder_settings_repository.dart';
import 'package:integrated_health_tracker/screens/settings/reminders_screen.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_notifications_adapter.dart';
import '../../test_support/test_app.dart';

// All times are invented test values.
void main() {
  const timesMessage = 'Add between 1 and 6 different times.';
  const hoursMessage = 'The start time must be before the end time.';

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder switchOf(String label) => find.widgetWithText(SwitchListTile, label);
  Finder choice(String name) => find.widgetWithText(ChoiceChip, name);
  Finder pickerField(String label) => find.widgetWithText(InkWell, label).first;

  bool isOn(WidgetTester tester, String label) =>
      tester.widget<SwitchListTile>(switchOf(label)).value;

  /// Opens Settings → Reminders.
  Future<void> openReminders(WidgetTester tester, AppServices services) async {
    await pumpApp(tester, services);
    await press(tester, find.text(Strings.tabSettings));
    await press(tester, find.text(Strings.remindersTitle));
  }

  /// Types a time into the time picker that is open, and confirms it.
  Future<void> typeTime(WidgetTester tester, String hour, String minute) async {
    await press(tester, find.byIcon(Icons.keyboard_outlined));
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.first, hour);
    await tester.enterText(fields.last, minute);
    await press(tester, find.text('OK'));
  }

  /// Chooses [hour]:[minute] for the start or the end of the water hours.
  Future<void> pickWaterTime(
    WidgetTester tester,
    String label,
    String hour,
    String minute,
  ) async {
    await press(tester, pickerField(label));
    await typeTime(tester, hour, minute);
  }

  Future<void> addMealTime(
    WidgetTester tester,
    String hour,
    String minute,
  ) async {
    await press(tester, find.widgetWithText(OutlinedButton, 'Add a time'));
    await typeTime(tester, hour, minute);
  }

  testWidgets('AC-27.1 the Settings tab has a Reminders entry', (tester) async {
    await pumpApp(tester, testServices());
    await press(tester, find.text(Strings.tabSettings));

    expect(find.text('Reminders'), findsOneWidget);
    await press(tester, find.text('Reminders'));

    expect(find.byType(RemindersScreen), findsOneWidget);
  });

  testWidgets('AC-27.1 AC-27.2 both reminders start off, water at every 120 '
      'minutes from 08:00 to 20:00, with the six intervals to choose', (
    tester,
  ) async {
    await openReminders(
      tester,
      testServices(notifications: FakeNotificationsAdapter()),
    );

    expect(isOn(tester, 'Water reminders'), isFalse);
    expect(isOn(tester, 'Meal reminders'), isFalse);
    expect(
      [
        for (final chip in tester.widgetList<ChoiceChip>(
          find.byType(ChoiceChip),
        ))
          (chip.label as Text).data,
      ],
      ['30 min', '60 min', '90 min', '120 min', '180 min', '240 min'],
    );
    expect(tester.widget<ChoiceChip>(choice('120 min')).selected, isTrue);
    expect(find.text('08:00'), findsOneWidget);
    expect(find.text('20:00'), findsOneWidget);
    expect(find.text('No times yet.'), findsOneWidget);
    expect(find.text(Strings.notificationsOff), findsNothing);
  });

  testWidgets('AC-27.1 switching water reminders on schedules every slot of '
      'the interval inside the hours, and an interval changes them', (
    tester,
  ) async {
    final adapter = FakeNotificationsAdapter();
    final services = testServices(notifications: adapter);
    await openReminders(tester, services);

    await press(tester, switchOf('Water reminders'));

    expect(isOn(tester, 'Water reminders'), isTrue);
    expect(adapter.minutesIn(1000, 1099), [
      for (final hour in [8, 10, 12, 14, 16, 18, 20]) hour * 60,
    ]);
    expect((await services.reminderSettings.get()).water.enabled, isTrue);

    await press(tester, choice('240 min'));

    expect(tester.widget<ChoiceChip>(choice('240 min')).selected, isTrue);
    expect(adapter.minutesIn(1000, 1099), [8 * 60, 12 * 60, 16 * 60, 20 * 60]);
    expect((await services.reminderSettings.get()).water.intervalMin, 240);

    // Tapping the interval that is chosen keeps it.
    await press(tester, choice('240 min'));
    expect(tester.widget<ChoiceChip>(choice('240 min')).selected, isTrue);
  });

  testWidgets('AC-27.1 the active hours can be changed, and the reminders '
      'follow them', (tester) async {
    final adapter = FakeNotificationsAdapter();
    final services = testServices(notifications: adapter);
    await openReminders(tester, services);
    await press(tester, switchOf('Water reminders'));

    await pickWaterTime(tester, 'End time', '12', '00');
    await pickWaterTime(tester, 'Start time', '09', '30');

    expect(find.text('09:30'), findsOneWidget);
    expect(find.text('12:00'), findsOneWidget);
    expect(adapter.minutesIn(1000, 1099), [9 * 60 + 30, 11 * 60 + 30]);
    final stored = (await services.reminderSettings.get()).water;
    expect((stored.fromMinute, stored.toMinute), (9 * 60 + 30, 12 * 60));
  });

  testWidgets('AC-27.1 hours whose start is not before the end are refused '
      'with the message, and nothing changes', (tester) async {
    final adapter = FakeNotificationsAdapter();
    final services = testServices(notifications: adapter);
    await openReminders(tester, services);
    await press(tester, switchOf('Water reminders'));
    final scheduled = Map.of(adapter.scheduled);

    await pickWaterTime(tester, 'End time', '07', '00');

    expect(find.text(hoursMessage), findsOneWidget);
    expect(find.text('20:00'), findsOneWidget);
    expect(find.text('07:00'), findsNothing);
    expect(adapter.scheduled, scheduled);
    expect((await services.reminderSettings.get()).water.toMinute, 20 * 60);

    // The same time is not before the end either.
    await pickWaterTime(tester, 'Start time', '20', '00');
    expect(find.text(hoursMessage), findsOneWidget);
    expect((await services.reminderSettings.get()).water.fromMinute, 8 * 60);

    // A change that is accepted takes the message away.
    await pickWaterTime(tester, 'Start time', '09', '00');
    expect(find.text(hoursMessage), findsNothing);
    expect(find.text('09:00'), findsOneWidget);
  });

  testWidgets('AC-27.2 meal times are added, kept in order, and scheduled '
      'each day', (tester) async {
    final adapter = FakeNotificationsAdapter();
    final services = testServices(notifications: adapter);
    await openReminders(tester, services);

    await addMealTime(tester, '19', '30');
    await addMealTime(tester, '08', '00');
    // Times alone do not schedule anything: the reminder is off.
    expect(adapter.scheduled, isEmpty);
    expect(adapter.permissionRequests, 0);

    await press(tester, switchOf('Meal reminders'));

    expect(isOn(tester, 'Meal reminders'), isTrue);
    expect(find.text('No times yet.'), findsNothing);
    final listed = [
      for (final tile in tester.widgetList<ListTile>(find.byType(ListTile)))
        if (tile.leading is Icon &&
            (tile.leading! as Icon).icon == Icons.schedule)
          (tile.title! as Text).data,
    ];
    expect(listed, ['08:00', '19:30']);
    expect(adapter.minutesIn(2000, 2099), [8 * 60, 19 * 60 + 30]);
    expect((await services.reminderSettings.get()).meal.times, [
      8 * 60,
      19 * 60 + 30,
    ]);
  });

  testWidgets('AC-27.2 a time is removed with its button, and the reminders '
      'follow', (tester) async {
    final adapter = FakeNotificationsAdapter();
    final services = testServices(notifications: adapter);
    await openReminders(tester, services);
    await addMealTime(tester, '08', '00');
    await addMealTime(tester, '13', '00');
    await press(tester, switchOf('Meal reminders'));

    await press(tester, find.byTooltip('Remove 08:00'));

    expect(find.byTooltip('Remove 08:00'), findsNothing);
    expect(find.byTooltip('Remove 13:00'), findsOneWidget);
    expect(adapter.minutesIn(2000, 2099), [13 * 60]);
  });

  testWidgets('AC-27.2 the reminder cannot be on without a time, has at most '
      '6 different times, and no time twice', (tester) async {
    final adapter = FakeNotificationsAdapter();
    final services = testServices(notifications: adapter);
    await openReminders(tester, services);

    // On, without a time.
    await press(tester, switchOf('Meal reminders'));
    expect(find.text(timesMessage), findsOneWidget);
    expect(isOn(tester, 'Meal reminders'), isFalse);
    expect(adapter.permissionRequests, 0);
    expect(await services.reminderSettings.get(), const Reminders());

    // A time takes the message away, and the reminder can be switched on.
    await addMealTime(tester, '08', '00');
    expect(find.text(timesMessage), findsNothing);
    await press(tester, switchOf('Meal reminders'));
    expect(isOn(tester, 'Meal reminders'), isTrue);

    // The same time again.
    await addMealTime(tester, '08', '00');
    expect(find.text(timesMessage), findsOneWidget);
    expect((await services.reminderSettings.get()).meal.times, [8 * 60]);

    // Up to six.
    for (final hour in ['09', '10', '11', '12', '13']) {
      await addMealTime(tester, hour, '00');
    }
    expect((await services.reminderSettings.get()).meal.times, hasLength(6));
    expect(find.text(timesMessage), findsNothing);
    await addMealTime(tester, '14', '00');
    expect(find.text(timesMessage), findsOneWidget);
    expect((await services.reminderSettings.get()).meal.times, hasLength(6));
    expect(adapter.minutesIn(2000, 2099), hasLength(6));

    // The last time cannot go while the reminder is on.
    for (final hour in ['09', '10', '11', '12', '13']) {
      await press(tester, find.byTooltip('Remove $hour:00'));
    }
    expect(find.text(timesMessage), findsNothing);
    await press(tester, find.byTooltip('Remove 08:00'));
    expect(find.text(timesMessage), findsOneWidget);
    expect((await services.reminderSettings.get()).meal.times, [8 * 60]);

    // Off, it can.
    await press(tester, switchOf('Meal reminders'));
    await press(tester, find.byTooltip('Remove 08:00'));
    expect(find.text('No times yet.'), findsOneWidget);
    expect(find.text(timesMessage), findsNothing);
  });

  testWidgets('AC-27.3 iOS is asked for permission when the first reminder is '
      'switched on, and never earlier', (tester) async {
    final adapter = FakeNotificationsAdapter();
    final services = testServices(notifications: adapter);

    await openReminders(tester, services);
    expect(adapter.permissionRequests, 0);

    // Everything but switching on leaves iOS alone.
    await press(tester, choice('60 min'));
    await pickWaterTime(tester, 'End time', '18', '00');
    await addMealTime(tester, '08', '00');
    expect(adapter.permissionRequests, 0);
    expect((await services.settings.get()).notificationsRequested, isFalse);

    await press(tester, switchOf('Water reminders'));

    expect(adapter.permissionRequests, 1);
    expect((await services.settings.get()).notificationsRequested, isTrue);

    // Another reminder, or off and on again, does not ask again.
    await press(tester, switchOf('Meal reminders'));
    await press(tester, switchOf('Water reminders'));
    await press(tester, switchOf('Water reminders'));
    expect(adapter.permissionRequests, 1);
  });

  testWidgets('AC-27.4 after the user declined, the screen says notifications '
      'are off and how to turn them on', (tester) async {
    final adapter = FakeNotificationsAdapter(userAllows: false);
    final services = testServices(notifications: adapter);
    await openReminders(tester, services);
    expect(find.text(Strings.notificationsOff), findsNothing);

    await press(tester, switchOf('Water reminders'));

    expect(find.text('Notifications are off for this app.'), findsOneWidget);
    expect(
      find.textContaining('Settings app, tap Notifications, then '),
      findsOneWidget,
    );
    // The reminder is kept, for when notifications are turned on.
    expect(isOn(tester, 'Water reminders'), isTrue);

    // Seen again when the screen is opened later.
    await press(tester, find.byType(BackButton));
    await press(tester, find.text(Strings.remindersTitle));
    expect(find.text(Strings.notificationsOff), findsOneWidget);
  });

  testWidgets('AC-27.4 the notice is not shown when notifications are allowed, '
      'and goes once they are turned on in the iPhone Settings', (
    tester,
  ) async {
    final adapter = FakeNotificationsAdapter(userAllows: false);
    final services = testServices(notifications: adapter);
    await openReminders(tester, services);
    await press(tester, switchOf('Water reminders'));
    expect(find.text(Strings.notificationsOff), findsOneWidget);

    adapter.setAllowedInSettings(true);
    await press(tester, find.byType(BackButton));
    await press(tester, find.text(Strings.remindersTitle));

    expect(find.text(Strings.notificationsOff), findsNothing);
  });

  testWidgets('AC-27.7 a reminder that is stored is scheduled again when the '
      'app is opened', (tester) async {
    final adapter = FakeNotificationsAdapter();
    final services = testServices(notifications: adapter);
    await services.reminderSettings.saveWater(
      const WaterReminder(enabled: true, intervalMin: 240),
    );
    await services.reminderSettings.saveMeal(
      const MealReminder(enabled: true, times: [12 * 60]),
    );
    expect(adapter.scheduled, isEmpty);

    await pumpApp(tester, services);

    expect(adapter.minutesIn(1000, 1099), [8 * 60, 12 * 60, 16 * 60, 20 * 60]);
    expect(adapter.minutesIn(2000, 2099), [12 * 60]);
    // Opening the app never asks for permission.
    expect(adapter.permissionRequests, 0);
  });

  testWidgets('AC-27.1 a setting that cannot be stored shows a message and '
      'leaves the screen as it was', (tester) async {
    final adapter = FakeNotificationsAdapter();
    final services = testServices(notifications: adapter);
    await openReminders(tester, services);
    await services.database.customStatement(
      'CREATE TRIGGER no_reminders BEFORE INSERT ON reminder_settings '
      "BEGIN SELECT RAISE(ABORT, 'synthetic'); END",
    );

    await press(tester, switchOf('Water reminders'));

    expect(find.text("Couldn't save. Please try again."), findsOneWidget);
    expect(isOn(tester, 'Water reminders'), isFalse);
    expect(adapter.scheduled, isEmpty);

    await services.database.customStatement('DROP TRIGGER no_reminders');
    await press(tester, switchOf('Water reminders'));

    expect(find.text("Couldn't save. Please try again."), findsNothing);
    expect(isOn(tester, 'Water reminders'), isTrue);
  });

  testWidgets('AC-27.4 off the iPhone the screen says reminders are for the '
      'iPhone only, and offers nothing to switch on', (tester) async {
    final services = testServices(
      notifications: FakeNotificationsAdapter(isAvailable: false),
    );

    await openReminders(tester, services);

    expect(find.text('Reminders are available on the iPhone only.'), findsOne);
    expect(find.byType(SwitchListTile), findsNothing);
    expect(find.text(Strings.notificationsOff), findsNothing);
  });

  testWidgets('the screen fits an iPhone 16 Pro with large text', (
    tester,
  ) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final adapter = FakeNotificationsAdapter(userAllows: false);
    final services = testServices(notifications: adapter);
    await services.reminderSettings.saveMeal(
      const MealReminder(
        enabled: true,
        times: [6 * 60, 9 * 60, 12 * 60, 15 * 60, 18 * 60, 21 * 60],
      ),
    );

    // Anything that does not fit fails the test by itself.
    await openReminders(tester, services);
    await press(tester, switchOf('Water reminders'));

    expect(find.byType(RemindersScreen), findsOneWidget);
    expect(find.text(Strings.notificationsOff), findsOneWidget);
  });

  group('the daily-check reminder', () {
    const label = 'Daily check reminder';

    /// Today's notifications of the daily check, by day, from their ids.
    Map<int, int> dailyCheckMinutes(FakeNotificationsAdapter adapter) => {
      for (final MapEntry(:key, :value) in adapter.scheduled.entries)
        if (key >= 3000 && key <= 3006) key: value.minuteOfDay,
    };

    testWidgets('AC-27.9 it is off at first, and the screen says that it is '
        'renewed whenever the app is opened', (tester) async {
      final adapter = FakeNotificationsAdapter();
      await openReminders(tester, testServices(notifications: adapter));

      expect(isOn(tester, label), isFalse);
      expect(
        find.textContaining('renewed whenever you open the app'),
        findsOne,
      );
      expect(find.textContaining('next 7 days'), findsOneWidget);
      // No time to change while it is off.
      expect(find.text('Time'), findsNothing);
      expect(dailyCheckMinutes(adapter), isEmpty);
    });

    testWidgets('AC-27.9 switching it on opens the time picker, and the time '
        'chosen is shown and scheduled for each of the next 7 days', (
      tester,
    ) async {
      final adapter = FakeNotificationsAdapter();
      final services = testServices(notifications: adapter);
      await openReminders(tester, services);

      await press(tester, switchOf(label));
      expect(find.byType(TimePickerDialog), findsOneWidget);
      await typeTime(tester, '20', '30');

      expect(isOn(tester, label), isTrue);
      expect(find.text('20:30'), findsOneWidget);
      expect(find.text('Time'), findsOneWidget);
      // 18:00 now: today and the next 6 days.
      expect(dailyCheckMinutes(adapter), {
        for (var id = 3000; id <= 3006; id++) id: 20 * 60 + 30,
      });
      expect((await services.settings.get()).dailyCheckTime, '20:30');
      expect(adapter.permissionRequests, 1);
    });

    testWidgets('AC-27.9 leaving the time picker without a time leaves the '
        'reminder off, and asks nothing', (tester) async {
      final adapter = FakeNotificationsAdapter();
      final services = testServices(notifications: adapter);
      await openReminders(tester, services);

      await press(tester, switchOf(label));
      await press(tester, find.text('Cancel'));

      expect(find.byType(TimePickerDialog), findsNothing);
      expect(isOn(tester, label), isFalse);
      expect((await services.settings.get()).dailyCheckTime, null);
      expect(adapter.permissionRequests, 0);
      expect(adapter.scheduled, isEmpty);
    });

    testWidgets('AC-27.9 the time can be changed, and switching it off removes '
        'the reminders but remembers nothing', (tester) async {
      final adapter = FakeNotificationsAdapter();
      final services = testServices(notifications: adapter);
      await openReminders(tester, services);
      await press(tester, switchOf(label));
      await typeTime(tester, '20', '30');

      await press(tester, pickerField('Time'));
      await typeTime(tester, '21', '15');

      expect(find.text('21:15'), findsOneWidget);
      expect(dailyCheckMinutes(adapter).values.toSet(), {21 * 60 + 15});
      expect(dailyCheckMinutes(adapter), hasLength(7));

      // Cancelling the picker keeps the time.
      await press(tester, pickerField('Time'));
      await press(tester, find.text('Cancel'));
      expect(find.text('21:15'), findsOneWidget);

      await press(tester, switchOf(label));

      expect(isOn(tester, label), isFalse);
      expect(find.text('Time'), findsNothing);
      expect(dailyCheckMinutes(adapter), isEmpty);
      expect((await services.settings.get()).dailyCheckTime, null);
      // Switching on again asks for a time again, and iOS is not asked again.
      await press(tester, switchOf(label));
      await typeTime(tester, '07', '45');
      expect(find.text('07:45'), findsOneWidget);
      expect(adapter.permissionRequests, 1);
    });

    testWidgets('AC-27.3 AC-27.9 the daily-check reminder counts as a first '
        'reminder, and when iOS is declined the screen says so', (
      tester,
    ) async {
      final adapter = FakeNotificationsAdapter(userAllows: false);
      final services = testServices(notifications: adapter);
      await openReminders(tester, services);
      expect(find.text(Strings.notificationsOff), findsNothing);

      await press(tester, switchOf(label));
      await typeTime(tester, '20', '00');

      expect(find.text(Strings.notificationsOff), findsOneWidget);
      expect(isOn(tester, label), isTrue);
      expect((await services.settings.get()).dailyCheckTime, '20:00');
    });

    testWidgets('AC-27.9 a time that cannot be stored shows a message and '
        'leaves the screen as it was', (tester) async {
      final adapter = FakeNotificationsAdapter();
      final services = testServices(notifications: adapter);
      await openReminders(tester, services);
      await services.database.customStatement(
        'CREATE TRIGGER no_settings BEFORE UPDATE ON app_settings '
        "BEGIN SELECT RAISE(ABORT, 'synthetic'); END",
      );

      await press(tester, switchOf(label));
      await typeTime(tester, '20', '00');

      expect(find.text("Couldn't save. Please try again."), findsOneWidget);
      expect(isOn(tester, label), isFalse);
      expect(dailyCheckMinutes(adapter), isEmpty);
    });

    testWidgets('AC-27.9 the time that is stored is shown when the screen is '
        'opened again, and the screen fits an iPhone 16 Pro with large text', (
      tester,
    ) async {
      // 393 x 852 points at 3 pixels per point, text twice the normal size.
      tester.view.physicalSize = const Size(1179, 2556);
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final services = testServices(notifications: FakeNotificationsAdapter());
      await services.settings.setDailyCheckTime(19 * 60 + 5);

      // Anything that does not fit fails the test by itself.
      await openReminders(tester, services);
      await tester.ensureVisible(switchOf(label));

      expect(isOn(tester, label), isTrue);
      expect(find.text('19:05'), findsOneWidget);
    });
  });
}
