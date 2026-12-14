import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/screens/settings/targets_screen.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_record_repositories.dart';
import '../../test_support/fixed_clock.dart';
import '../../test_support/test_app.dart';

// All amounts and times are invented test values. "Today" is 10 March 2026.
void main() {
  Future<void> press(WidgetTester tester, Finder finder) async {
    // The bottom of the form is below the edge of the test screen. A field that
    // was just typed in scrolls itself into view first; let it finish.
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextField, label);
  final saveButton = find.widgetWithText(FilledButton, Strings.save);
  const message = 'Enter a number greater than 0.';

  const mainFields = [
    'Calories (kcal)',
    'Protein (g)',
    'Carbohydrates (g)',
    'Fat (g)',
    'Water (ml)',
  ];
  const microFields = [
    'Fibre (g)',
    'Sodium (mg)',
    'Potassium (mg)',
    'Calcium (mg)',
    'Magnesium (mg)',
    'Iron (mg)',
    'Vitamin A (µg)',
    'Vitamin C (mg)',
    'Vitamin D (µg)',
    'Vitamin E (mg)',
    'Vitamin K (µg)',
    'Vitamin B6 (mg)',
    'Vitamin B12 (µg)',
    'Folate (µg)',
  ];

  /// Opens Settings → Targets.
  Future<void> openTargets(WidgetTester tester, AppServices services) async {
    await pumpApp(tester, services);
    await press(tester, find.text(Strings.tabSettings));
    await press(tester, find.text('Targets'));
  }

  /// Leaves the screen and opens it again, to see what was stored.
  Future<void> reopen(WidgetTester tester) async {
    if (find.byType(TargetsScreen).evaluate().isNotEmpty) {
      await press(tester, find.byType(BackButton));
    }
    await press(tester, find.text('Targets'));
  }

  /// What is in each field on the screen, by its label.
  Map<String, String> shown(WidgetTester tester) => {
    for (final textField in tester.widgetList<TextField>(
      find.byType(TextField),
    ))
      textField.decoration!.labelText!: textField.controller!.text,
  };

  Future<List<(String, double?, String)>> nutritionRows(
    AppServices services,
  ) async => [
    for (final row in (await services.target.getRows()).nutrition)
      (row.measure, row.dailyAmount, row.effectiveFrom),
  ];

  Future<List<(int?, String)>> waterRows(AppServices services) async => [
    for (final row in (await services.target.getRows()).water)
      (row.dailyAmountMl, row.effectiveFrom),
  ];

  testWidgets('AC-12.2 AC-12.5 on a fresh installation every field is empty, '
      'with nothing suggested', (tester) async {
    final services = testServices();

    await openTargets(tester, services);
    await press(tester, find.text('More nutrients'));

    expect(shown(tester), {
      for (final label in [...mainFields, ...microFields]) label: '',
    });
    for (final textField in tester.widgetList<TextField>(
      find.byType(TextField),
    )) {
      // Nothing greyed out in or under a field either.
      expect(textField.decoration!.hintText, isNull);
      expect(textField.decoration!.helperText, isNull);
    }
    expect(await nutritionRows(services), isEmpty);
    expect(await waterRows(services), isEmpty);
  });

  testWidgets('AC-12.5 logged meals and water fill in nothing', (tester) async {
    final services = testServices();
    await services.meal.save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      items: const [
        FoodItem(
          name: 'Test food',
          quantity: 1,
          quantityUnit: 'piece',
          nutrients: {Nutrient.kcal: 500, Nutrient.carbs: 90},
        ),
      ],
    );
    await services.water.save(
      enteredTime: DateTime.utc(2026, 3, 10, 9),
      amountMl: 500,
    );

    await openTargets(tester, services);

    expect(shown(tester), {for (final label in mainFields) label: ''});
  });

  testWidgets('AC-12.1 AC-16.3 a target can be set for every nutrient and for '
      'water', (tester) async {
    final services = testServices();
    await openTargets(tester, services);
    await press(tester, find.text('More nutrients'));
    final labels = [...mainFields, ...microFields];
    // A different value for each, and calories that agree with the
    // macronutrients: 4×2 + 4×3 + 9×4.
    String valueFor(int index) => index == 0 ? '60' : '${index + 1}';

    for (final (index, label) in labels.indexed) {
      await tester.enterText(field(label), valueFor(index));
    }
    await press(tester, saveButton);

    expect(find.byType(TargetsScreen), findsNothing);
    expect(find.text(Strings.saved), findsOneWidget);
    expect(await nutritionRows(services), hasLength(18));
    expect(await waterRows(services), [(5, '2026-03-10')]);

    await reopen(tester);

    // The micronutrients are open, because there are targets among them.
    expect(shown(tester), {
      for (final (index, label) in labels.indexed) label: valueFor(index),
    });
  });

  testWidgets('AC-12.1 AC-16.3 targets can be changed and cleared from today, '
      'and earlier days keep theirs', (tester) async {
    final services = testServices();
    await services.targets.setTargets(
      nutrition: {Nutrient.kcal: 2000, Nutrient.protein: 120},
      water: (dailyAmountMl: 2000),
      effectiveFrom: '2026-03-01',
    );
    await openTargets(tester, services);
    expect(shown(tester), {
      'Calories (kcal)': '2000',
      'Protein (g)': '120',
      'Carbohydrates (g)': '',
      'Fat (g)': '',
      'Water (ml)': '2000',
    });

    await tester.enterText(field('Calories (kcal)'), '1800');
    await tester.enterText(field('Protein (g)'), '');
    await tester.enterText(field('Water (ml)'), '2500');
    await press(tester, saveButton);

    final today = await services.targets.getOn('2026-03-10');
    expect(today.nutrition, {Nutrient.kcal: 1800});
    expect(today.waterMl, 2500);
    final yesterday = await services.targets.getOn('2026-03-09');
    expect(yesterday.nutrition, {Nutrient.kcal: 2000, Nutrient.protein: 120});
    expect(yesterday.waterMl, 2000);

    await reopen(tester);
    await tester.enterText(field('Water (ml)'), '');
    await press(tester, saveButton);

    expect((await services.targets.getOn('2026-03-10')).waterMl, isNull);
    expect((await services.targets.getOn('2026-03-09')).waterMl, 2000);
  });

  testWidgets('AC-12.1 only the fields that were changed are stored', (
    tester,
  ) async {
    final services = testServices();
    await services.targets.setTargets(
      nutrition: {Nutrient.kcal: 2000},
      effectiveFrom: '2026-03-01',
    );
    await openTargets(tester, services);

    await tester.enterText(field('Fat (g)'), '70,5');
    await press(tester, saveButton);

    expect(
      await nutritionRows(services),
      unorderedEquals([
        ('kcal', 2000.0, '2026-03-01'),
        ('fat_g', 70.5, '2026-03-10'),
      ]),
    );
    expect(await waterRows(services), isEmpty);
  });

  testWidgets('AC-12.1 the target is stored from the day of saving', (
    tester,
  ) async {
    final clock = FixedClock();
    final services = testServices(clock: clock);
    await openTargets(tester, services);
    await tester.enterText(field('Calories (kcal)'), '2000');
    // Past midnight while the screen is open.
    clock.nowUtc = DateTime.utc(2026, 3, 10, 23, 30);

    await press(tester, saveButton);

    expect(await nutritionRows(services), [('kcal', 2000.0, '2026-03-11')]);
  });

  testWidgets(
    'AC-12.6 0 or a negative number is refused next to its field, and '
    'nothing is saved',
    (tester) async {
      final services = testServices();
      await openTargets(tester, services);

      for (final label in mainFields) {
        for (final text in ['0', '-5']) {
          await tester.enterText(field(label), text);
          await press(tester, saveButton);

          expect(find.byType(TargetsScreen), findsOneWidget);
          expect(
            find.descendant(of: field(label), matching: find.text(message)),
            findsOneWidget,
            reason: '$label $text',
          );
        }
        await tester.enterText(field(label), '');
        await tester.pumpAndSettle();
        expect(find.text(message), findsNothing);
      }
      // One accepted value next to a refused one is not saved either.
      await tester.enterText(field('Calories (kcal)'), '2000');
      await tester.enterText(field('Protein (g)'), '0');
      await press(tester, saveButton);

      expect(await nutritionRows(services), isEmpty);
      expect(await waterRows(services), isEmpty);
    },
  );

  testWidgets('AC-12.6 a refused micronutrient is shown even when its part was '
      'closed again', (tester) async {
    final services = testServices();
    await openTargets(tester, services);
    await press(tester, find.text('More nutrients'));
    await tester.enterText(field('Iron (mg)'), '0');
    await press(tester, find.text('More nutrients'));
    expect(field('Iron (mg)'), findsNothing);

    await press(tester, saveButton);

    expect(
      find.descendant(of: field('Iron (mg)'), matching: find.text(message)),
      findsOneWidget,
    );
    expect(await nutritionRows(services), isEmpty);
  });

  testWidgets('AC-12.7 targets that need more than the calories are refused, '
      'and nothing is saved', (tester) async {
    final services = testServices();
    await openTargets(tester, services);
    // 4 × 200 + 4 × 250 = 1,800, more than 1,500 and its margin of 150.
    await tester.enterText(field('Calories (kcal)'), '1500');
    await tester.enterText(field('Protein (g)'), '200');
    await tester.enterText(field('Carbohydrates (g)'), '250');
    await tester.enterText(field('Water (ml)'), '2000');

    await press(tester, saveButton);

    const refused =
        'Protein, carbs and fat add up to about 1,800 kcal, which is more '
        'than the calories.';
    expect(
      find.descendant(
        of: field('Calories (kcal)'),
        matching: find.text(refused),
      ),
      findsOneWidget,
    );
    expect(find.byType(TargetsScreen), findsOneWidget);
    expect(await nutritionRows(services), isEmpty);
    expect(await waterRows(services), isEmpty);

    // The message goes once a value it is about is changed.
    await tester.enterText(field('Carbohydrates (g)'), '200');
    await tester.pumpAndSettle();
    expect(find.text(refused), findsNothing);
    await press(tester, saveButton);
    expect(await nutritionRows(services), hasLength(3));
  });

  testWidgets('AC-12.7 the targets shown are checked too, changed or not', (
    tester,
  ) async {
    final services = testServices();
    // Stored before the check existed.
    await services.targets.setTargets(
      nutrition: {Nutrient.kcal: 1500, Nutrient.protein: 500},
      effectiveFrom: '2026-03-01',
    );
    await openTargets(tester, services);
    await tester.enterText(field('Water (ml)'), '2000');

    await press(tester, saveButton);

    expect(
      find.text(
        'Protein, carbs and fat add up to about 2,000 kcal, which is more than '
        'the calories.',
      ),
      findsOneWidget,
    );
    expect(await waterRows(services), isEmpty);
  });

  testWidgets('AC-25.4 AC-25.5 the screen closes only after the database '
      'reports success, and keeps what was typed after a failure', (
    tester,
  ) async {
    late FakeTargetRepository target;
    final services = testServices(
      target: (database, clock) =>
          target = FakeTargetRepository(database, clock),
    );
    await openTargets(tester, services);
    await tester.enterText(field('Calories (kcal)'), '2000');
    target.failing = true;

    await press(tester, saveButton);

    expect(find.text("Couldn't save. Please try again."), findsOneWidget);
    expect(shown(tester)['Calories (kcal)'], '2000');
    expect(await nutritionRows(services), isEmpty);

    target
      ..failing = false
      ..hold = Completer<void>();
    await press(tester, saveButton);
    await press(tester, find.byType(BackButton));
    expect(find.byType(TargetsScreen), findsOneWidget);
    expect(find.text(Strings.saved), findsNothing);

    target.hold!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(TargetsScreen), findsNothing);
    expect(await nutritionRows(services), [('kcal', 2000.0, '2026-03-10')]);
  });

  testWidgets('AC-16.3 AC-28.4 in fl oz the water target is typed and shown '
      'in fl oz and stored in ml', (tester) async {
    final services = testServices();
    await services.settings.update(waterUnit: 'fl_oz');
    await openTargets(tester, services);

    await tester.enterText(field('Water (fl oz)'), '64');
    await press(tester, saveButton);

    // 64 × 29.5735295625 = 1892.7…
    expect(await waterRows(services), [(1893, '2026-03-10')]);

    await reopen(tester);
    expect(shown(tester)['Water (fl oz)'], '64');
  });

  testWidgets('AC-28.4 saving in fl oz keeps a water target that was not '
      'changed exactly as stored', (tester) async {
    final services = testServices();
    await services.targets.setTargets(
      nutrition: {},
      water: (dailyAmountMl: 2000),
      effectiveFrom: '2026-03-01',
    );
    await services.settings.update(waterUnit: 'fl_oz');
    await openTargets(tester, services);
    // 67.6 fl oz would convert back to 1999 ml.
    expect(shown(tester)['Water (fl oz)'], '67.6');

    await tester.enterText(field('Calories (kcal)'), '1800');
    await press(tester, saveButton);

    expect(await waterRows(services), [(2000, '2026-03-01')]);
    expect(await nutritionRows(services), [('kcal', 1800.0, '2026-03-10')]);
  });

  testWidgets('leaving without Save stores nothing', (tester) async {
    final services = testServices();
    await openTargets(tester, services);
    await tester.enterText(field('Calories (kcal)'), '2000');

    await press(tester, find.byType(BackButton));

    expect(await nutritionRows(services), isEmpty);
  });

  testWidgets('Settings scrolls when large text makes its entries too tall', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    // The status bar and the home indicator.
    tester.view.padding = const FakeViewPadding(top: 177, bottom: 102);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = testServices();

    // Anything that does not fit fails the test by itself.
    await openTargets(tester, services);
    await press(tester, find.byType(BackButton));
    // The last entry of the list.
    await press(tester, find.text('Weight history'));

    expect(find.byType(TargetsScreen), findsNothing);
  });

  testWidgets('the screen fits an iPhone 16 Pro with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = testServices();

    // Anything that does not fit fails the test by itself.
    await openTargets(tester, services);
    await press(tester, find.text('More nutrients'));
    await tester.enterText(field('Folate (µg)'), '0');
    await press(tester, saveButton);
    await tester.enterText(field('Folate (µg)'), '400');
    await press(tester, saveButton);

    expect(find.byType(TargetsScreen), findsNothing);
  });
}
