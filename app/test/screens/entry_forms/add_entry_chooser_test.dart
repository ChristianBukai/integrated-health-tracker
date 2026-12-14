import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/screens/entry_forms/add_entry_chooser.dart';
import 'package:integrated_health_tracker/screens/entry_forms/exercise_form.dart';
import 'package:integrated_health_tracker/screens/entry_forms/insulin_form.dart';
import 'package:integrated_health_tracker/screens/entry_forms/meal_form.dart';
import 'package:integrated_health_tracker/screens/entry_forms/sleep_form.dart';
import 'package:integrated_health_tracker/screens/entry_forms/supplement_form.dart';
import 'package:integrated_health_tracker/screens/entry_forms/water_form.dart';
import 'package:integrated_health_tracker/screens/entry_forms/weight_form.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/test_app.dart';

void main() {
  Future<void> press(WidgetTester tester, Finder finder) async {
    // The last lines of the chooser can be below the edge of the test screen.
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final addButton = find.widgetWithText(FloatingActionButton, Strings.add);

  testWidgets('AC-03.1 on any day, "Add" opens a chooser that offers meal, '
      'insulin, exercise, water, sleep, weight and supplement', (tester) async {
    await pumpApp(tester, testServices());

    for (final direction in [
      null, // today
      Strings.previousDay,
      Strings.nextDay,
      Strings.nextDay, // tomorrow
    ]) {
      if (direction != null) {
        await press(tester, find.byTooltip(direction));
      }
      await press(tester, addButton);

      expect(find.byType(AddEntryChooser), findsOneWidget);
      expect(textsIn<AddEntryChooser>(tester), [
        'Meal',
        'Insulin',
        'Exercise',
        'Water',
        'Sleep',
        'Weight',
        'Supplement',
      ]);

      // Tapping outside the sheet closes it and opens no form.
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.byType(AddEntryChooser), findsNothing);
      expect(find.byType(WaterForm), findsNothing);
    }
  });

  for (final (name, form) in [
    ('Meal', MealForm),
    ('Insulin', InsulinForm),
    ('Exercise', ExerciseForm),
    ('Water', WaterForm),
    ('Sleep', SleepForm),
    ('Weight', WeightForm),
    ('Supplement', SupplementForm),
  ]) {
    testWidgets('AC-03.1 choosing "$name" opens its form', (tester) async {
      await pumpApp(tester, testServices());
      await press(tester, addButton);

      await press(
        tester,
        find.descendant(
          of: find.byType(AddEntryChooser),
          matching: find.text(name),
        ),
      );

      expect(find.byType(form), findsOneWidget);
    });
  }

  testWidgets('AC-03.1 all seven types are visible at once on an iPhone 16 '
      'Pro', (tester) async {
    // 393 x 852 points at 3 pixels per point, with the notch at the top and
    // the home indicator at the bottom.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 177, bottom: 102);
    tester.view.viewPadding = const FakeViewPadding(top: 177, bottom: 102);
    addTearDown(tester.view.reset);
    await pumpApp(tester, testServices());

    await press(tester, addButton);

    for (final name in ['Meal', 'Supplement']) {
      expect(
        find
            .descendant(
              of: find.byType(AddEntryChooser),
              matching: find.text(name),
            )
            .hitTestable(),
        findsOneWidget,
        reason: name,
      );
    }
  });

  testWidgets('AC-03.1 the "Add" button stays visible below a long day', (
    tester,
  ) async {
    final services = testServices();
    for (var hour = 0; hour < 15; hour++) {
      await services.water.save(
        enteredTime: DateTime.utc(2026, 3, 10, hour),
        amountMl: 100,
      );
    }

    await pumpApp(tester, services);

    expect(addButton.hitTestable(), findsOneWidget);
  });
}
