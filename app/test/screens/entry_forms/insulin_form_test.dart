import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_list.dart';
import 'package:integrated_health_tracker/screens/entry_forms/add_entry_chooser.dart';
import 'package:integrated_health_tracker/screens/entry_forms/insulin_form.dart';
import 'package:integrated_health_tracker/services/record_time.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_record_repositories.dart';
import '../../test_support/test_app.dart';

// All amounts, names and times are invented test values.
void main() {
  // The clock shows 18:00 on Tuesday 10 March 2026 in Bratislava.
  const today = 'Tue, 10 Mar 2026';
  const yesterday = 'Mon, 9 Mar 2026';
  const amountMessage = 'Enter an amount between 0 and 100 units.';

  Future<void> press(WidgetTester tester, Finder finder) async {
    // The bottom of the form is below the edge of the test screen.
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final saveButton = find.widgetWithText(FilledButton, Strings.save);
  final amountField = find.widgetWithText(TextField, Strings.amountLabel);
  final typeField = find.widgetWithText(TextField, Strings.insulinTypeLabel);
  final notesField = find.widgetWithText(TextField, Strings.notesLabel);

  /// Opens the app on [services] and goes to the insulin form, from today or
  /// from the day before.
  Future<void> startForm(
    WidgetTester tester,
    AppServices services, {
    bool forYesterday = false,
  }) async {
    await pumpApp(tester, services);
    if (forYesterday) {
      await press(tester, find.byTooltip(Strings.previousDay));
    }
    await press(tester, find.byType(FloatingActionButton));
    await press(
      tester,
      find.descendant(
        of: find.byType(AddEntryChooser),
        matching: find.text(Strings.typeInsulin),
      ),
    );
  }

  Finder inForm(String text) =>
      find.descendant(of: find.byType(InsulinForm), matching: find.text(text));

  /// What has been typed into [field].
  String typedIn(WidgetTester tester, Finder field) =>
      tester.widget<TextField>(field).controller!.text;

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

  Future<List<InsulinEvent>> stored(AppServices services) =>
      services.database.select(services.database.insulinEvents).get();

  String enteredTimeOf(InsulinEvent event) {
    final time = wallTimeOf(event.occurredAtUtc, event.utcOffsetMin);
    return '${event.localDate} ${Strings.timeOfDay(time)}';
  }

  testWidgets('AC-03.2 a new event from today has today\'s date and the time '
      'now', (tester) async {
    await startForm(tester, testServices());

    expect(inForm(today), findsOneWidget);
    expect(inForm('18:00'), findsOneWidget);
  });

  testWidgets('AC-14.1 AC-03.4 an amount with decimals, a name and notes are '
      'saved and shown on the timeline', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await tester.enterText(amountField, '4.5');
    await tester.enterText(typeField, 'Test type A');
    await tester.enterText(notesField, 'With a meal');
    await press(tester, saveButton);

    final event = (await stored(services)).single;
    expect(event.units, 4.5);
    expect(event.insulinType, 'Test type A');
    expect(event.notes, 'With a meal');
    expect(enteredTimeOf(event), '2026-03-10 18:00');
    expect(find.byType(InsulinForm), findsNothing);
    expect(textsIn<TimelineList>(tester), [
      'Insulin',
      '4.5 units · Test type A',
      '18:00',
    ]);
  });

  for (final (text, units) in [('100', 100.0), ('0,5', 0.5)]) {
    testWidgets('AC-14.1 "$text" is saved as $units units, without a name or '
        'notes', (tester) async {
      final services = testServices();
      await startForm(tester, services);

      await tester.enterText(amountField, text);
      await press(tester, saveButton);

      final event = (await stored(services)).single;
      expect(event.units, units);
      expect(event.insulinType, isNull);
      expect(event.notes, isNull);
    });
  }

  for (final text in ['', '0', '-2', '100.5']) {
    testWidgets('AC-14.2 the amount "$text" shows the range message and saves '
        'nothing', (tester) async {
      final services = testServices();
      await startForm(tester, services);

      await tester.enterText(amountField, text);
      await press(tester, saveButton);

      expect(inForm(amountMessage), findsOneWidget);
      expect(await stored(services), isEmpty);
      expect(find.byType(InsulinForm), findsOneWidget);
    });
  }

  testWidgets('SPEC 10.1 a name over 100 characters is refused', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);

    await tester.enterText(amountField, '4');
    await tester.enterText(typeField, 't' * 101);
    await press(tester, saveButton);

    expect(find.text('Keep it under 100 characters.'), findsOneWidget);
    expect(await stored(services), isEmpty);
  });

  testWidgets('AC-14.4 the amount and name are empty on a new event, also with '
      'a carb-heavy meal and other records logged just before', (tester) async {
    final services = testServices();
    final before = DateTime.utc(2026, 3, 10, 17, 50);
    await services.meal.save(
      enteredTime: before,
      mealType: 'dinner',
      items: const [
        FoodItem(
          name: 'Test pasta',
          quantity: 400,
          quantityUnit: 'g',
          nutrients: {Nutrient.kcal: 900, Nutrient.carbs: 180},
        ),
      ],
    );
    await services.insulin.save(
      enteredTime: before,
      units: 7,
      insulinType: 'Test type A',
    );
    await services.exercise.save(
      enteredTime: before,
      activityType: 'cardio',
      durationMin: 30,
    );
    await services.water.save(enteredTime: before, amountMl: 250);

    await startForm(tester, services);

    expect(typedIn(tester, amountField), isEmpty);
    expect(typedIn(tester, typeField), isEmpty);
    expect(typedIn(tester, notesField), isEmpty);
    // Nothing on the form but its labels, its date and time and its buttons:
    // no hint, suggestion or comment about an amount.
    expect(textsIn<InsulinForm>(tester).toSet()..remove(''), {
      'Insulin',
      today,
      '18:00',
      'Date',
      'Time',
      'Amount',
      'units',
      'Insulin type or name (optional)',
      'Notes',
      'Save',
    });
  });

  testWidgets('AC-03.3 from a past day, Save needs the time confirmed', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services, forYesterday: true);
    expect(inForm(yesterday), findsOneWidget);

    await tester.enterText(amountField, '4');
    await press(tester, saveButton);
    expect(find.text('Please confirm the time.'), findsOneWidget);
    expect(await stored(services), isEmpty);

    await pickTime(tester, '07', '30');
    await press(tester, saveButton);
    expect(enteredTimeOf((await stored(services)).single), '2026-03-09 07:30');
  });

  testWidgets('AC-03.5 leaving a partly filled form saves nothing', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);
    await tester.enterText(amountField, '4');

    await press(tester, find.byType(BackButton));

    expect(find.byType(InsulinForm), findsNothing);
    expect(await stored(services), isEmpty);
    expect(find.text(Strings.nothingLogged), findsOneWidget);
  });

  testWidgets('AC-03.6 a time in the future is refused', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await pickTime(tester, '18', '06');
    await tester.enterText(amountField, '4');
    await press(tester, saveButton);

    expect(find.text("Time can't be in the future."), findsOneWidget);
    expect(await stored(services), isEmpty);
  });

  testWidgets('AC-25.4 the form closes and confirms only after the database '
      'reports success', (tester) async {
    late FakeInsulinRepository insulin;
    final services = testServices(
      insulin: (database, clock) =>
          insulin = FakeInsulinRepository(database, clock),
    );
    await startForm(tester, services);
    insulin.hold = Completer<void>();

    await tester.enterText(amountField, '4');
    await press(tester, saveButton);
    await press(tester, saveButton);
    await press(tester, find.byType(BackButton));

    expect(find.byType(InsulinForm), findsOneWidget);
    expect(find.text(Strings.saved), findsNothing);
    expect(insulin.saveCalls, 1);

    insulin.hold!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(InsulinForm), findsNothing);
    expect(find.text(Strings.saved), findsOneWidget);
  });

  testWidgets(
    'AC-25.5 a failed save keeps the form open with everything typed, '
    'and can be tried again',
    (tester) async {
      late FakeInsulinRepository insulin;
      final services = testServices(
        insulin: (database, clock) =>
            insulin = FakeInsulinRepository(database, clock),
      );
      await startForm(tester, services);
      insulin.failing = true;

      await tester.enterText(amountField, '4.5');
      await tester.enterText(typeField, 'Test type A');
      await tester.enterText(notesField, 'With a meal');
      await press(tester, saveButton);

      expect(find.text("Couldn't save. Please try again."), findsOneWidget);
      expect(typedIn(tester, amountField), '4.5');
      expect(typedIn(tester, typeField), 'Test type A');
      expect(typedIn(tester, notesField), 'With a meal');
      expect(find.text(Strings.saved), findsNothing);
      expect(await stored(services), isEmpty);

      insulin.failing = false;
      await press(tester, saveButton);

      expect(find.byType(InsulinForm), findsNothing);
      expect((await stored(services)).single.units, 4.5);
    },
  );

  testWidgets('the form fits an iPhone 16 Pro with large text', (tester) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Anything that does not fit fails the test by itself.
    await startForm(tester, testServices());
    await press(tester, saveButton);

    expect(find.text(amountMessage), findsOneWidget);
  });
}
