import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/meal_repository.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_item_tile.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_list.dart';
import 'package:integrated_health_tracker/screens/entry_detail/entry_detail_screen.dart';
import 'package:integrated_health_tracker/screens/entry_forms/exercise_form.dart';
import 'package:integrated_health_tracker/screens/entry_forms/insulin_form.dart';
import 'package:integrated_health_tracker/screens/entry_forms/meal_form.dart';
import 'package:integrated_health_tracker/screens/entry_forms/sleep_form.dart';
import 'package:integrated_health_tracker/screens/entry_forms/supplement_form.dart';
import 'package:integrated_health_tracker/screens/entry_forms/water_form.dart';
import 'package:integrated_health_tracker/screens/entry_forms/weight_form.dart';
import 'package:integrated_health_tracker/screens/glucose/glucose_day_chart.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_healthkit_adapter.dart';
import '../../test_support/fake_record_repositories.dart';
import '../../test_support/fake_water_repository.dart';
import '../../test_support/fixed_clock.dart';
import '../../test_support/test_app.dart';

void main() {
  // The clock shows 18:00 on Tuesday 10 March 2026 in Bratislava.
  const today = 'Tue, 10 Mar 2026';
  const yesterday = 'Mon, 9 Mar 2026';

  Future<void> press(WidgetTester tester, Finder finder) async {
    // A field that was just typed in scrolls itself into view first.
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<WaterIntake> drink(
    AppServices services, {
    int day = 10,
    int hour = 8,
    int amountMl = 250,
    String? notes,
  }) => services.water.save(
    enteredTime: DateTime.utc(2026, 3, day, hour),
    amountMl: amountMl,
    notes: notes,
  );

  /// Opens the app and taps the only item of today.
  Future<void> openDetail(WidgetTester tester, AppServices services) async {
    await pumpApp(tester, services);
    await press(tester, find.byType(TimelineItemTile));
  }

  final editButton = find.widgetWithText(FilledButton, Strings.edit);
  final deleteButton = find.widgetWithText(OutlinedButton, Strings.delete);
  final saveButton = find.widgetWithText(FilledButton, Strings.save);
  final amountField = find.widgetWithText(TextField, Strings.amountLabel);
  final notesField = find.widgetWithText(TextField, Strings.notesLabel);

  Finder inDetail(String text) => find.descendant(
    of: find.byType(EntryDetailScreen),
    matching: find.text(text),
  );

  Finder inForm(String text) =>
      find.descendant(of: find.byType(WaterForm), matching: find.text(text));

  Future<List<WaterIntake>> stored(AppServices services) =>
      services.database.select(services.database.waterIntakes).get();

  Future<void> back(WidgetTester tester) =>
      press(tester, find.byType(BackButton));

  /// Picks a time in the time picker, by typing it.
  Future<void> pickTime(WidgetTester tester, String hour, String minute) async {
    await press(tester, find.byIcon(Icons.schedule));
    await press(tester, find.byIcon(Icons.keyboard_outlined));
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.first, hour);
    await tester.enterText(fields.last, minute);
    await press(tester, find.text('OK'));
  }

  group('what is shown', () {
    testWidgets('AC-01.7 the detail view shows the record and its notes', (
      tester,
    ) async {
      final services = testServices();
      await drink(services, amountMl: 1500, notes: 'After a walk');

      await openDetail(tester, services);

      // The title comes last: the app bar is built after the body.
      expect(textsIn<EntryDetailScreen>(tester), [
        'Date',
        today,
        'Time',
        '08:00',
        'Amount',
        '1,500 ml',
        'Notes',
        'After a walk',
        'Edit',
        'Delete',
        'Water',
      ]);
    });

    testWidgets('SPEC 9.1 a record without notes shows no notes line', (
      tester,
    ) async {
      final services = testServices();
      await drink(services);

      await openDetail(tester, services);

      expect(find.text('Amount'), findsOneWidget);
      expect(find.text('Notes'), findsNothing);
    });
  });

  group('edit', () {
    testWidgets(
      'AC-26.1 Edit opens the form filled with the record\'s values',
      (tester) async {
        final services = testServices();
        await drink(services, amountMl: 1500, notes: 'After a walk');
        await openDetail(tester, services);

        await press(tester, editButton);

        expect(inForm(today), findsOneWidget);
        expect(inForm('08:00'), findsOneWidget);
        expect(inForm('1500'), findsOneWidget);
        expect(inForm('After a walk'), findsOneWidget);
        // Quick amounts add a new entry, so they are not offered here.
        expect(find.text(Strings.waterQuickAdd), findsNothing);
        expect(find.widgetWithText(FilledButton, '250 ml'), findsNothing);
      },
    );

    testWidgets(
      'AC-26.1 a changed amount and note are shown in the detail view '
      'and on the timeline',
      (tester) async {
        final services = testServices();
        final entry = await drink(services, notes: 'Glass');
        await openDetail(tester, services);
        await press(tester, editButton);

        await tester.enterText(amountField, '330');
        await tester.enterText(notesField, 'Bottle');
        await press(tester, saveButton);

        expect(find.byType(WaterForm), findsNothing);
        expect(find.text(Strings.saved), findsOneWidget);
        expect(inDetail('330 ml'), findsOneWidget);
        expect(inDetail('Bottle'), findsOneWidget);
        expect(inDetail('250 ml'), findsNothing);

        await back(tester);
        expect(textsIn<TimelineList>(tester), ['Water', '330 ml', '08:00']);
        // Changed, not added a second time.
        expect((await stored(services)).single.id, entry.id);
      },
    );

    testWidgets('AC-26.1 a changed time moves the entry on the timeline', (
      tester,
    ) async {
      final services = testServices();
      await drink(services, hour: 8, amountMl: 250);
      await drink(services, hour: 12, amountMl: 500);
      await pumpApp(tester, services);
      await press(tester, find.text('250 ml'));
      await press(tester, editButton);

      await pickTime(tester, '13', '30');
      await press(tester, saveButton);
      expect(inDetail('13:30'), findsOneWidget);
      await back(tester);

      expect(textsIn<TimelineList>(tester), [
        'Water',
        '500 ml',
        '12:00',
        'Water',
        '250 ml',
        '13:30',
      ]);
    });

    testWidgets('AC-26.1 a changed date moves the entry to that day', (
      tester,
    ) async {
      final services = testServices();
      await drink(services);
      await openDetail(tester, services);
      await press(tester, editButton);

      await press(tester, find.byIcon(Icons.calendar_today_outlined).last);
      await press(tester, find.text('9'));
      await press(tester, find.text('OK'));
      await press(tester, saveButton);

      expect(inDetail(yesterday), findsOneWidget);
      expect((await stored(services)).single.localDate, '2026-03-09');

      await back(tester);
      expect(find.text(Strings.nothingLogged), findsOneWidget);
      await press(tester, find.byTooltip(Strings.previousDay));
      expect(textsIn<TimelineList>(tester), ['Water', '250 ml', '08:00']);
    });

    testWidgets('AC-26.1 an entry of a past day can be changed without '
        'confirming its time again', (tester) async {
      final services = testServices();
      await drink(services, day: 9);
      await pumpApp(tester, services);
      await press(tester, find.byTooltip(Strings.previousDay));
      await press(tester, find.byType(TimelineItemTile));
      await press(tester, editButton);

      await tester.enterText(amountField, '330');
      await press(tester, saveButton);

      expect(find.byType(WaterForm), findsNothing);
      expect((await stored(services)).single.amountMl, 330);
    });

    testWidgets(
      'AC-26.1 after travelling, a time left as it was is kept and is '
      'not refused as being in the future',
      (tester) async {
        final clock = FixedClock();
        final services = testServices(clock: clock);
        // 18:00, which is now, in Bratislava.
        final saved = await drink(services, hour: 18);
        await openDetail(tester, services);
        // In London it is only 17:00.
        clock.zone = TestZone.london;
        await press(tester, editButton);

        await tester.enterText(amountField, '330');
        await press(tester, saveButton);

        expect(find.byType(WaterForm), findsNothing);
        final updated = (await stored(services)).single;
        expect(updated.amountMl, 330);
        expect(updated.occurredAtUtc, saved.occurredAtUtc);
        expect(updated.utcOffsetMin, saved.utcOffsetMin);
        expect(updated.timeZone, 'Europe/Bratislava');
        expect(inDetail('18:00'), findsOneWidget);
      },
    );

    testWidgets('AC-26.1 a time changed to the future is refused', (
      tester,
    ) async {
      final services = testServices();
      final saved = await drink(services);
      await openDetail(tester, services);
      await press(tester, editButton);

      await pickTime(tester, '19', '00');
      await press(tester, saveButton);

      expect(find.text(Strings.timeInFuture), findsOneWidget);
      expect(find.byType(WaterForm), findsOneWidget);
      expect(await stored(services), [saved]);
    });

    testWidgets('AC-26.1 an amount outside the limits is refused', (
      tester,
    ) async {
      final services = testServices();
      final saved = await drink(services);
      await openDetail(tester, services);
      await press(tester, editButton);

      await tester.enterText(amountField, '5001');
      await press(tester, saveButton);

      expect(find.text(Strings.waterOutOfRange), findsOneWidget);
      expect(await stored(services), [saved]);
    });

    testWidgets('AC-26.1 saving without changes keeps the values', (
      tester,
    ) async {
      final services = testServices();
      final saved = await drink(services, amountMl: 1500, notes: 'Jug');
      await openDetail(tester, services);
      await press(tester, editButton);

      await press(tester, saveButton);

      final after = (await stored(services)).single;
      expect(after.amountMl, 1500);
      expect(after.notes, 'Jug');
      expect(after.occurredAtUtc, saved.occurredAtUtc);
    });

    testWidgets('AC-26.1 a cleared note is removed', (tester) async {
      final services = testServices();
      await drink(services, notes: 'Glass');
      await openDetail(tester, services);
      await press(tester, editButton);

      await tester.enterText(notesField, '');
      await press(tester, saveButton);

      expect((await stored(services)).single.notes, isNull);
      expect(inDetail(Strings.notesLabel), findsNothing);
    });

    testWidgets('AC-26.1 leaving the form changes nothing', (tester) async {
      final services = testServices();
      final saved = await drink(services);
      await openDetail(tester, services);
      await press(tester, editButton);

      await tester.enterText(amountField, '330');
      await back(tester);

      expect(inDetail('250 ml'), findsOneWidget);
      expect(await stored(services), [saved]);
    });

    testWidgets('AC-25.5 a failed change keeps the form open with everything '
        'typed, and can be tried again', (tester) async {
      late FakeWaterRepository water;
      final services = testServices(
        water: (database, clock) =>
            water = FakeWaterRepository(database, clock),
      );
      final saved = await drink(services);
      await openDetail(tester, services);
      await press(tester, editButton);
      water.failing = true;

      await tester.enterText(amountField, '330');
      await tester.enterText(notesField, 'Bottle');
      await press(tester, saveButton);

      expect(find.text(Strings.saveFailed), findsOneWidget);
      expect(inForm('330'), findsOneWidget);
      expect(inForm('Bottle'), findsOneWidget);
      expect(find.text(Strings.saved), findsNothing);
      expect(await stored(services), [saved]);

      water.failing = false;
      await press(tester, saveButton);

      expect(find.byType(WaterForm), findsNothing);
      expect(inDetail('330 ml'), findsOneWidget);
    });
  });

  group('delete', () {
    /// A button of the confirmation dialog.
    Finder dialogButton(String text) => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.widgetWithText(TextButton, text),
    );

    testWidgets('AC-26.2 Delete asks first, and nothing is deleted yet', (
      tester,
    ) async {
      final services = testServices();
      final saved = await drink(services);
      await openDetail(tester, services);

      await press(tester, deleteButton);

      expect(textsIn<AlertDialog>(tester), [
        'Delete this entry?',
        "This can't be undone.",
        'Cancel',
        'Delete',
      ]);
      expect(await stored(services), [saved]);
    });

    testWidgets('AC-26.2 "Delete" in the dialog removes the record and returns '
        'to the timeline', (tester) async {
      final services = testServices();
      await drink(services, hour: 8, amountMl: 250);
      final kept = await drink(services, hour: 12, amountMl: 500);
      await pumpApp(tester, services);
      await press(tester, find.text('250 ml'));
      await press(tester, deleteButton);

      await press(tester, dialogButton(Strings.delete));

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(EntryDetailScreen), findsNothing);
      expect(textsIn<TimelineList>(tester), ['Water', '500 ml', '12:00']);
      expect(await stored(services), [kept]);
    });

    testWidgets('AC-26.2 "Cancel" keeps the record unchanged', (tester) async {
      final services = testServices();
      final saved = await drink(services, notes: 'Glass');
      await openDetail(tester, services);
      await press(tester, deleteButton);

      await press(tester, dialogButton(Strings.cancel));

      expect(find.byType(AlertDialog), findsNothing);
      expect(inDetail('250 ml'), findsOneWidget);
      expect(await stored(services), [saved]);
    });

    testWidgets('AC-26.2 closing the dialog by tapping outside it keeps the '
        'record', (tester) async {
      final services = testServices();
      final saved = await drink(services);
      await openDetail(tester, services);
      await press(tester, deleteButton);

      await tester.tapAt(const Offset(10, 10));
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(EntryDetailScreen), findsOneWidget);
      expect(await stored(services), [saved]);
    });

    testWidgets('AC-26.2 the screen stays until the database has deleted the '
        'record', (tester) async {
      late FakeWaterRepository water;
      final services = testServices(
        water: (database, clock) =>
            water = FakeWaterRepository(database, clock),
      );
      await drink(services);
      await openDetail(tester, services);
      water.hold = Completer<void>();

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.delete));

      // The database has not answered yet. No button and no "back" works.
      await press(tester, deleteButton);
      await press(tester, editButton);
      await back(tester);
      expect(find.byType(AlertDialog), findsNothing);
      expect(find.byType(WaterForm), findsNothing);
      expect(find.byType(EntryDetailScreen), findsOneWidget);
      expect(water.deleteCalls, 1);

      water.hold!.complete();
      await tester.pumpAndSettle();

      expect(find.byType(EntryDetailScreen), findsNothing);
      expect(find.text(Strings.nothingLogged), findsOneWidget);
    });

    testWidgets('AC-26.2 a failed delete keeps the record, says so and can '
        'be tried again', (tester) async {
      late FakeWaterRepository water;
      final services = testServices(
        water: (database, clock) =>
            water = FakeWaterRepository(database, clock),
      );
      final saved = await drink(services);
      await openDetail(tester, services);
      water.failing = true;

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.delete));

      // Written out, so that a changed wording is noticed (SPEC §10.2).
      expect(find.text("Couldn't delete. Please try again."), findsOneWidget);
      expect(find.text(Strings.saveFailed), findsNothing);
      expect(inDetail('250 ml'), findsOneWidget);
      expect(await stored(services), [saved]);

      water.failing = false;
      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.delete));

      expect(find.byType(EntryDetailScreen), findsNothing);
      expect(await stored(services), isEmpty);
    });
  });

  group('insulin and exercise', () {
    Finder dialogButton(String text) => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.widgetWithText(TextButton, text),
    );

    Future<InsulinEvent> inject(AppServices services) => services.insulin.save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      units: 4.5,
      insulinType: 'Test type A',
      notes: 'With a meal',
    );

    Future<ExerciseSession> train(AppServices services) =>
        services.exercise.save(
          enteredTime: DateTime.utc(2026, 3, 10, 8),
          activityType: 'strength',
          customName: 'Test routine',
          durationMin: 90,
          intensity: 'low',
          notes: 'Before work',
        );

    Future<List<InsulinEvent>> insulinRows(AppServices services) =>
        services.database.select(services.database.insulinEvents).get();

    Future<List<ExerciseSession>> exerciseRows(AppServices services) =>
        services.database.select(services.database.exerciseSessions).get();

    String typedIn(WidgetTester tester, String label) => tester
        .widget<TextField>(find.widgetWithText(TextField, label))
        .controller!
        .text;

    bool isChosen(WidgetTester tester, String name) => tester
        .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, name))
        .selected;

    testWidgets('AC-01.7 the detail view of an insulin event shows everything '
        'recorded', (tester) async {
      final services = testServices();
      await inject(services);

      await openDetail(tester, services);

      expect(textsIn<EntryDetailScreen>(tester), [
        'Date',
        today,
        'Time',
        '08:00',
        'Amount',
        '4.5 units',
        'Insulin type or name',
        'Test type A',
        'Notes',
        'With a meal',
        'Edit',
        'Delete',
        'Insulin',
      ]);
    });

    testWidgets('AC-01.7 the detail view of an exercise session shows '
        'everything recorded', (tester) async {
      final services = testServices();
      await train(services);

      await openDetail(tester, services);

      expect(textsIn<EntryDetailScreen>(tester), [
        'Date',
        today,
        'Start time',
        '08:00',
        'Activity type',
        'Gym/strength',
        'Name',
        'Test routine',
        'Duration',
        '1 h 30 min',
        'Intensity',
        'Low',
        'Notes',
        'Before work',
        'Edit',
        'Delete',
        'Exercise',
      ]);
    });

    testWidgets('AC-26.1 an insulin event can be changed, and shows the new '
        'values everywhere', (tester) async {
      final services = testServices();
      final saved = await inject(services);
      await openDetail(tester, services);
      await press(tester, editButton);

      expect(typedIn(tester, Strings.amountLabel), '4.5');
      expect(typedIn(tester, Strings.insulinTypeLabel), 'Test type A');
      expect(typedIn(tester, Strings.notesLabel), 'With a meal');
      await tester.enterText(amountField, '6');
      await tester.enterText(
        find.widgetWithText(TextField, Strings.insulinTypeLabel),
        'Test type B',
      );
      await press(tester, saveButton);

      expect(find.byType(InsulinForm), findsNothing);
      expect(inDetail('6 units'), findsOneWidget);
      expect(inDetail('Test type B'), findsOneWidget);
      await back(tester);
      expect(textsIn<TimelineList>(tester), [
        'Insulin',
        '6 units · Test type B',
        '08:00',
      ]);
      final after = (await insulinRows(services)).single;
      expect(after.id, saved.id);
      expect(after.occurredAtUtc, saved.occurredAtUtc);
    });

    testWidgets('AC-26.1 an exercise session can be changed, and shows the new '
        'values everywhere', (tester) async {
      final services = testServices();
      final saved = await train(services);
      await openDetail(tester, services);
      await press(tester, editButton);

      expect(isChosen(tester, 'Gym/strength'), isTrue);
      expect(isChosen(tester, 'Low'), isTrue);
      expect(typedIn(tester, Strings.customNameLabel), 'Test routine');
      expect(typedIn(tester, Strings.durationLabel), '90');
      expect(typedIn(tester, Strings.notesLabel), 'Before work');
      await press(tester, find.widgetWithText(ChoiceChip, 'Walking'));
      await press(tester, find.widgetWithText(ChoiceChip, 'Low'));
      await tester.enterText(
        find.widgetWithText(TextField, Strings.customNameLabel),
        '',
      );
      await tester.enterText(
        find.widgetWithText(TextField, Strings.durationLabel),
        '20',
      );
      await press(tester, saveButton);

      expect(find.byType(ExerciseForm), findsNothing);
      expect(inDetail('Walking'), findsOneWidget);
      expect(inDetail('20 min'), findsOneWidget);
      expect(inDetail(Strings.customName), findsNothing);
      expect(inDetail(Strings.intensityName), findsNothing);
      await back(tester);
      expect(textsIn<TimelineList>(tester), [
        'Exercise',
        'Walking · 20 min',
        '08:00',
      ]);
      final after = (await exerciseRows(services)).single;
      expect(after.id, saved.id);
      expect(after.occurredAtUtc, saved.occurredAtUtc);
    });

    testWidgets(
      'AC-26.2 an insulin event is deleted only after "Delete" in the '
      'dialog',
      (tester) async {
        final services = testServices();
        final saved = await inject(services);
        await openDetail(tester, services);

        await press(tester, deleteButton);
        await press(tester, dialogButton(Strings.cancel));
        expect(await insulinRows(services), [saved]);

        await press(tester, deleteButton);
        await press(tester, dialogButton(Strings.delete));
        expect(find.byType(EntryDetailScreen), findsNothing);
        expect(await insulinRows(services), isEmpty);
        expect(find.text(Strings.nothingLogged), findsOneWidget);
      },
    );

    testWidgets('AC-26.2 an exercise session is deleted only after "Delete" in '
        'the dialog', (tester) async {
      final services = testServices();
      final saved = await train(services);
      await openDetail(tester, services);

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.cancel));
      expect(await exerciseRows(services), [saved]);

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.delete));
      expect(find.byType(EntryDetailScreen), findsNothing);
      expect(await exerciseRows(services), isEmpty);
      expect(find.text(Strings.nothingLogged), findsOneWidget);
    });

    testWidgets('AC-26.2 a failed delete of an insulin event keeps it', (
      tester,
    ) async {
      late FakeInsulinRepository insulin;
      final services = testServices(
        insulin: (database, clock) =>
            insulin = FakeInsulinRepository(database, clock),
      );
      final saved = await inject(services);
      await openDetail(tester, services);
      insulin.failing = true;

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.delete));

      expect(find.text(Strings.deleteFailed), findsOneWidget);
      expect(await insulinRows(services), [saved]);
    });

    testWidgets('AC-26.2 a failed delete of an exercise session keeps it', (
      tester,
    ) async {
      late FakeExerciseRepository exercise;
      final services = testServices(
        exercise: (database, clock) =>
            exercise = FakeExerciseRepository(database, clock),
      );
      final saved = await train(services);
      await openDetail(tester, services);
      exercise.failing = true;

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.delete));

      expect(find.text(Strings.deleteFailed), findsOneWidget);
      expect(await exerciseRows(services), [saved]);
    });
  });

  testWidgets('the detail view and its dialog fit an iPhone 16 Pro with large '
      'text', (tester) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = testServices();
    await turnOffDailyChecks(services);
    await drink(services, notes: 'A longer note. ' * 30);

    // Anything that does not fit fails the test by itself.
    await openDetail(tester, services);
    await press(tester, deleteButton);

    expect(find.byType(AlertDialog), findsOneWidget);
  });

  group('sleep and weight', () {
    Finder dialogButton(String text) => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.widgetWithText(TextButton, text),
    );

    Future<SleepRecord> slept(AppServices services) => services.sleep.save(
      enteredStart: DateTime.utc(2026, 3, 9, 23),
      enteredEnd: DateTime.utc(2026, 3, 10, 7),
      notes: 'Window open',
    );

    Future<WeightMeasurement> weighed(AppServices services) =>
        services.weight.save(
          enteredTime: DateTime.utc(2026, 3, 10, 7),
          weightKg: 80,
          notes: 'Before breakfast',
        );

    Future<List<SleepRecord>> sleepRows(AppServices services) =>
        services.database.select(services.database.sleepRecords).get();

    Future<List<WeightMeasurement>> weightRows(AppServices services) =>
        services.database.select(services.database.weightMeasurements).get();

    testWidgets('AC-01.7 the detail view of a sleep shows its start, end and '
        'duration', (tester) async {
      final services = testServices();
      await slept(services);

      await openDetail(tester, services);

      expect(textsIn<EntryDetailScreen>(tester), [
        'Sleep date',
        yesterday,
        'Sleep time',
        '23:00',
        'Wake date',
        today,
        'Wake time',
        '07:00',
        'Duration',
        '8 h 0 min',
        'Notes',
        'Window open',
        'Edit',
        'Delete',
        'Sleep',
      ]);
    });

    testWidgets('AC-01.7 the detail view of a weight shows everything '
        'recorded', (tester) async {
      final services = testServices();
      await weighed(services);

      await openDetail(tester, services);

      expect(textsIn<EntryDetailScreen>(tester), [
        'Date',
        today,
        'Time',
        '07:00',
        'Weight',
        '80.0 kg',
        'Notes',
        'Before breakfast',
        'Edit',
        'Delete',
        'Weight',
      ]);
    });

    testWidgets('AC-26.1 a sleep can be changed, and shows the new values '
        'everywhere', (tester) async {
      final services = testServices();
      final saved = await slept(services);
      await openDetail(tester, services);
      await press(tester, editButton);

      final form = find.byType(SleepForm);
      for (final text in [yesterday, '23:00', today, '07:00', 'Window open']) {
        expect(
          find.descendant(of: form, matching: find.text(text)),
          findsOneWidget,
          reason: text,
        );
      }
      await press(tester, find.widgetWithText(InputDecorator, 'Sleep time'));
      await press(tester, find.byIcon(Icons.keyboard_outlined));
      final fields = find.descendant(
        of: find.byType(TimePickerDialog),
        matching: find.byType(TextField),
      );
      await tester.enterText(fields.first, '22');
      await tester.enterText(fields.last, '30');
      await press(tester, find.text('OK'));
      await press(tester, saveButton);

      expect(form, findsNothing);
      expect(inDetail('22:30'), findsOneWidget);
      expect(inDetail('8 h 30 min'), findsOneWidget);
      await back(tester);
      expect(textsIn<TimelineList>(tester), [
        'Sleep',
        '22:30 – 07:00 · 8 h 30 min',
        '07:00',
      ]);
      final after = (await sleepRows(services)).single;
      expect(after.id, saved.id);
      expect(after.endUtc, saved.endUtc);
    });

    testWidgets('AC-26.1 a weight can be changed, and shows the new value '
        'everywhere', (tester) async {
      final services = testServices();
      final saved = await weighed(services);
      await openDetail(tester, services);
      await press(tester, editButton);

      final weightField = find.widgetWithText(TextField, Strings.weightLabel);
      expect(tester.widget<TextField>(weightField).controller!.text, '80');
      await tester.enterText(weightField, '79,5');
      await press(tester, saveButton);

      expect(find.byType(WeightForm), findsNothing);
      expect(inDetail('79.5 kg'), findsOneWidget);
      await back(tester);
      expect(textsIn<TimelineList>(tester), ['Weight', '79.5 kg', '07:00']);
      final after = (await weightRows(services)).single;
      expect(after.id, saved.id);
      expect(after.occurredAtUtc, saved.occurredAtUtc);
    });

    testWidgets('AC-26.2 a sleep is deleted only after "Delete" in the '
        'dialog', (tester) async {
      final services = testServices();
      final saved = await slept(services);
      await openDetail(tester, services);

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.cancel));
      expect(await sleepRows(services), [saved]);

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.delete));
      expect(find.byType(EntryDetailScreen), findsNothing);
      expect(await sleepRows(services), isEmpty);
      expect(find.text(Strings.nothingLogged), findsOneWidget);
    });

    testWidgets('AC-26.2 a weight is deleted only after "Delete" in the '
        'dialog', (tester) async {
      final services = testServices();
      final saved = await weighed(services);
      await openDetail(tester, services);

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.cancel));
      expect(await weightRows(services), [saved]);

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.delete));
      expect(find.byType(EntryDetailScreen), findsNothing);
      expect(await weightRows(services), isEmpty);
      expect(find.text(Strings.nothingLogged), findsOneWidget);
    });

    testWidgets('AC-26.2 a failed delete of a sleep keeps it', (tester) async {
      late FakeSleepRepository sleep;
      final services = testServices(
        sleep: (database, clock) =>
            sleep = FakeSleepRepository(database, clock),
      );
      final saved = await slept(services);
      await openDetail(tester, services);
      sleep.failing = true;

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.delete));

      expect(find.text(Strings.deleteFailed), findsOneWidget);
      expect(await sleepRows(services), [saved]);
    });

    testWidgets('AC-26.2 a failed delete of a weight keeps it', (tester) async {
      late FakeWeightRepository weight;
      final services = testServices(
        weight: (database, clock) =>
            weight = FakeWeightRepository(database, clock),
      );
      final saved = await weighed(services);
      await openDetail(tester, services);
      weight.failing = true;

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.delete));

      expect(find.text(Strings.deleteFailed), findsOneWidget);
      expect(await weightRows(services), [saved]);
    });
  });

  group('meals', () {
    Finder dialogButton(String text) => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.widgetWithText(TextButton, text),
    );

    Future<MealWithItems> eat(AppServices services) => services.meal.save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      mealType: 'breakfast',
      name: 'Test porridge',
      notes: 'At home',
      items: const [
        FoodItem(
          name: 'Oats',
          quantity: 60,
          quantityUnit: 'g',
          nutrients: {
            Nutrient.kcal: 228,
            Nutrient.protein: 8,
            Nutrient.fibre: 6,
          },
        ),
        FoodItem(name: 'Milk', quantity: 200, quantityUnit: 'ml'),
      ],
    );

    Future<List<Meal>> meals(AppServices services) =>
        services.database.select(services.database.meals).get();
    Future<List<MealItem>> items(AppServices services) =>
        services.database.select(services.database.mealItems).get();

    Finder field(String label) => find.widgetWithText(TextField, label);

    testWidgets('AC-01.7 the detail view of a meal shows its items, their '
        'values and the totals', (tester) async {
      final services = testServices();
      await eat(services);

      await openDetail(tester, services);

      expect(textsIn<EntryDetailScreen>(tester), [
        'Date',
        today,
        'Time',
        '08:00',
        'Meal type',
        'Breakfast',
        'Name',
        'Test porridge',
        'Food items',
        'Oats',
        '60 g\n228 kcal · Protein 8.0 g · Fibre 6.0 g',
        'Milk',
        '200 ml',
        'Total',
        'Calories',
        '228 kcal (incomplete)',
        'Protein',
        '8.0 g (incomplete)',
        'Carbohydrates',
        '— (not recorded)',
        'Fat',
        '— (not recorded)',
        'Fibre',
        '6.0 g (incomplete)',
        'Notes',
        'At home',
        'Edit',
        'Delete',
        'Meal',
      ]);
    });

    testWidgets('AC-10.1 the detail view of a simple meal shows its values, '
        'without a list of foods', (tester) async {
      final services = testServices();
      await services.meal.save(
        enteredTime: DateTime.utc(2026, 3, 10, 8),
        name: 'Test porridge',
        items: const [
          FoodItem(
            name: 'Test porridge',
            quantity: 1,
            quantityUnit: 'serving',
            nutrients: {
              Nutrient.kcal: 228,
              Nutrient.protein: 8,
              Nutrient.fibre: 6,
            },
          ),
        ],
      );

      await openDetail(tester, services);

      expect(textsIn<EntryDetailScreen>(tester), [
        'Date',
        today,
        'Time',
        '08:00',
        'Name',
        'Test porridge',
        'Total',
        'Calories',
        '228 kcal',
        'Protein',
        '8.0 g',
        'Carbohydrates',
        '— (not recorded)',
        'Fat',
        '— (not recorded)',
        'Fibre',
        '6.0 g',
        'Edit',
        'Delete',
        'Meal',
      ]);
    });

    for (final (difference, mealName, food, quantity, unit) in [
      ('another name than the meal', 'Test lunch', 'Chicken', 1.0, 'serving'),
      ('a meal without a name', null, 'Chicken', 1.0, 'serving'),
      ('another quantity than 1', 'Chicken', 'Chicken', 1.5, 'serving'),
      ('another unit than serving', 'Chicken', 'Chicken', 1.0, 'piece'),
    ]) {
      testWidgets('AC-10.12 a single food with $difference is still listed', (
        tester,
      ) async {
        final services = testServices();
        await services.meal.save(
          enteredTime: DateTime.utc(2026, 3, 10, 8),
          name: mealName,
          items: [FoodItem(name: food, quantity: quantity, quantityUnit: unit)],
        );

        await openDetail(tester, services);

        final texts = textsIn<EntryDetailScreen>(tester);
        expect(
          texts,
          containsAllInOrder([
            'Food items',
            food,
            '${Strings.plainNumber(quantity)} $unit',
            'Total',
          ]),
        );
      });
    }

    testWidgets('AC-10.1 two foods are listed even if one looks like a simple '
        'meal', (tester) async {
      final services = testServices();
      await services.meal.save(
        enteredTime: DateTime.utc(2026, 3, 10, 8),
        name: 'Test porridge',
        items: const [
          FoodItem(name: 'Test porridge', quantity: 1, quantityUnit: 'serving'),
          FoodItem(name: 'Milk', quantity: 200, quantityUnit: 'ml'),
        ],
      );

      await openDetail(tester, services);

      expect(
        textsIn<EntryDetailScreen>(tester),
        containsAllInOrder([
          'Food items',
          'Test porridge',
          '1 serving',
          'Milk',
          '200 ml',
          'Total',
        ]),
      );
    });

    testWidgets('AC-26.1 a meal can be changed, with items added, changed and '
        'removed, and shows the new values everywhere', (tester) async {
      final services = testServices();
      final saved = await eat(services);
      await openDetail(tester, services);
      await press(tester, editButton);

      final form = find.byType(MealForm);
      for (final text in [
        today,
        '08:00',
        'Test porridge',
        'At home',
        'Oats',
        'Milk',
      ]) {
        expect(
          find.descendant(of: form, matching: find.text(text)),
          findsOneWidget,
          reason: text,
        );
      }
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Breakfast'))
            .selected,
        isTrue,
      );

      await press(tester, find.widgetWithText(ChoiceChip, 'Snack'));
      await tester.enterText(field('Name (optional)'), '');
      // Change the first item, remove the second and add another.
      await press(tester, find.text('Oats'));
      await tester.enterText(field('Calories (kcal)'), '300');
      await press(tester, find.widgetWithText(FilledButton, 'Update item'));
      await press(tester, find.byTooltip('Remove food item').last);
      await press(tester, find.widgetWithText(OutlinedButton, 'Add food item'));
      await tester.enterText(field('Name'), 'Honey');
      await tester.enterText(field('Quantity'), '10');
      await tester.enterText(field('Unit'), 'g');
      await tester.enterText(field('Calories (kcal)'), '30');
      await press(tester, find.widgetWithText(FilledButton, 'Add item'));
      await press(tester, saveButton);

      expect(form, findsNothing);
      expect(inDetail('Snack'), findsOneWidget);
      expect(inDetail('Test porridge'), findsNothing);
      expect(inDetail('Milk'), findsNothing);
      expect(inDetail('Honey'), findsOneWidget);
      expect(inDetail('330 kcal'), findsOneWidget);
      await back(tester);
      expect(textsIn<TimelineList>(tester), [
        'Meal',
        'Snack · 330 kcal\n'
            'Carbs — · Protein 8.0 g (incomplete) · Fat —',
        '08:00',
      ]);
      final after = (await meals(services)).single;
      expect(after.id, saved.meal.id);
      expect(after.occurredAtUtc, saved.meal.occurredAtUtc);
      expect(
        [for (final item in await items(services)) item.name],
        ['Oats', 'Honey'],
      );
    });

    testWidgets(
      'AC-26.2 a meal is deleted, with its items, only after "Delete" '
      'in the dialog',
      (tester) async {
        final services = testServices();
        final saved = await eat(services);
        await openDetail(tester, services);

        await press(tester, deleteButton);
        await press(tester, dialogButton(Strings.cancel));
        expect(await meals(services), [saved.meal]);
        expect(await items(services), saved.items);

        await press(tester, deleteButton);
        await press(tester, dialogButton(Strings.delete));
        expect(find.byType(EntryDetailScreen), findsNothing);
        expect(await meals(services), isEmpty);
        expect(await items(services), isEmpty);
        expect(find.text(Strings.nothingLogged), findsOneWidget);
      },
    );

    testWidgets('AC-26.2 a failed delete of a meal keeps it', (tester) async {
      late FakeMealRepository meal;
      final services = testServices(
        meal: (database, clock) => meal = FakeMealRepository(database, clock),
      );
      final saved = await eat(services);
      await openDetail(tester, services);
      meal.failing = true;

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.delete));

      expect(find.text(Strings.deleteFailed), findsOneWidget);
      expect(await meals(services), [saved.meal]);
      expect(await items(services), saved.items);
    });
  });

  group('supplements', () {
    Finder dialogButton(String text) => find.descendant(
      of: find.byType(AlertDialog),
      matching: find.widgetWithText(TextButton, text),
    );

    Future<SupplementIntake> take(AppServices services) =>
        services.supplement.save(
          enteredTime: DateTime.utc(2026, 3, 10, 8),
          name: 'Test supplement',
          amount: 1.5,
          amountUnit: 'capsule',
          notes: 'With a meal',
        );

    Future<List<SupplementIntake>> rows(AppServices services) =>
        services.database.select(services.database.supplementIntakes).get();

    Finder field(String label) => find.widgetWithText(TextField, label);

    String typedIn(WidgetTester tester, String label) =>
        tester.widget<TextField>(field(label)).controller!.text;

    testWidgets('AC-01.7 the detail view of a supplement shows everything '
        'recorded', (tester) async {
      final services = testServices();
      await take(services);

      await openDetail(tester, services);

      expect(textsIn<EntryDetailScreen>(tester), [
        'Date',
        today,
        'Time',
        '08:00',
        'Name',
        'Test supplement',
        'Amount',
        '1.5 capsules',
        'Notes',
        'With a meal',
        'Edit',
        'Delete',
        'Supplement',
      ]);
    });

    // One piece holds these (invented values, as the label of a product).
    const perPiece = {
      Nutrient.magnesium: 42.0,
      Nutrient.iron: 7.25,
      Nutrient.vitaminC: 120.0,
    };

    Future<SupplementIntake> takeWithNutrients(AppServices services) =>
        services.supplement.save(
          enteredTime: DateTime.utc(2026, 3, 10, 8),
          name: 'Test multivitamin',
          amount: 2,
          amountUnit: 'tablet',
          nutrients: perPiece,
        );

    testWidgets('AC-21.8 the detail view of a supplement with micronutrient '
        'values shows amount × value for each of them', (tester) async {
      final services = testServices();
      await takeWithNutrients(services);

      await openDetail(tester, services);

      expect(textsIn<EntryDetailScreen>(tester), [
        'Date',
        today,
        'Time',
        '08:00',
        'Name',
        'Test multivitamin',
        'Amount',
        '2 tablets',
        'Nutrients counted',
        'Magnesium',
        '84.0 mg (2 × 42.0 mg)',
        'Iron',
        '14.5 mg (2 × 7.3 mg)',
        'Vitamin C',
        '240.0 mg (2 × 120.0 mg)',
        'Edit',
        'Delete',
        'Supplement',
      ]);
    });

    testWidgets('AC-21.8 changing or deleting the saved supplement it came '
        'from does not change them', (tester) async {
      final services = testServices();
      final entry = await services.savedSupplement.save(
        name: 'Test multivitamin',
        amount: 1,
        unit: 'tablet',
        nutrients: perPiece,
      );
      await services.supplement.save(
        enteredTime: DateTime.utc(2026, 3, 10, 8),
        name: entry.name,
        amount: 2,
        amountUnit: entry.defaultUnit,
        nutrients: PieceNutrients.ofSaved(entry),
      );
      await services.savedSupplement.update(
        entry.id,
        name: 'Other supplement',
        unit: 'capsule',
        nutrients: {Nutrient.magnesium: 1},
      );
      await services.savedSupplement.delete(entry.id);

      await openDetail(tester, services);

      expect(inDetail('Test multivitamin'), findsOneWidget);
      expect(inDetail('84.0 mg (2 × 42.0 mg)'), findsOneWidget);
      expect(inDetail('14.5 mg (2 × 7.3 mg)'), findsOneWidget);
      expect(inDetail('240.0 mg (2 × 120.0 mg)'), findsOneWidget);
    });

    testWidgets('AC-21.8 a changed amount changes what the detail view '
        'shows, and a changed name removes the values', (tester) async {
      final services = testServices();
      await takeWithNutrients(services);
      await openDetail(tester, services);

      await press(tester, editButton);
      await tester.enterText(field('Amount (optional)'), '3');
      await press(tester, saveButton);
      expect(inDetail('126.0 mg (3 × 42.0 mg)'), findsOneWidget);
      expect(inDetail('84.0 mg (2 × 42.0 mg)'), findsNothing);

      await press(tester, editButton);
      await tester.enterText(field('Name'), 'Other supplement');
      await press(tester, saveButton);
      expect(inDetail('Other supplement'), findsOneWidget);
      expect(inDetail('Nutrients counted'), findsNothing);
      expect(inDetail('Magnesium'), findsNothing);
    });

    testWidgets('AC-26.1 a supplement can be changed, and shows the new values '
        'everywhere', (tester) async {
      final services = testServices();
      final saved = await take(services);
      await openDetail(tester, services);
      await press(tester, editButton);

      expect(typedIn(tester, 'Name'), 'Test supplement');
      expect(typedIn(tester, 'Amount (optional)'), '1.5');
      expect(typedIn(tester, 'Unit (optional)'), 'capsule');
      expect(typedIn(tester, Strings.notesLabel), 'With a meal');
      await tester.enterText(field('Name'), 'Other supplement');
      await tester.enterText(field('Amount (optional)'), '2');
      await tester.enterText(field('Unit (optional)'), 'tablet');
      await press(tester, saveButton);

      expect(find.byType(SupplementForm), findsNothing);
      expect(inDetail('Other supplement'), findsOneWidget);
      expect(inDetail('2 tablets'), findsOneWidget);
      await back(tester);
      expect(textsIn<TimelineList>(tester), [
        'Supplement',
        'Other supplement · 2 tablets',
        '08:00',
      ]);
      final after = (await rows(services)).single;
      expect(after.id, saved.id);
      expect(after.occurredAtUtc, saved.occurredAtUtc);
    });

    testWidgets('AC-26.1 a cleared amount and unit are removed', (
      tester,
    ) async {
      final services = testServices();
      await take(services);
      await openDetail(tester, services);
      await press(tester, editButton);

      await tester.enterText(field('Amount (optional)'), '');
      await tester.enterText(field('Unit (optional)'), '');
      await press(tester, saveButton);

      final after = (await rows(services)).single;
      expect(after.amount, isNull);
      expect(after.amountUnit, isNull);
      expect(inDetail(Strings.amountLabel), findsNothing);
    });

    testWidgets('AC-26.2 a supplement is deleted only after "Delete" in the '
        'dialog', (tester) async {
      final services = testServices();
      final saved = await take(services);
      await openDetail(tester, services);

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.cancel));
      expect(await rows(services), [saved]);

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.delete));
      expect(find.byType(EntryDetailScreen), findsNothing);
      expect(await rows(services), isEmpty);
      expect(find.text(Strings.nothingLogged), findsOneWidget);
    });

    testWidgets('AC-26.2 a failed delete of a supplement keeps it', (
      tester,
    ) async {
      late FakeSupplementRepository supplement;
      final services = testServices(
        supplement: (database, clock) =>
            supplement = FakeSupplementRepository(database, clock),
      );
      final saved = await take(services);
      await openDetail(tester, services);
      supplement.failing = true;

      await press(tester, deleteButton);
      await press(tester, dialogButton(Strings.delete));

      expect(find.text(Strings.deleteFailed), findsOneWidget);
      expect(await rows(services), [saved]);
    });
  });

  group('an imported glucose reading', () {
    /// Opens the app on a day with one invented reading of 91 mg/dL at 08:00,
    /// taps it on the graph and opens its detail.
    Future<AppServices> openReading(
      WidgetTester tester, {
      String? glucoseUnit,
    }) async {
      final services = testServices();
      await services.glucose.importReadings([
        fakeSample('one', DateTime.utc(2026, 3, 10, 7), mgPerDl: 91),
      ]);
      await services.settings.update(glucoseUnit: glucoseUnit);
      await pumpApp(tester, services);
      final rect = tester.getRect(find.byType(LineChart));
      const left = GlucoseDayChart.valueAxisWidth;
      await tester.tapAt(
        Offset(rect.left + left + (rect.width - left) * 8 / 24, rect.center.dy),
      );
      await tester.pumpAndSettle();
      await press(tester, find.byIcon(Icons.chevron_right).last);
      return services;
    }

    Finder onReading(Finder finder) => find.descendant(
      of: find.byType(GlucoseReadingDetailScreen),
      matching: finder,
    );

    testWidgets('AC-06.5 AC-26.4 shows what is stored, and offers no Edit and '
        'no Delete', (tester) async {
      await openReading(tester);

      for (final text in [
        'Glucose reading',
        today,
        '08:00',
        '91 mg/dL',
        'Dexcom G6',
        'Imported from Apple Health',
      ]) {
        expect(onReading(find.text(text)), findsOneWidget);
      }
      expect(onReading(find.text(Strings.edit)), findsNothing);
      expect(onReading(find.text(Strings.delete)), findsNothing);
      // The way back is the only button.
      expect(onReading(find.bySubtype<FilledButton>()), findsNothing);
      expect(onReading(find.bySubtype<OutlinedButton>()), findsNothing);
      expect(onReading(find.bySubtype<TextButton>()), findsNothing);
      expect(onReading(find.byType(IconButton)), findsOneWidget);
      expect(onReading(find.byType(BackButton)), findsOneWidget);
      expect(onReading(find.byType(TextField)), findsNothing);
    });

    testWidgets('AC-26.4 the graph and the value on it offer no Edit and no '
        'Delete either', (tester) async {
      await openReading(tester);
      await back(tester);

      expect(find.text('91 mg/dL'), findsOneWidget);
      expect(find.text(Strings.edit), findsNothing);
      expect(find.text(Strings.delete), findsNothing);
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.byIcon(Icons.delete_outline), findsNothing);
    });

    testWidgets('AC-08.4 the reading is shown in the chosen unit', (
      tester,
    ) async {
      await openReading(tester, glucoseUnit: 'mmol_l');

      expect(onReading(find.text('5.1 mmol/L')), findsOneWidget);
    });
  });
}
