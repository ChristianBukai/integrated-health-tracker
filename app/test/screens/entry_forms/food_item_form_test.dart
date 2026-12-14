import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/screens/entry_forms/food_item_form.dart';
import 'package:integrated_health_tracker/strings.dart';

// All names and values are invented test values.
void main() {
  /// What the form closed with.
  FoodItem? added;
  var closed = false;

  Future<void> press(WidgetTester tester, Finder finder) async {
    // The bottom of the form is below the edge of the test screen. A field
    // that was just typed in scrolls itself into view first; let it finish.
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens the form from an empty screen.
  Future<void> openForm(WidgetTester tester, {FoodItem? item}) async {
    added = null;
    closed = false;
    await tester.pumpWidget(
      MaterialApp(
        home: Builder(
          builder: (context) => TextButton(
            onPressed: () async {
              added = await Navigator.of(context).push(
                MaterialPageRoute<FoodItem>(
                  builder: (context) => FoodItemForm(item: item),
                ),
              );
              closed = true;
            },
            child: const Text('open'),
          ),
        ),
      ),
    );
    await press(tester, find.text('open'));
  }

  Finder field(String label) => find.widgetWithText(TextField, label);
  final addButton = find.widgetWithText(FilledButton, 'Add item');
  final moreNutrients = find.text('More nutrients');

  Future<void> fill(
    WidgetTester tester, {
    String name = 'Test food',
    String quantity = '1',
    String unit = 'piece',
  }) async {
    await tester.enterText(field('Name'), name);
    await tester.enterText(field('Quantity'), quantity);
    await tester.enterText(field('Unit'), unit);
  }

  String typedIn(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label)).controller!.text;

  /// The text shown under [label]'s field.
  String? errorOf(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label)).decoration!.errorText;

  const macroLabels = [
    'Calories (kcal)',
    'Protein (g)',
    'Carbohydrates (g)',
    'Fat (g)',
  ];
  const microLabels = [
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

  testWidgets('AC-10.3 AC-10.4 a new item\'s fields are all empty', (
    tester,
  ) async {
    await openForm(tester);
    await press(tester, moreNutrients);

    final fields = tester.widgetList<TextField>(find.byType(TextField));
    expect(fields, hasLength(3 + macroLabels.length + microLabels.length));
    for (final textField in fields) {
      expect(textField.controller!.text, isEmpty);
      expect(textField.decoration!.hintText, isNull);
      expect(textField.decoration!.helperText, isNull);
    }
  });

  for (final (empty, message) in [
    ('Name', 'Please enter a name.'),
    ('Quantity', 'This field is required.'),
    ('Unit', 'This field is required.'),
  ]) {
    testWidgets('AC-10.3 with an empty $empty the item is not added, and that '
        'field shows a message', (tester) async {
      await openForm(tester);
      await fill(tester);
      await tester.enterText(field(empty), '  ');

      await press(tester, addButton);

      expect(errorOf(tester, empty), message);
      expect(closed, isFalse);
      for (final other in ['Name', 'Quantity', 'Unit']) {
        if (other != empty) expect(errorOf(tester, other), isNull);
      }
    });
  }

  for (final (label, text, message) in [
    ('Quantity', '0', 'Enter a quantity greater than 0.'),
    ('Quantity', '-1', 'Enter a quantity greater than 0.'),
    ('Quantity', 'two', 'Enter a number of 0 or more.'),
    ('Name', 'n' * 101, 'Keep it under 100 characters.'),
    ('Unit', 'u' * 21, 'Keep it under 20 characters.'),
  ]) {
    testWidgets('SPEC 10.1 "$text" in $label shows "$message"', (tester) async {
      await openForm(tester);
      await fill(tester);
      await tester.enterText(field(label), text);

      await press(tester, addButton);

      expect(errorOf(tester, label), message);
      expect(closed, isFalse);
    });
  }

  testWidgets(
    'AC-10.4 kcal, protein, carbohydrates and fat are optional fields '
    'with their units, and the 14 micronutrients are under "More '
    'nutrients"',
    (tester) async {
      await openForm(tester);

      for (final label in macroLabels) {
        expect(field(label), findsOneWidget, reason: label);
      }
      for (final label in microLabels) {
        expect(field(label), findsNothing, reason: label);
      }

      await press(tester, moreNutrients);

      for (final label in microLabels) {
        expect(field(label), findsOneWidget, reason: label);
      }

      // And it closes again, without losing what was typed.
      await tester.enterText(field('Iron (mg)'), '2');
      await press(tester, moreNutrients);
      expect(field('Iron (mg)'), findsNothing);
      await press(tester, moreNutrients);
      expect(typedIn(tester, 'Iron (mg)'), '2');
    },
  );

  testWidgets('AC-10.4 every value typed reaches the item under its own '
      'nutrient', (tester) async {
    await openForm(tester);
    await press(tester, moreNutrients);
    await fill(tester, name: '  Test food ', quantity: '1,5', unit: ' cup ');
    for (final (index, label) in [...macroLabels, ...microLabels].indexed) {
      await tester.enterText(field(label), '${index + 1}');
    }
    // Calories that agree with the macronutrients typed: 4×2 + 4×3 + 9×4.
    await tester.enterText(field('Calories (kcal)'), '60');

    await press(tester, addButton);

    expect(added!.name, 'Test food');
    expect(added!.quantity, 1.5);
    expect(added!.quantityUnit, 'cup');
    expect(added!.nutrients, {
      for (final nutrient in Nutrient.values) nutrient: nutrient.index + 1,
      Nutrient.kcal: 60,
    });
  });

  testWidgets('AC-10.4 name, quantity and unit are enough: a nutrient left '
      'empty is not recorded, and a typed 0 is', (tester) async {
    await openForm(tester);
    await fill(tester);
    await tester.enterText(field('Fat (g)'), '0');

    await press(tester, addButton);

    expect(added!.nutrients, {Nutrient.fat: 0});
  });

  for (final (label, text, message) in [
    ('Calories (kcal)', '5001', 'Enter a value between 0 and 5,000 kcal.'),
    ('Protein (g)', '1000.5', 'Enter a value between 0 and 1,000 g.'),
    ('Carbohydrates (g)', '1001', 'Enter a value between 0 and 1,000 g.'),
    ('Fat (g)', '1001', 'Enter a value between 0 and 1,000 g.'),
  ]) {
    testWidgets('AC-10.8 $text in $label shows "$message" and the item is not '
        'added', (tester) async {
      await openForm(tester);
      await fill(tester);
      await tester.enterText(field(label), text);

      await press(tester, addButton);

      expect(errorOf(tester, label), message);
      expect(closed, isFalse);
      expect(find.byType(FoodItemForm), findsOneWidget);
    });
  }

  testWidgets('AC-10.8 the limits themselves are accepted', (tester) async {
    await openForm(tester);
    await fill(tester);
    await tester.enterText(field('Calories (kcal)'), '5000');
    await tester.enterText(field('Protein (g)'), '1000');

    await press(tester, addButton);

    expect(added!.nutrients, {Nutrient.kcal: 5000, Nutrient.protein: 1000});
  });

  testWidgets('AC-10.9 100 kcal and 200 g protein are refused next to the '
      'calories, and the item is not added', (tester) async {
    await openForm(tester);
    await fill(tester);
    await tester.enterText(field('Calories (kcal)'), '100');
    await tester.enterText(field('Protein (g)'), '200');

    await press(tester, addButton);

    const message =
        'Protein, carbs and fat add up to about 800 kcal, which is more than '
        'the calories.';
    expect(errorOf(tester, 'Calories (kcal)'), message);
    expect(errorOf(tester, 'Protein (g)'), isNull);
    expect(closed, isFalse);

    // The message goes once a value it is about is changed.
    await tester.enterText(field('Protein (g)'), '20');
    await tester.pumpAndSettle();
    expect(find.text(message), findsNothing);

    await press(tester, addButton);
    expect(added!.nutrients, {Nutrient.kcal: 100, Nutrient.protein: 20});
  });

  testWidgets('AC-10.10 calories much higher than protein, carbs and fat add '
      'up to are refused', (tester) async {
    await openForm(tester);
    await fill(tester);
    await tester.enterText(field('Calories (kcal)'), '500');
    await tester.enterText(field('Protein (g)'), '10');
    await tester.enterText(field('Carbohydrates (g)'), '10');
    await tester.enterText(field('Fat (g)'), '2');

    await press(tester, addButton);

    expect(
      errorOf(tester, 'Calories (kcal)'),
      'The calories are much higher than the other values add up to (about '
      '98 kcal).',
    );
    expect(closed, isFalse);
  });

  testWidgets('SPEC 10.1 the limit of a field is checked before the calorie '
      'check', (tester) async {
    await openForm(tester);
    await fill(tester);
    await tester.enterText(field('Calories (kcal)'), '100');
    await tester.enterText(field('Protein (g)'), '1001');

    await press(tester, addButton);

    expect(errorOf(tester, 'Calories (kcal)'), isNull);
    expect(
      errorOf(tester, 'Protein (g)'),
      'Enter a value between 0 and 1,000 g.',
    );
    expect(closed, isFalse);
  });

  testWidgets('AC-26.1 a value left as it was keeps every digit', (
    tester,
  ) async {
    await openForm(
      tester,
      item: const FoodItem(
        name: 'Test food',
        quantity: 1,
        quantityUnit: 'piece',
        nutrients: {Nutrient.iron: 0.1 * 3},
      ),
    );

    await press(tester, find.widgetWithText(FilledButton, Strings.updateItem));

    // 0.30000000000000004 is shown as "0.3".
    expect(added!.nutrients[Nutrient.iron], 0.1 * 3);
  });

  testWidgets('SPEC 10.1 a wrong micronutrient is shown even when "More '
      'nutrients" was closed again', (tester) async {
    await openForm(tester);
    await fill(tester);
    await press(tester, moreNutrients);
    await tester.enterText(field('Folate (µg)'), '-1');
    await press(tester, moreNutrients);

    await press(tester, addButton);

    expect(errorOf(tester, 'Folate (µg)'), 'Enter a number of 0 or more.');
    expect(closed, isFalse);
  });

  testWidgets('AC-26.1 an item being changed is filled in, micronutrients '
      'included', (tester) async {
    await openForm(
      tester,
      item: const FoodItem(
        name: 'Test food',
        quantity: 1500,
        quantityUnit: 'ml',
        nutrients: {Nutrient.kcal: 62.5, Nutrient.calcium: 120},
      ),
    );

    expect(typedIn(tester, 'Name'), 'Test food');
    // Without a thousands separator: "1,500" would be read as 1.5.
    expect(typedIn(tester, 'Quantity'), '1500');
    expect(typedIn(tester, 'Unit'), 'ml');
    expect(typedIn(tester, 'Calories (kcal)'), '62.5');
    expect(typedIn(tester, 'Protein (g)'), isEmpty);
    expect(typedIn(tester, 'Calcium (mg)'), '120');

    await press(tester, find.widgetWithText(FilledButton, Strings.updateItem));

    expect(added!.quantity, 1500);
    expect(added!.nutrients, {Nutrient.kcal: 62.5, Nutrient.calcium: 120});
  });

  testWidgets('AC-03.5 leaving the form adds nothing', (tester) async {
    await openForm(tester);
    await fill(tester);

    await press(tester, find.byType(BackButton));

    expect(closed, isTrue);
    expect(added, isNull);
  });

  testWidgets('the form fits an iPhone 16 Pro with large text', (tester) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Anything that does not fit fails the test by itself.
    await openForm(tester);
    await press(tester, moreNutrients);
    await press(tester, addButton);

    expect(errorOf(tester, 'Name'), 'Please enter a name.');
  });
}
