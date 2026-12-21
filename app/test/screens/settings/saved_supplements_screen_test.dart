import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/screens/settings/saved_supplements_screen.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_record_repositories.dart';
import '../../test_support/test_app.dart';

// All names, amounts and times are invented test values, except the starter
// list of DESIGN §6.8.
void main() {
  Future<void> press(WidgetTester tester, Finder finder) async {
    // A field that was just typed in scrolls itself into view first; let it
    // finish.
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextField, label);
  final saveButton = find.widgetWithText(FilledButton, Strings.save);
  final addButton = find.widgetWithText(
    OutlinedButton,
    Strings.addSavedSupplement,
  );
  Finder dialogButton(String text) => find.widgetWithText(TextButton, text);

  String typedIn(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label)).controller!.text;

  /// A tall screen, so that the whole starter list is on it.
  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  /// Opens Settings → Saved supplements.
  Future<void> openList(WidgetTester tester, AppServices services) async {
    await pumpApp(tester, services);
    await press(tester, find.text(Strings.tabSettings));
    await press(tester, find.text('Saved supplements'));
  }

  Future<List<SavedSupplement>> stored(AppServices services) =>
      services.database.select(services.database.savedSupplements).get();

  Future<void> deleteAll(AppServices services) =>
      services.database.delete(services.database.savedSupplements).go();

  testWidgets('AC-21.4 Settings → Saved supplements lists the starter list '
      'with its amounts and units, by name', (tester) async {
    useTallScreen(tester);
    await openList(tester, testServices());

    expect(textsIn<SavedSupplementList>(tester), [
      'Ashwagandha 500 mg (GymBeam)',
      '1 capsule',
      'Creatine',
      'g',
      'Magnesium bisglycinate (GymBeam)',
      '1 capsule',
      "Men's Essentials (GymBeam)",
      '1 tablet',
      'Omega 3 (GymBeam)',
      '1 capsule',
      'Vitality Complex (GymBeam)',
      '1 tablet',
      'Vitamin D3 Plus 5600 IU (My Power Way)',
      '1 capsule',
    ]);
  });

  testWidgets('AC-21.1 a saved supplement with its usual amount and unit is '
      'added and appears in the list', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    await openList(tester, services);

    await press(tester, addButton);
    expect(find.text('New saved supplement'), findsOneWidget);
    await tester.enterText(field('Name'), 'Test supplement');
    await tester.enterText(field('Usual amount (optional)'), '2');
    await tester.enterText(field('Unit (optional)'), 'tablet');
    await press(tester, saveButton);

    expect(find.byType(SavedSupplementForm), findsNothing);
    expect(find.text(Strings.saved), findsOneWidget);
    final row = (await stored(services))
        .singleWhere((row) => row.name == 'Test supplement');
    expect((row.defaultAmount, row.defaultUnit), (2, 'tablet'));
    expect(find.text('Test supplement'), findsOneWidget);
    expect(find.text('2 tablets'), findsOneWidget);
  });

  testWidgets('AC-21.1 a name alone is enough, and the unit is free text', (
    tester,
  ) async {
    useTallScreen(tester);
    final services = testServices();
    await openList(tester, services);

    await press(tester, addButton);
    await tester.enterText(field('Name'), 'Test powder');
    await press(tester, saveButton);

    final row = (await stored(services))
        .singleWhere((row) => row.name == 'Test powder');
    expect((row.defaultAmount, row.defaultUnit), (null, null));
    expect(find.text('Test powder'), findsOneWidget);
  });

  for (final (label, text, message) in [
    ('Name', '', 'Please enter a name.'),
    ('Name', '   ', 'Please enter a name.'),
    ('Name', 'n' * 101, 'Keep it under 100 characters.'),
    ('Usual amount (optional)', '-1', 'Enter a number of 0 or more.'),
    ('Usual amount (optional)', 'two', 'Enter a number of 0 or more.'),
    ('Unit (optional)', 'u' * 21, 'Keep it under 20 characters.'),
  ]) {
    testWidgets('AC-21.1 "$text" in "$label" shows "$message" and saves '
        'nothing', (tester) async {
      useTallScreen(tester);
      final services = testServices();
      await openList(tester, services);
      await press(tester, addButton);

      await tester.enterText(field('Name'), 'Test supplement');
      await tester.enterText(field(label), text);
      await press(tester, saveButton);

      expect(
        find.descendant(
          of: find.byType(SavedSupplementForm),
          matching: find.text(message),
        ),
        findsOneWidget,
      );
      expect(await stored(services), hasLength(7));
    });
  }

  testWidgets('AC-21.1 a saved supplement can be changed: the form shows what '
      'is saved, and nothing is stored before Save', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    await openList(tester, services);

    await press(tester, find.text('Creatine'));
    expect(typedIn(tester, 'Name'), 'Creatine');
    expect(typedIn(tester, 'Usual amount (optional)'), '');
    expect(typedIn(tester, 'Unit (optional)'), 'g');
    await tester.enterText(field('Name'), 'Creatine powder');
    await tester.enterText(field('Usual amount (optional)'), '5');
    expect(
      (await stored(services)).any((row) => row.name == 'Creatine powder'),
      isFalse,
    );
    await press(tester, saveButton);

    expect(find.byType(SavedSupplementForm), findsNothing);
    expect(find.text('Creatine powder'), findsOneWidget);
    expect(find.text('5 g'), findsOneWidget);
    expect(find.text('Creatine'), findsNothing);
    expect(await stored(services), hasLength(7));
  });

  testWidgets('AC-21.1 leaving the form without Save stores nothing', (
    tester,
  ) async {
    useTallScreen(tester);
    final services = testServices();
    final before = await stored(services);
    await openList(tester, services);

    await press(tester, addButton);
    await tester.enterText(field('Name'), 'Test supplement');
    await press(tester, find.byType(BackButton));

    expect(find.byType(SavedSupplementForm), findsNothing);
    expect(await stored(services), before);
  });

  testWidgets('AC-21.5 a deleted starter entry is gone after "Delete" and '
      'does not come back when the screen is opened again', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    await openList(tester, services);

    await press(tester, find.byTooltip('Delete saved supplement').at(1));
    // Nothing is deleted before the dialog is answered.
    expect(find.text('Delete this saved supplement?'), findsOneWidget);
    expect(
      find.text('Supplements already logged from it are kept.'),
      findsOneWidget,
    );
    await press(tester, dialogButton('Cancel'));
    expect(await stored(services), hasLength(7));
    expect(find.text('Creatine'), findsOneWidget);

    await press(tester, find.byTooltip('Delete saved supplement').at(1));
    await press(tester, dialogButton('Delete'));

    expect(find.text('Creatine'), findsNothing);
    expect(await stored(services), hasLength(6));

    await press(tester, find.byType(BackButton));
    await press(tester, find.text('Saved supplements'));
    expect(find.text('Creatine'), findsNothing);
    expect(find.text('Ashwagandha 500 mg (GymBeam)'), findsOneWidget);
    expect(await stored(services), hasLength(6));
  });

  testWidgets('AC-21.5 an edited starter entry is kept when the screen is '
      'opened again', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    await openList(tester, services);
    await press(tester, find.text('Omega 3 (GymBeam)'));
    await tester.enterText(field('Name'), 'Test fish oil');
    await press(tester, saveButton);

    await press(tester, find.byType(BackButton));
    await press(tester, find.text('Saved supplements'));

    expect(find.text('Test fish oil'), findsOneWidget);
    expect(find.text('Omega 3 (GymBeam)'), findsNothing);
    expect(await stored(services), hasLength(7));
  });

  testWidgets('AC-21.3 changing or deleting a saved supplement leaves a '
      'supplement logged from it as it was', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    final logged = await services.supplement.save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      name: "Men's Essentials (GymBeam)",
      amount: 2,
      amountUnit: 'tablet',
    );
    await openList(tester, services);

    await press(tester, find.text("Men's Essentials (GymBeam)"));
    await tester.enterText(field('Name'), 'Test multivitamin');
    await tester.enterText(field('Unit (optional)'), 'capsule');
    await press(tester, saveButton);
    await press(tester, find.byTooltip('Delete saved supplement').at(4));
    await press(tester, dialogButton('Delete'));

    expect(find.text('Test multivitamin'), findsNothing);
    expect(
      await services.database.select(services.database.supplementIntakes).get(),
      [logged],
    );
  });

  testWidgets('AC-21.5 with no saved supplements the screen says how to add '
      'one', (tester) async {
    final services = testServices();
    await deleteAll(services);

    await openList(tester, services);

    expect(
      find.text('No saved supplements yet. "Add saved supplement" adds one.'),
      findsOneWidget,
    );
    expect(addButton, findsOneWidget);
  });

  testWidgets('AC-21.1 the list says what a piece is and recommends nothing', (
    tester,
  ) async {
    useTallScreen(tester);
    await openList(tester, testServices());

    // Only the explanation, the button and the list itself.
    expect(
      find.text(
        'Each entry is one piece, for example one tablet or one capsule. When '
        'you log one, you only say how many pieces you took.',
      ),
      findsOneWidget,
    );
    expect(textsIn<SavedSupplementsScreen>(tester).toSet(), {
      'Saved supplements',
      Strings.savedSupplementsHelp,
      Strings.addSavedSupplement,
      'Ashwagandha 500 mg (GymBeam)',
      'Creatine',
      'Magnesium bisglycinate (GymBeam)',
      "Men's Essentials (GymBeam)",
      'Omega 3 (GymBeam)',
      'Vitality Complex (GymBeam)',
      'Vitamin D3 Plus 5600 IU (My Power Way)',
      '1 capsule',
      '1 tablet',
      'g',
    });
  });

  final moreNutrients = find.text(Strings.moreNutrients);

  /// The values of one piece of the stored entry [name], by nutrient.
  Future<Map<Nutrient, double>> piece(
    AppServices services,
    String name,
  ) async => PieceNutrients.ofSaved(
    (await stored(services)).singleWhere((row) => row.name == name),
  );

  testWidgets('AC-21.7 the micronutrients of one piece are filled in under '
      '"More nutrients", kept on Save and shown when the entry is opened '
      'again', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    await openList(tester, services);

    await press(tester, addButton);
    // Closed at first, with no value in it.
    expect(field('Magnesium (mg)'), findsNothing);
    await tester.enterText(field('Name'), 'Test multivitamin');
    await tester.enterText(field('Usual amount (optional)'), '1');
    await tester.enterText(field('Unit (optional)'), 'tablet');
    await press(tester, moreNutrients);
    expect(
      find.text(
        'The values below are for one piece. They are multiplied by the '
        'amount you log, and added to the nutrients of the day.',
      ),
      findsOneWidget,
    );
    // The 14 micronutrients, and nothing of energy and the macros.
    expect(find.byType(TextField), findsNWidgets(3 + 14));
    expect(field('Calories (kcal)'), findsNothing);
    await tester.enterText(field('Magnesium (mg)'), '42,5');
    await tester.enterText(field('Vitamin C (mg)'), '120');
    await tester.enterText(field('Vitamin D (µg)'), '2.5');
    await press(tester, saveButton);

    expect(find.byType(SavedSupplementForm), findsNothing);
    expect(await piece(services, 'Test multivitamin'), {
      Nutrient.magnesium: 42.5,
      Nutrient.vitaminC: 120.0,
      Nutrient.vitaminD: 2.5,
    });

    await press(tester, find.text('Test multivitamin'));
    // Open from the start, as the entry holds values.
    expect(typedIn(tester, 'Magnesium (mg)'), '42.5');
    expect(typedIn(tester, 'Vitamin C (mg)'), '120');
    expect(typedIn(tester, 'Vitamin D (µg)'), '2.5');
    expect(typedIn(tester, 'Iron (mg)'), '');
  });

  testWidgets('AC-21.7 a starter entry shows the values of its label, and a '
      'value can be changed or emptied', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    await openList(tester, services);

    await press(tester, find.text("Men's Essentials (GymBeam)"));
    expect(typedIn(tester, 'Magnesium (mg)'), '42');
    expect(typedIn(tester, 'Iron (mg)'), '7.25');
    expect(typedIn(tester, 'Vitamin K (µg)'), '37.5');
    expect(typedIn(tester, 'Calcium (mg)'), '');
    await tester.enterText(field('Magnesium (mg)'), '40');
    await tester.enterText(field('Iron (mg)'), '');
    await tester.enterText(field('Calcium (mg)'), '0');
    await press(tester, saveButton);

    final values = await piece(services, "Men's Essentials (GymBeam)");
    expect(values[Nutrient.magnesium], 40);
    expect(values.containsKey(Nutrient.iron), isFalse);
    // 0 is a value, and the rest is as it was.
    expect(values[Nutrient.calcium], 0);
    expect(values[Nutrient.vitaminC], 120);
    expect(values, hasLength(10));
  });

  testWidgets('AC-21.7 a starter entry that is saved without a change keeps '
      'its values to the last digit', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    final before = await piece(services, "Men's Essentials (GymBeam)");
    await openList(tester, services);

    await press(tester, find.text("Men's Essentials (GymBeam)"));
    await press(tester, saveButton);

    expect(await piece(services, "Men's Essentials (GymBeam)"), before);
    expect(before[Nutrient.vitaminK], 37.5);
  });

  testWidgets('AC-21.7 a micronutrient value with the unit empty shows "This '
      'field is required." and saves nothing', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    await openList(tester, services);
    await press(tester, addButton);

    await tester.enterText(field('Name'), 'Test powder');
    await press(tester, moreNutrients);
    await tester.enterText(field('Calcium (mg)'), '30');
    await press(tester, saveButton);

    expect(
      find.descendant(
        of: find.byType(SavedSupplementForm),
        matching: find.text('This field is required.'),
      ),
      findsOneWidget,
    );
    expect(await stored(services), hasLength(7));

    // A unit is enough to save it.
    await tester.enterText(field('Unit (optional)'), 'scoop');
    await press(tester, saveButton);

    expect(find.byType(SavedSupplementForm), findsNothing);
    expect(await piece(services, 'Test powder'), {Nutrient.calcium: 30.0});
  });

  testWidgets('AC-21.7 without any micronutrient value the unit stays '
      'optional', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    await openList(tester, services);
    await press(tester, addButton);

    await tester.enterText(field('Name'), 'Test powder');
    await press(tester, saveButton);

    expect(find.byType(SavedSupplementForm), findsNothing);
    expect(await piece(services, 'Test powder'), isEmpty);
  });

  group('the daily check', () {
    final dailyCheckSwitch = find.widgetWithText(
      SwitchListTile,
      Strings.savedSupplementDailyCheckLabel,
    );
    final required = find.descendant(
      of: find.byType(SavedSupplementForm),
      matching: find.text('This field is required.'),
    );

    bool isOn(WidgetTester tester) =>
        tester.widget<SwitchListTile>(dailyCheckSwitch).value;

    Future<bool> dailyCheckOf(AppServices services, String name) async =>
        (await stored(services))
            .singleWhere((row) => row.name == name)
            .dailyCheck;

    testWidgets('AC-21.10 the switch is on for Creatine and off for the '
        'other starter entries and for a new one', (tester) async {
      useTallScreen(tester);
      final services = testServices();
      await openList(tester, services);

      await press(tester, find.text('Creatine'));
      expect(isOn(tester), isTrue);
      await press(tester, find.byType(BackButton));
      await press(tester, find.text('Omega 3 (GymBeam)'));
      expect(isOn(tester), isFalse);
      await press(tester, find.byType(BackButton));
      await press(tester, addButton);
      expect(isOn(tester), isFalse);
      expect(
        find.textContaining('Ticking it logs the supplement.'),
        findsOneWidget,
      );
    });

    testWidgets('AC-21.10 turning it on or off and saving keeps it, and it '
        'shows or hides the tick box on the Today tab', (tester) async {
      useTallScreen(tester);
      final services = testServices();
      await openList(tester, services);

      await press(tester, addButton);
      await tester.enterText(field('Name'), 'Test powder');
      await press(tester, dailyCheckSwitch);
      expect(isOn(tester), isTrue);
      await press(tester, saveButton);

      expect(await dailyCheckOf(services, 'Test powder'), isTrue);
      await press(tester, find.byType(BackButton));
      await press(tester, find.text(Strings.tabToday));
      expect(find.widgetWithText(CheckboxListTile, 'Test powder'), findsOne);
      expect(find.widgetWithText(CheckboxListTile, 'Creatine'), findsOne);

      // Back in the list: turn Creatine's check off.
      await press(tester, find.text(Strings.tabSettings));
      await press(tester, find.text('Saved supplements'));
      await press(tester, find.text('Creatine'));
      await press(tester, dailyCheckSwitch);
      expect(isOn(tester), isFalse);
      await press(tester, saveButton);

      expect(await dailyCheckOf(services, 'Creatine'), isFalse);
      // And the saved entry opens with the switch as it was saved.
      await press(tester, find.text('Test powder'));
      expect(isOn(tester), isTrue);
      await press(tester, find.byType(BackButton));
      await press(tester, find.byType(BackButton));
      await press(tester, find.text(Strings.tabToday));
      expect(find.widgetWithText(CheckboxListTile, 'Creatine'), findsNothing);
      expect(find.widgetWithText(CheckboxListTile, 'Test powder'), findsOne);
    });

    testWidgets('AC-21.10 an entry without micronutrient values can have the '
        'daily check without a usual amount', (tester) async {
      useTallScreen(tester);
      final services = testServices();
      await openList(tester, services);
      await press(tester, addButton);

      await tester.enterText(field('Name'), 'Test powder');
      await press(tester, dailyCheckSwitch);
      await press(tester, saveButton);

      expect(find.byType(SavedSupplementForm), findsNothing);
      expect(await dailyCheckOf(services, 'Test powder'), isTrue);
    });

    testWidgets('AC-21.10 with the daily check on and micronutrient values, '
        'the usual amount is required, and a number then saves it', (
      tester,
    ) async {
      useTallScreen(tester);
      final services = testServices();
      await openList(tester, services);
      await press(tester, addButton);
      await tester.enterText(field('Name'), 'Test multivitamin');
      await tester.enterText(field('Unit (optional)'), 'tablet');
      await press(tester, dailyCheckSwitch);
      await press(tester, moreNutrients);
      await tester.enterText(field('Magnesium (mg)'), '42');

      await press(tester, saveButton);

      expect(required, findsOneWidget);
      expect(find.byType(SavedSupplementForm), findsOneWidget);
      expect(await stored(services), hasLength(7));

      await tester.enterText(field('Usual amount (optional)'), '1');
      await press(tester, saveButton);

      expect(find.byType(SavedSupplementForm), findsNothing);
      expect(await dailyCheckOf(services, 'Test multivitamin'), isTrue);
      expect(await piece(services, 'Test multivitamin'), {
        Nutrient.magnesium: 42.0,
      });
    });

    testWidgets('AC-21.10 with micronutrient values but the daily check off, '
        'the usual amount stays optional', (tester) async {
      useTallScreen(tester);
      final services = testServices();
      await openList(tester, services);
      await press(tester, addButton);
      await tester.enterText(field('Name'), 'Test multivitamin');
      await tester.enterText(field('Unit (optional)'), 'tablet');
      await press(tester, moreNutrients);
      await tester.enterText(field('Magnesium (mg)'), '42');

      await press(tester, saveButton);

      expect(find.byType(SavedSupplementForm), findsNothing);
      expect(await dailyCheckOf(services, 'Test multivitamin'), isFalse);
    });

    testWidgets('AC-21.9 the "required" message on the usual amount goes as '
        'soon as the daily check is off, or the values that made it required '
        'are emptied', (tester) async {
      useTallScreen(tester);
      final services = testServices();
      await openList(tester, services);
      await press(tester, addButton);
      await tester.enterText(field('Name'), 'Test multivitamin');
      await tester.enterText(field('Unit (optional)'), 'tablet');
      await press(tester, dailyCheckSwitch);
      await press(tester, moreNutrients);
      await tester.enterText(field('Magnesium (mg)'), '42');
      await press(tester, saveButton);
      expect(required, findsOneWidget);

      // The switch goes off.
      await press(tester, dailyCheckSwitch);
      expect(required, findsNothing);

      // On again, the message is not there before Save, and after Save it is.
      await press(tester, dailyCheckSwitch);
      expect(required, findsNothing);
      await press(tester, saveButton);
      expect(required, findsOneWidget);

      // The values go.
      await tester.enterText(field('Magnesium (mg)'), '');
      await tester.pump();
      expect(required, findsNothing);
    });

    testWidgets('AC-21.9 the "required" message on the unit goes as soon as '
        'the micronutrient values that made it required are emptied', (
      tester,
    ) async {
      useTallScreen(tester);
      final services = testServices();
      await openList(tester, services);
      await press(tester, addButton);
      await tester.enterText(field('Name'), 'Test powder');
      await press(tester, moreNutrients);
      await tester.enterText(field('Calcium (mg)'), '30');
      await tester.enterText(field('Iron (mg)'), '2');
      await press(tester, saveButton);
      expect(required, findsOneWidget);

      // One value is left: the unit is still required.
      await tester.enterText(field('Calcium (mg)'), '');
      await tester.pump();
      expect(required, findsOneWidget);

      await tester.enterText(field('Iron (mg)'), '');
      await tester.pump();
      expect(required, findsNothing);

      // And the form saves without a unit.
      await press(tester, saveButton);
      expect(find.byType(SavedSupplementForm), findsNothing);
      expect(await piece(services, 'Test powder'), isEmpty);
    });

    testWidgets('AC-25.4 AC-25.5 a failed save keeps the form open with the '
        'switch as it was set', (tester) async {
      useTallScreen(tester);
      late FakeSavedSupplementRepository repository;
      final services = testServices(
        savedSupplement: (database, clock) =>
            repository = FakeSavedSupplementRepository(database, clock),
      );
      await openList(tester, services);
      await press(tester, addButton);
      await tester.enterText(field('Name'), 'Test powder');
      await press(tester, dailyCheckSwitch);
      repository.failing = true;

      await press(tester, saveButton);

      expect(find.text("Couldn't save. Please try again."), findsOneWidget);
      expect(find.byType(SavedSupplementForm), findsOneWidget);
      expect(isOn(tester), isTrue);
      expect(await stored(services), hasLength(7));
    });
  });

  testWidgets('AC-21.7 a micronutrient that is not a number shows a message, '
      'opens the section, and saves nothing', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    await openList(tester, services);
    await press(tester, addButton);
    await tester.enterText(field('Name'), 'Test powder');
    await tester.enterText(field('Unit (optional)'), 'scoop');
    await press(tester, moreNutrients);
    await tester.enterText(field('Iron (mg)'), 'lots');
    await tester.enterText(field('Sodium (mg)'), '-1');
    // Closed again, so that the message has to open it.
    await press(tester, moreNutrients);
    expect(field('Iron (mg)'), findsNothing);
    await press(tester, saveButton);

    expect(
      find.descendant(
        of: find.byType(SavedSupplementForm),
        matching: find.text('Enter a number of 0 or more.'),
      ),
      findsNWidgets(2),
    );
    expect(await stored(services), hasLength(7));
  });

  testWidgets('AC-25.5 a failed delete keeps the saved supplement and says '
      'so', (tester) async {
    useTallScreen(tester);
    late FakeSavedSupplementRepository savedSupplement;
    final services = testServices(
      savedSupplement: (database, clock) =>
          savedSupplement = FakeSavedSupplementRepository(database, clock),
    );
    await openList(tester, services);
    savedSupplement.failing = true;

    await press(tester, find.byTooltip('Delete saved supplement').at(1));
    await press(tester, dialogButton('Delete'));

    expect(find.text("Couldn't delete. Please try again."), findsOneWidget);
    expect(find.text('Creatine'), findsOneWidget);
    expect(await stored(services), hasLength(7));

    // The message goes away with the next try, which now works.
    savedSupplement.failing = false;
    await press(tester, find.byTooltip('Delete saved supplement').at(1));
    await press(tester, dialogButton('Delete'));

    expect(find.text("Couldn't delete. Please try again."), findsNothing);
    expect(find.text('Creatine'), findsNothing);
    expect(await stored(services), hasLength(6));
  });

  testWidgets('AC-25.4 AC-25.5 a failed save keeps the form open with what was '
      'typed, and it closes only after the database reports success', (
    tester,
  ) async {
    useTallScreen(tester);
    late FakeSavedSupplementRepository savedSupplement;
    final services = testServices(
      savedSupplement: (database, clock) =>
          savedSupplement = FakeSavedSupplementRepository(database, clock),
    );
    await openList(tester, services);
    await press(tester, find.text('Omega 3 (GymBeam)'));
    await tester.enterText(field('Name'), 'Test fish oil');
    await tester.enterText(field('Usual amount (optional)'), '2');
    await tester.enterText(field('Vitamin E (mg)'), '3');
    savedSupplement.failing = true;

    await press(tester, saveButton);

    expect(find.text("Couldn't save. Please try again."), findsOneWidget);
    expect(find.byType(SavedSupplementForm), findsOneWidget);
    expect(typedIn(tester, 'Name'), 'Test fish oil');
    expect(typedIn(tester, 'Usual amount (optional)'), '2');
    expect(typedIn(tester, 'Vitamin E (mg)'), '3');
    expect(find.text(Strings.saved), findsNothing);
    final unchanged = (await stored(services))
        .singleWhere((row) => row.name == 'Omega 3 (GymBeam)');
    expect(PieceNutrients.ofSaved(unchanged), {Nutrient.vitaminE: 1.0});

    savedSupplement
      ..failing = false
      ..hold = Completer<void>();
    await press(tester, saveButton);
    // While the database has not answered, the form stays and a second tap or
    // going back changes nothing.
    await press(tester, saveButton);
    await press(tester, find.byType(BackButton));
    expect(find.byType(SavedSupplementForm), findsOneWidget);
    expect(find.text(Strings.saved), findsNothing);
    expect(savedSupplement.updateCalls, 2);

    savedSupplement.hold!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(SavedSupplementForm), findsNothing);
    expect(find.text(Strings.saved), findsOneWidget);
    final changed = (await stored(services))
        .singleWhere((row) => row.name == 'Test fish oil');
    expect(changed.defaultAmount, 2);
    expect(PieceNutrients.ofSaved(changed), {Nutrient.vitaminE: 3.0});
  });

  testWidgets('the saved supplements fit an iPhone 16 Pro with large text', (
    tester,
  ) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Anything that does not fit fails the test by itself.
    await openList(tester, testServices());
    await press(tester, addButton);
    await press(tester, moreNutrients);
    await press(tester, saveButton);

    expect(find.text('Please enter a name.'), findsOneWidget);
    expect(field('Folate (µg)'), findsOneWidget);
  });
}
