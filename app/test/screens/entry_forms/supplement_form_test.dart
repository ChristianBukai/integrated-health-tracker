import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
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
    // A field that was just typed in scrolls itself into view first; let it
    // finish. The form is taller once it lists micronutrients.
    await tester.pumpAndSettle();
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
    // no hint, suggestion or comment about a supplement or an amount. "Use
    // saved supplement" only opens the user's own list.
    expect(textsIn<SupplementForm>(tester).toSet()..remove(''), {
      'Supplement',
      'Use saved supplement',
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

  final useSaved = find.widgetWithText(
    OutlinedButton,
    Strings.useSavedSupplement,
  );
  final pickerTitle = find.text(Strings.chooseSavedSupplementTitle);

  /// Opens the picker from the form and taps the saved supplement [name].
  Future<void> pick(WidgetTester tester, String name) async {
    await press(tester, useSaved);
    expect(pickerTitle, findsOneWidget);
    await press(tester, find.text(name));
  }

  testWidgets('AC-21.2 "Use saved supplement" lists the saved supplements, and '
      'the one tapped fills in name, amount and unit', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await press(tester, useSaved);
    expect(find.text('Creatine'), findsOneWidget);
    expect(find.text("Men's Essentials (GymBeam)"), findsOneWidget);
    expect(find.text('1 tablet'), findsWidgets);
    await press(tester, find.text("Men's Essentials (GymBeam)"));

    expect(find.byType(SupplementForm), findsOneWidget);
    expect(pickerTitle, findsNothing);
    expect(typedIn(tester, nameField), "Men's Essentials (GymBeam)");
    expect(typedIn(tester, amountField), '1');
    expect(typedIn(tester, unitField), 'tablet');
    // Nothing is saved by picking.
    expect(await stored(services), isEmpty);
  });

  testWidgets('AC-21.2 a saved supplement without an amount leaves the amount '
      'empty', (tester) async {
    await startForm(tester, testServices());

    await pick(tester, 'Creatine');

    expect(typedIn(tester, nameField), 'Creatine');
    expect(typedIn(tester, amountField), isEmpty);
    expect(typedIn(tester, unitField), 'g');
  });

  testWidgets('AC-21.2 every field can be adjusted after picking, and the '
      'record is saved as adjusted', (tester) async {
    final services = testServices();
    await startForm(tester, services);
    await pick(tester, 'Omega 3 (GymBeam)');

    await tester.enterText(nameField, 'Test fish oil');
    await tester.enterText(amountField, '3');
    await tester.enterText(unitField, 'softgel');
    await tester.enterText(notesField, 'With a meal');
    await press(tester, saveButton);

    final intake = (await stored(services)).single;
    expect(intake.name, 'Test fish oil');
    expect(intake.amount, 3);
    expect(intake.amountUnit, 'softgel');
    expect(intake.notes, 'With a meal');
    expect(textsIn<TimelineList>(tester), [
      'Supplement',
      'Test fish oil · 3 softgel',
      '18:00',
    ]);
  });

  testWidgets('AC-21.2 going back from the picker changes nothing', (
    tester,
  ) async {
    await startForm(tester, testServices());
    await tester.enterText(nameField, 'Test supplement');
    await tester.enterText(amountField, '4');

    await press(tester, useSaved);
    await press(tester, find.byType(BackButton));

    expect(find.byType(SupplementForm), findsOneWidget);
    expect(typedIn(tester, nameField), 'Test supplement');
    expect(typedIn(tester, amountField), '4');
  });

  testWidgets('AC-21.2 an empty list of saved supplements says so in the '
      'picker', (tester) async {
    final services = testServices();
    await services.database.delete(services.database.savedSupplements).go();
    await startForm(tester, services);

    await press(tester, useSaved);

    expect(find.text(Strings.noSavedSupplements), findsOneWidget);
  });

  testWidgets('AC-21.6 a saved supplement of 1 tablet, logged as 2, shows its '
      'name and "2 tablets" on the timeline', (tester) async {
    final services = testServices();
    await startForm(tester, services);
    await pick(tester, "Men's Essentials (GymBeam)");

    await tester.enterText(amountField, '2');
    await press(tester, saveButton);

    final intake = (await stored(services)).single;
    expect((intake.amount, intake.amountUnit), (2, 'tablet'));
    expect(textsIn<TimelineList>(tester), [
      'Supplement',
      "Men's Essentials (GymBeam) · 2 tablets",
      '18:00',
    ]);
  });

  testWidgets('AC-21.6 an amount of 1 is shown in the singular', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);
    await pick(tester, 'Vitamin D3 Plus 5600 IU (My Power Way)');

    await press(tester, saveButton);

    expect(textsIn<TimelineList>(tester), [
      'Supplement',
      'Vitamin D3 Plus 5600 IU (My Power Way) · 1 capsule',
      '18:00',
    ]);
  });

  testWidgets('AC-21.3 a record logged from a saved supplement is not changed '
      'by changing or deleting the saved supplement', (tester) async {
    final services = testServices();
    await startForm(tester, services);
    await pick(tester, 'Omega 3 (GymBeam)');
    await press(tester, saveButton);
    final logged = await stored(services);

    final omega =
        (await services.database
                .select(services.database.savedSupplements)
                .get())
            .singleWhere((row) => row.name == 'Omega 3 (GymBeam)');
    await services.savedSupplement.update(
      omega.id,
      name: 'Test fish oil',
      amount: 2,
      unit: 'softgel',
    );
    await tester.pumpAndSettle();
    expect(await stored(services), logged);
    await services.savedSupplement.delete(omega.id);
    await tester.pumpAndSettle();

    expect(await stored(services), logged);
    expect(textsIn<TimelineList>(tester), [
      'Supplement',
      'Omega 3 (GymBeam) · 1 capsule',
      '18:00',
    ]);
  });

  testWidgets('AC-21.2 a saved record being changed has no picker', (
    tester,
  ) async {
    final services = testServices();
    final saved = await services.supplement.save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      name: 'Test supplement',
    );
    await pumpApp(tester, services);
    await tester.pumpWidget(
      MaterialApp(
        home: ServicesScope(
          services: services,
          child: SupplementForm.edit(intake: saved),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.byType(SupplementForm), findsOneWidget);
    expect(useSaved, findsNothing);
  });

  // What Men's Essentials holds in one piece (DESIGN §6.8).
  const mensEssentials = {
    Nutrient.magnesium: 42.0,
    Nutrient.iron: 7.25,
    Nutrient.vitaminA: 250.0,
    Nutrient.vitaminC: 120.0,
    Nutrient.vitaminD: 2.5,
    Nutrient.vitaminE: 10.0,
    Nutrient.vitaminK: 37.5,
    Nutrient.vitaminB6: 2.8,
    Nutrient.vitaminB12: 5.0,
    Nutrient.folate: 200.0,
  };
  const essentials = "Men's Essentials (GymBeam)";

  Future<Map<Nutrient, double>> savedNutrients(AppServices services) async =>
      PieceNutrients.ofIntake((await stored(services)).single);

  testWidgets('AC-21.9 picking a saved supplement lists the micronutrients '
      'that will be counted, and the record is saved with them', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);

    await pick(tester, essentials);

    expect(inForm('Nutrients counted, per piece'), findsOneWidget);
    expect(
      inForm(
        'The totals multiply these by the amount. Changing the name or the '
        'unit removes them.',
      ),
      findsOneWidget,
    );
    for (final line in [
      'Magnesium 42.0 mg',
      'Iron 7.3 mg',
      'Vitamin A 250.0 µg',
      'Vitamin C 120.0 mg',
      'Vitamin D 2.5 µg',
      'Vitamin E 10.0 mg',
      'Vitamin K 37.5 µg',
      'Vitamin B6 2.8 mg',
      'Vitamin B12 5.0 µg',
      'Folate 200.0 µg',
    ]) {
      expect(inForm(line), findsOneWidget, reason: line);
    }
    await tester.enterText(amountField, '2');
    await press(tester, saveButton);

    final intake = (await stored(services)).single;
    expect((intake.amount, intake.amountUnit), (2, 'tablet'));
    expect(await savedNutrients(services), mensEssentials);
  });

  testWidgets('AC-21.9 a supplement of the list without micronutrient values '
      'lists none, and needs no amount', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await pick(tester, 'Creatine');

    expect(inForm('Nutrients counted, per piece'), findsNothing);
    await press(tester, saveButton);

    final intake = (await stored(services)).single;
    expect(intake.amount, isNull);
    expect(await savedNutrients(services), isEmpty);
  });

  testWidgets('AC-21.9 changing the name removes the micronutrients, and none '
      'is saved', (tester) async {
    final services = testServices();
    await startForm(tester, services);
    await pick(tester, essentials);

    await tester.enterText(nameField, 'Test multivitamin');
    await tester.pumpAndSettle();

    expect(inForm('Nutrients counted, per piece'), findsNothing);
    expect(inForm('Magnesium 42.0 mg'), findsNothing);
    await tester.enterText(amountField, '2');
    await press(tester, saveButton);
    expect(await savedNutrients(services), isEmpty);
    expect((await stored(services)).single.name, 'Test multivitamin');
  });

  testWidgets('AC-21.9 changing the unit removes the micronutrients, and none '
      'is saved', (tester) async {
    final services = testServices();
    await startForm(tester, services);
    await pick(tester, essentials);

    await tester.enterText(unitField, 'capsule');
    await tester.pumpAndSettle();

    expect(inForm('Nutrients counted, per piece'), findsNothing);
    await press(tester, saveButton);
    expect(await savedNutrients(services), isEmpty);
    expect((await stored(services)).single.amountUnit, 'capsule');
  });

  testWidgets('AC-21.9 changing the amount keeps the micronutrients, and '
      'writing the name or unit as it was keeps them too', (tester) async {
    final services = testServices();
    await startForm(tester, services);
    await pick(tester, essentials);

    await tester.enterText(amountField, '3');
    // Spaces around the name and the unit do not make another product.
    await tester.enterText(nameField, '  $essentials ');
    await tester.enterText(unitField, ' tablet');
    await tester.pumpAndSettle();

    expect(inForm('Magnesium 42.0 mg'), findsOneWidget);
    await press(tester, saveButton);
    expect(await savedNutrients(services), mensEssentials);
    expect((await stored(services)).single.amount, 3);
  });

  testWidgets('AC-21.9 with the amount emptied, "This field is required." is '
      'shown and nothing is saved', (tester) async {
    final services = testServices();
    await startForm(tester, services);
    await pick(tester, essentials);

    await tester.enterText(amountField, '');
    await press(tester, saveButton);

    expect(inForm('This field is required.'), findsOneWidget);
    expect(await stored(services), isEmpty);
    expect(find.byType(SupplementForm), findsOneWidget);

    await tester.enterText(amountField, '1');
    await press(tester, saveButton);
    expect(find.byType(SupplementForm), findsNothing);
    expect(await savedNutrients(services), mensEssentials);
  });

  testWidgets('AC-21.9 "This field is required." on the amount goes as soon as '
      'a change of the name removes the micronutrients that made it required', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);
    await pick(tester, essentials);
    await tester.enterText(amountField, '');
    await press(tester, saveButton);
    expect(inForm('This field is required.'), findsOneWidget);

    await tester.enterText(nameField, 'Test multivitamin');
    await tester.pumpAndSettle();

    expect(inForm('This field is required.'), findsNothing);
    expect(inForm('Nutrients counted, per piece'), findsNothing);
    await press(tester, saveButton);
    expect(find.byType(SupplementForm), findsNothing);
  });

  testWidgets('AC-21.9 "This field is required." on the amount goes as soon as '
      'a change of the unit removes the micronutrients that made it required', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);
    await pick(tester, essentials);
    await tester.enterText(amountField, '');
    await press(tester, saveButton);
    expect(inForm('This field is required.'), findsOneWidget);

    await tester.enterText(unitField, 'capsule');
    await tester.pumpAndSettle();

    expect(inForm('This field is required.'), findsNothing);
  });

  testWidgets('AC-21.9 "This field is required." on the amount stays while '
      'the micronutrients stay, also after the amount is typed in and '
      'emptied again', (tester) async {
    final services = testServices();
    await startForm(tester, services);
    await pick(tester, essentials);
    await tester.enterText(amountField, '');
    await press(tester, saveButton);

    // The name as it was, with spaces: the same product, still counted.
    await tester.enterText(nameField, '  $essentials ');
    await tester.pumpAndSettle();

    expect(inForm('This field is required.'), findsOneWidget);
    expect(inForm('Magnesium 42.0 mg'), findsOneWidget);
  });

  testWidgets('AC-21.9 the amount stays optional once the micronutrients are '
      'gone', (tester) async {
    final services = testServices();
    await startForm(tester, services);
    await pick(tester, essentials);

    await tester.enterText(amountField, '');
    await tester.enterText(nameField, 'Test multivitamin');
    await press(tester, saveButton);

    expect(find.byType(SupplementForm), findsNothing);
    expect((await stored(services)).single.amount, isNull);
  });

  testWidgets('AC-21.9 picking another saved supplement replaces the '
      'micronutrients', (tester) async {
    final services = testServices();
    await startForm(tester, services);
    await pick(tester, essentials);

    await pick(tester, 'Omega 3 (GymBeam)');

    expect(inForm('Magnesium 42.0 mg'), findsNothing);
    expect(inForm('Vitamin E 1.0 mg'), findsOneWidget);
    await press(tester, saveButton);
    expect(await savedNutrients(services), {Nutrient.vitaminE: 1.0});
  });

  /// Opens the saved record [intake] in its form.
  Future<void> openEdit(
    WidgetTester tester,
    AppServices services,
    SupplementIntake intake,
  ) async {
    await pumpApp(tester, services);
    await tester.pumpWidget(
      MaterialApp(
        home: ServicesScope(
          services: services,
          child: SupplementForm.edit(intake: intake),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<SupplementIntake> logEssentials(AppServices services) =>
      services.supplement.save(
        enteredTime: DateTime.utc(2026, 3, 10, 8),
        name: essentials,
        amount: 2,
        amountUnit: 'tablet',
        nutrients: mensEssentials,
      );

  testWidgets('AC-21.9 a saved record lists its micronutrients, keeps them '
      'when the amount is changed, and loses them with the name', (
    tester,
  ) async {
    final services = testServices();
    final logged = await logEssentials(services);
    await openEdit(tester, services, logged);

    expect(inForm('Magnesium 42.0 mg'), findsOneWidget);
    await tester.enterText(amountField, '1');
    await press(tester, saveButton);
    final changed = (await stored(services)).single;
    expect(changed.amount, 1);
    expect(PieceNutrients.ofIntake(changed), mensEssentials);

    await openEdit(tester, services, changed);
    await tester.enterText(nameField, 'Test multivitamin');
    await tester.pumpAndSettle();
    expect(inForm('Magnesium 42.0 mg'), findsNothing);
    await press(tester, saveButton);
    expect(await savedNutrients(services), isEmpty);
  });

  testWidgets('AC-21.9 emptying the amount of a saved record with '
      'micronutrients shows "This field is required."', (tester) async {
    final services = testServices();
    final logged = await logEssentials(services);
    await openEdit(tester, services, logged);

    await tester.enterText(amountField, '');
    await press(tester, saveButton);

    expect(inForm('This field is required.'), findsOneWidget);
    expect((await stored(services)).single.amount, 2);
  });

  testWidgets('AC-21.9 a saved record that was logged before micronutrients '
      'existed has none to list, and keeps an empty amount', (tester) async {
    final services = testServices();
    final logged = await services.supplement.save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      name: 'Test supplement',
    );
    await openEdit(tester, services, logged);

    expect(inForm('Nutrients counted, per piece'), findsNothing);
    await press(tester, saveButton);

    expect(find.byType(SupplementForm), findsNothing);
    expect((await stored(services)).single.amount, isNull);
  });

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

  testWidgets('the form with a list of micronutrients fits an iPhone 16 Pro '
      'with large text', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    await startForm(tester, testServices());
    await pick(tester, essentials);
    await tester.enterText(amountField, '');
    await press(tester, saveButton);

    expect(inForm('Magnesium 42.0 mg'), findsOneWidget);
    expect(inForm('This field is required.'), findsOneWidget);
  });
}
