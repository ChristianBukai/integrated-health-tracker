import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/screens/settings/saved_meals_screen.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_record_repositories.dart';
import '../../test_support/test_app.dart';

// All names, amounts and times are invented test values.
void main() {
  const porridge = FoodItem(
    name: 'Oats',
    quantity: 60,
    quantityUnit: 'g',
    nutrients: {Nutrient.kcal: 228},
  );
  const milk = FoodItem(name: 'Milk', quantity: 200, quantityUnit: 'ml');

  Future<void> press(WidgetTester tester, Finder finder) async {
    // The bottom of a form is below the edge of the test screen. A field that
    // was just typed in scrolls itself into view first; let it finish.
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextField, label);
  final saveButton = find.widgetWithText(FilledButton, Strings.save);
  final deleteButton = find.byTooltip('Delete saved meal');
  Finder dialogButton(String text) => find.widgetWithText(TextButton, text);

  /// Opens Settings → Saved meals.
  Future<void> openList(WidgetTester tester, AppServices services) async {
    await pumpApp(tester, services);
    await press(tester, find.text(Strings.tabSettings));
    await press(tester, find.text('Saved meals'));
  }

  /// Saves the saved meal "Test porridge" and logs a meal copied from it.
  Future<void> storeAndLog(AppServices services) async {
    await services.savedMeal.save(
      name: 'Test porridge',
      items: const [porridge, milk],
    );
    await services.meal.save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      name: 'Test porridge',
      items: const [porridge, milk],
    );
  }

  Future<List<SavedMeal>> savedMeals(AppServices services) =>
      services.database.select(services.database.savedMeals).get();
  Future<List<SavedMealItem>> savedItems(AppServices services) =>
      services.database.select(services.database.savedMealItems).get();

  /// Everything stored about the logged meals.
  Future<List<Object>> loggedMeals(AppServices services) async => [
    ...await services.database.select(services.database.meals).get(),
    ...await services.database.select(services.database.mealItems).get(),
  ];

  testWidgets('AC-11.5 Settings → Saved meals lists them by name, with their '
      'number of foods and energy', (tester) async {
    final services = testServices();
    await services.savedMeal.save(name: 'Test soup', items: const [milk]);
    await services.savedMeal.save(
      name: 'Test porridge',
      items: const [porridge, milk],
    );

    await openList(tester, services);

    expect(textsIn<SavedMealList>(tester), [
      'Test porridge',
      '2 foods · 228 kcal (incomplete)',
      'Test soup',
      '1 food · — kcal',
    ]);
  });

  testWidgets('AC-11.5 with no saved meals the screen says how to make one', (
    tester,
  ) async {
    await openList(tester, testServices());

    expect(
      find.text(
        'No saved meals yet. "Save as saved meal" on the meal form adds one.',
      ),
      findsOneWidget,
    );
  });

  testWidgets('AC-11.5 AC-11.4 a saved meal can be renamed and its foods '
      'changed, and the logged meal stays as it was', (tester) async {
    final services = testServices();
    await storeAndLog(services);
    final logged = await loggedMeals(services);
    await openList(tester, services);

    await press(tester, find.text('Test porridge'));
    await tester.enterText(field('Saved meal name'), 'Test bowl');
    await press(tester, find.byTooltip('Remove food item').last);
    await press(tester, find.text('Oats'));
    await tester.enterText(field('Calories (kcal)'), '300');
    await press(tester, find.widgetWithText(FilledButton, 'Update item'));
    await press(tester, find.widgetWithText(OutlinedButton, 'Add food item'));
    await tester.enterText(field('Name'), 'Apple');
    await tester.enterText(field('Quantity'), '1');
    await tester.enterText(field('Unit'), 'piece');
    await press(tester, find.widgetWithText(FilledButton, 'Add item'));
    // Nothing is stored before Save.
    expect((await savedMeals(services)).single.name, 'Test porridge');
    await press(tester, saveButton);

    expect(find.byType(SavedMealForm), findsNothing);
    expect(find.text(Strings.saved), findsOneWidget);
    expect((await savedMeals(services)).single.name, 'Test bowl');
    expect(
      [for (final item in await savedItems(services)) (item.name, item.kcal)],
      [('Oats', 300.0), ('Apple', null)],
    );
    expect(textsIn<SavedMealList>(tester).first, 'Test bowl');
    expect(await loggedMeals(services), logged);
  });

  testWidgets('AC-11.5 an empty name or an empty food list is refused', (
    tester,
  ) async {
    final services = testServices();
    await services.savedMeal.save(
      name: 'Test soup',
      items: const [porridge, milk],
    );
    await openList(tester, services);
    await press(tester, find.text('Test soup'));

    await tester.enterText(field('Saved meal name'), ' ');
    await press(tester, find.byTooltip('Remove food item').first);
    await press(tester, find.byTooltip('Remove food item'));
    await press(tester, saveButton);

    expect(find.text('Please enter a name.'), findsOneWidget);
    expect(find.text('Add at least one food item.'), findsOneWidget);
    expect((await savedMeals(services)).single.name, 'Test soup');
    expect(await savedItems(services), hasLength(2));
  });

  /// Everything stored about the foods of the saved meals except their IDs,
  /// which are new after every save.
  Future<List<Object>> storedFoods(AppServices services) async => [
    for (final item in await savedItems(services)) item.copyWith(id: ''),
  ];

  String textOf(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label)).controller!.text;

  const tooMuchProtein =
      'Protein, carbs and fat add up to about 800 kcal, which is more than '
      'the calories.';

  testWidgets('AC-10.12 a saved meal with one food shows the simple form, and '
      'saving without changes loses nothing', (tester) async {
    final services = testServices();
    await services.savedMeal.save(
      name: 'Test breakfast',
      items: const [porridge],
    );
    final before = await storedFoods(services);
    await openList(tester, services);

    await press(tester, find.text('Test breakfast'));

    expect(textOf(tester, 'Saved meal name'), 'Test breakfast');
    expect(textOf(tester, 'Calories (kcal)'), '228');
    expect(textOf(tester, 'Protein (g)'), isEmpty);
    expect(find.text('Food items'), findsNothing);
    expect(field('Quantity'), findsNothing);
    expect(field('Unit'), findsNothing);

    await press(tester, saveButton);

    expect(find.byType(SavedMealForm), findsNothing);
    expect((await savedMeals(services)).single.name, 'Test breakfast');
    expect(await storedFoods(services), before);
  });

  testWidgets('AC-11.5 the values and the name of a one-food saved meal can be '
      'changed, and its quantity and unit are kept', (tester) async {
    final services = testServices();
    await services.savedMeal.save(name: 'Test soup', items: const [milk]);
    await openList(tester, services);
    await press(tester, find.text('Test soup'));

    await tester.enterText(field('Saved meal name'), 'Test broth');
    await tester.enterText(field('Calories (kcal)'), '80');
    await press(tester, saveButton);

    expect((await savedMeals(services)).single.name, 'Test broth');
    final item = (await savedItems(services)).single;
    expect(
      (item.name, item.quantity, item.quantityUnit, item.kcal),
      ('Test broth', 200.0, 'ml', 80.0),
    );
  });

  testWidgets('AC-10.9 a one-food saved meal of 100 kcal and 200 g protein is '
      'refused next to the calories', (tester) async {
    final services = testServices();
    await services.savedMeal.save(name: 'Test soup', items: const [milk]);
    final before = await storedFoods(services);
    await openList(tester, services);
    await press(tester, find.text('Test soup'));

    await tester.enterText(field('Calories (kcal)'), '100');
    await tester.enterText(field('Protein (g)'), '200');
    await press(tester, saveButton);

    expect(
      tester.widget<TextField>(field('Calories (kcal)')).decoration!.errorText,
      tooMuchProtein,
    );
    expect(find.byType(SavedMealForm), findsOneWidget);
    expect(await storedFoods(services), before);
  });

  testWidgets('AC-10.9 in a saved meal with several foods, the one that fails '
      'is named', (tester) async {
    final services = testServices();
    // Stored before the check existed.
    await services.savedMeal.save(
      name: 'Test stew',
      items: const [
        porridge,
        FoodItem(
          name: 'Beans',
          quantity: 1,
          quantityUnit: 'cup',
          nutrients: {Nutrient.kcal: 100, Nutrient.protein: 200},
        ),
      ],
    );
    final before = await storedFoods(services);
    await openList(tester, services);
    await press(tester, find.text('Test stew'));

    await press(tester, saveButton);

    expect(find.text('Beans: $tooMuchProtein'), findsOneWidget);
    expect(find.byType(SavedMealForm), findsOneWidget);
    expect(await storedFoods(services), before);
  });

  testWidgets('AC-11.5 a saved meal is deleted only after confirming, and no '
      'logged meal with it', (tester) async {
    final services = testServices();
    await storeAndLog(services);
    final logged = await loggedMeals(services);
    await openList(tester, services);

    await press(tester, deleteButton);
    expect(find.text('Delete this saved meal?'), findsOneWidget);
    expect(find.text('Meals already logged from it are kept.'), findsOneWidget);
    await press(tester, dialogButton('Cancel'));
    expect(await savedMeals(services), hasLength(1));

    await press(tester, deleteButton);
    await press(tester, dialogButton('Delete'));

    expect(await savedMeals(services), isEmpty);
    expect(await savedItems(services), isEmpty);
    expect(find.text(Strings.noSavedMeals), findsOneWidget);
    expect(await loggedMeals(services), logged);
  });

  testWidgets('AC-25.5 a failed delete keeps the saved meal and says so', (
    tester,
  ) async {
    late FakeSavedMealRepository savedMeal;
    final services = testServices(
      savedMeal: (database, clock) =>
          savedMeal = FakeSavedMealRepository(database, clock),
    );
    await services.savedMeal.save(name: 'Test soup', items: const [milk]);
    await openList(tester, services);
    savedMeal.failing = true;

    await press(tester, deleteButton);
    await press(tester, dialogButton('Delete'));

    expect(find.text("Couldn't delete. Please try again."), findsOneWidget);
    expect(find.text('Test soup'), findsOneWidget);
    expect(await savedMeals(services), hasLength(1));
  });

  testWidgets('AC-25.4 AC-25.5 the edit form closes only after the database '
      'reports success, and keeps what was typed after a failure', (
    tester,
  ) async {
    late FakeSavedMealRepository savedMeal;
    final services = testServices(
      savedMeal: (database, clock) =>
          savedMeal = FakeSavedMealRepository(database, clock),
    );
    await services.savedMeal.save(name: 'Test soup', items: const [milk]);
    await openList(tester, services);
    await press(tester, find.text('Test soup'));
    await tester.enterText(field('Saved meal name'), 'Test broth');
    savedMeal.failing = true;

    await press(tester, saveButton);

    expect(find.text("Couldn't save. Please try again."), findsOneWidget);
    expect(find.text('Test broth'), findsOneWidget);
    expect((await savedMeals(services)).single.name, 'Test soup');

    savedMeal
      ..failing = false
      ..hold = Completer<void>();
    await press(tester, saveButton);
    await press(tester, find.byType(BackButton));
    expect(find.byType(SavedMealForm), findsOneWidget);
    expect(find.text(Strings.saved), findsNothing);

    savedMeal.hold!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(SavedMealForm), findsNothing);
    expect((await savedMeals(services)).single.name, 'Test broth');
  });

  testWidgets('the list and the edit form fit an iPhone 16 Pro with large '
      'text', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = testServices();
    await services.savedMeal.save(
      name: 'n' * 100,
      items: [
        FoodItem(
          name: 'A long food name ' * 5,
          quantity: 1000000,
          quantityUnit: 'u' * 20,
          nutrients: const {Nutrient.kcal: 5000},
        ),
      ],
    );

    // Anything that does not fit fails the test by itself.
    await openList(tester, services);
    await press(tester, find.text('n' * 100));
    await press(tester, saveButton);

    expect(find.byType(SavedMealForm), findsNothing);
  });
}
