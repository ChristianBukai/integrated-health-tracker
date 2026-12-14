import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_list.dart';
import 'package:integrated_health_tracker/screens/entry_forms/add_entry_chooser.dart';
import 'package:integrated_health_tracker/screens/entry_forms/supplement_form.dart';
import 'package:integrated_health_tracker/services/record_time.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_record_repositories.dart';
import '../../test_support/test_app.dart';

// All names, amounts and times are invented test values.
void main() {
  // The clock shows 18:00 on Tuesday 10 March 2026 in Bratislava.
  const today = 'Tue, 10 Mar 2026';
  const yesterday = 'Mon, 9 Mar 2026';

  Future<void> press(WidgetTester tester, Finder finder) async {
    // The bottom of the form is below the edge of the test screen.
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final saveButton = find.widgetWithText(FilledButton, Strings.save);
  final nameField = find.widgetWithText(TextField, 'Name');
  final amountField = find.widgetWithText(TextField, 'Amount (optional)');
  final unitField = find.widgetWithText(TextField, 'Unit (optional)');
  final notesField = find.widgetWithText(TextField, Strings.notesLabel);

  /// Opens the app on [services] and goes to the supplement form, from today or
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
        matching: find.text(Strings.typeSupplement),
      ),
    );
  }

  Finder inForm(String text) => find.descendant(
    of: find.byType(SupplementForm),
    matching: find.text(text),
  );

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

  Future<List<SupplementIntake>> stored(AppServices services) =>
      services.database.select(services.database.supplementIntakes).get();

  String enteredTimeOf(SupplementIntake intake) {
    final time = wallTimeOf(intake.occurredAtUtc, intake.utcOffsetMin);
    return '${intake.localDate} ${Strings.timeOfDay(time)}';
  }

  testWidgets('AC-03.2 a new record from today has today\'s date and the time '
      'now', (tester) async {
    await startForm(tester, testServices());

    expect(inForm(today), findsOneWidget);
    expect(inForm('18:00'), findsOneWidget);
  });

  testWidgets(
    'AC-20.1 AC-03.4 a name with an amount, a unit and notes is saved '
    'and shown on the timeline',
    (tester) async {
      final services = testServices();
      await startForm(tester, services);

      await tester.enterText(nameField, 'Test supplement');
      await tester.enterText(amountField, '1000');
      await tester.enterText(unitField, 'IU');
      await tester.enterText(notesField, 'With a meal');
      await press(tester, saveButton);

      final intake = (await stored(services)).single;
      expect(intake.name, 'Test supplement');
      expect(intake.amount, 1000);
      expect(intake.amountUnit, 'IU');
      expect(intake.notes, 'With a meal');
      expect(enteredTimeOf(intake), '2026-03-10 18:00');
      expect(find.byType(SupplementForm), findsNothing);
      expect(textsIn<TimelineList>(tester), [
        'Supplement',
        'Test supplement · 1000 IU',
        '18:00',
      ]);
    },
  );

  testWidgets('AC-20.1 a name alone is enough', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await tester.enterText(nameField, 'Test supplement');
    await press(tester, saveButton);

    final intake = (await stored(services)).single;
    expect(intake.amount, isNull);
    expect(intake.amountUnit, isNull);
    expect(intake.notes, isNull);
  });

  testWidgets('AC-20.1 an amount may have decimals after a comma', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);

    await tester.enterText(nameField, 'Test supplement');
    await tester.enterText(amountField, '1,5');
    await press(tester, saveButton);

    expect((await stored(services)).single.amount, 1.5);
  });

  for (final name in ['', '   ']) {
    testWidgets('AC-20.1 without a name ("$name") "Please enter a name." is '
        'shown and nothing is saved', (tester) async {
      final services = testServices();
      await startForm(tester, services);

      await tester.enterText(nameField, name);
      await tester.enterText(amountField, '1');
      await press(tester, saveButton);

      expect(inForm('Please enter a name.'), findsOneWidget);
      expect(await stored(services), isEmpty);
      expect(find.byType(SupplementForm), findsOneWidget);
    });
  }

  for (final (field, text, message) in [
    (nameField, 'n' * 101, 'Keep it under 100 characters.'),
    (amountField, '-1', 'Enter a number of 0 or more.'),
    (amountField, 'one', 'Enter a number of 0 or more.'),
    (unitField, 'u' * 21, 'Keep it under 20 characters.'),
  ]) {
    testWidgets('SPEC 10.1 "$text" shows "$message" and saves nothing', (
      tester,
    ) async {
      final services = testServices();
      await startForm(tester, services);

      await tester.enterText(nameField, 'Test supplement');
      await tester.enterText(field, text);
      await press(tester, saveButton);

      expect(inForm(message), findsOneWidget);
      expect(await stored(services), isEmpty);
    });
  }

  testWidgets('AC-20.3 a new record\'s fields are empty, also when supplements '
      'were logged before', (tester) async {
    final services = testServices();
    await services.supplement.save(
      enteredTime: DateTime.utc(2026, 3, 10, 17, 50),
      name: 'Test supplement',
      amount: 2,
      amountUnit: 'capsule',
    );

    await startForm(tester, services);

    expect(typedIn(tester, nameField), isEmpty);
    expect(typedIn(tester, amountField), isEmpty);
    expect(typedIn(tester, unitField), isEmpty);
    expect(typedIn(tester, notesField), isEmpty);
    // Nothing on the form but its labels, its date and time and its buttons:
    // no hint, suggestion or comment about a supplement or an amount.
    expect(textsIn<SupplementForm>(tester).toSet()..remove(''), {
      'Supplement',
      today,
      '18:00',
      'Date',
      'Time',
      'Name',
      'Amount (optional)',
      'Unit (optional)',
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

    await tester.enterText(nameField, 'Test supplement');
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
    await tester.enterText(nameField, 'Test supplement');

    await press(tester, find.byType(BackButton));

    expect(find.byType(SupplementForm), findsNothing);
    expect(await stored(services), isEmpty);
    expect(find.text(Strings.nothingLogged), findsOneWidget);
  });

  testWidgets('AC-03.6 a time in the future is refused', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await pickTime(tester, '18', '06');
    await tester.enterText(nameField, 'Test supplement');
    await press(tester, saveButton);

    expect(find.text("Time can't be in the future."), findsOneWidget);
    expect(await stored(services), isEmpty);
  });

  testWidgets('AC-25.4 the form closes and confirms only after the database '
      'reports success', (tester) async {
    late FakeSupplementRepository supplement;
    final services = testServices(
      supplement: (database, clock) =>
          supplement = FakeSupplementRepository(database, clock),
    );
    await startForm(tester, services);
    supplement.hold = Completer<void>();

    await tester.enterText(nameField, 'Test supplement');
    await press(tester, saveButton);
    await press(tester, saveButton);
    await press(tester, find.byType(BackButton));

    expect(find.byType(SupplementForm), findsOneWidget);
    expect(find.text(Strings.saved), findsNothing);
    expect(supplement.saveCalls, 1);

    supplement.hold!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(SupplementForm), findsNothing);
    expect(find.text(Strings.saved), findsOneWidget);
  });

  testWidgets(
    'AC-25.5 a failed save keeps the form open with everything typed, '
    'and can be tried again',
    (tester) async {
      late FakeSupplementRepository supplement;
      final services = testServices(
        supplement: (database, clock) =>
            supplement = FakeSupplementRepository(database, clock),
      );
      await startForm(tester, services);
      supplement.failing = true;

      await tester.enterText(nameField, 'Test supplement');
      await tester.enterText(amountField, '1.5');
      await tester.enterText(unitField, 'capsule');
      await tester.enterText(notesField, 'With a meal');
      await press(tester, saveButton);

      expect(find.text("Couldn't save. Please try again."), findsOneWidget);
      expect(typedIn(tester, nameField), 'Test supplement');
      expect(typedIn(tester, amountField), '1.5');
      expect(typedIn(tester, unitField), 'capsule');
      expect(typedIn(tester, notesField), 'With a meal');
      expect(find.text(Strings.saved), findsNothing);
      expect(await stored(services), isEmpty);

      supplement.failing = false;
      await press(tester, saveButton);

      expect(find.byType(SupplementForm), findsNothing);
      expect((await stored(services)).single.name, 'Test supplement');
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

    expect(find.text('Please enter a name.'), findsOneWidget);
  });
}
