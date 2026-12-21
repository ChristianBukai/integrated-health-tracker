import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_list.dart';
import 'package:integrated_health_tracker/screens/entry_forms/add_entry_chooser.dart';
import 'package:integrated_health_tracker/screens/entry_forms/food_item_form.dart';
import 'package:integrated_health_tracker/screens/entry_forms/meal_form.dart';
import 'package:integrated_health_tracker/services/record_time.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_record_repositories.dart';
import '../../test_support/test_app.dart';

// All names, values and times are invented test values.
void main() {
  // The clock shows 18:00 on Tuesday 10 March 2026 in Bratislava.
  const today = 'Tue, 10 Mar 2026';
  const yesterday = 'Mon, 9 Mar 2026';

  Future<void> press(WidgetTester tester, Finder finder) async {
    // The bottom of the form is below the edge of the test screen. A field
    // that was just typed in scrolls itself into view first; let it finish.
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  const rule1At800 =
      'Protein, carbs and fat add up to about 800 kcal, which is more than '
      'the calories.';
  const rule2At98 =
      'The calories are much higher than the other values add up to (about '
      '98 kcal).';

  final saveButton = find.widgetWithText(FilledButton, Strings.save);
  final addFood = find.widgetWithText(OutlinedButton, 'Add food item');
  Finder field(String label) => find.widgetWithText(TextField, label);

  /// Opens the app on [services] and goes to the meal form, from today or from
  /// the day before.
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
        matching: find.text(Strings.typeMeal),
      ),
    );
  }

  /// Two foods of an earlier meal, which keep the list of foods.
  const twoFoods = [
    FoodItem(
      name: 'First food',
      quantity: 1,
      quantityUnit: 'piece',
      nutrients: {Nutrient.kcal: 200, Nutrient.protein: 10},
    ),
    FoodItem(
      name: 'Second food',
      quantity: 1,
      quantityUnit: 'piece',
      nutrients: {Nutrient.kcal: 350, Nutrient.protein: 5},
    ),
  ];

  /// Opens the app on [services] and edits the one meal stored in it.
  Future<void> openEdit(WidgetTester tester, AppServices services) async {
    await pumpApp(tester, services);
    await press(tester, find.text('Meal'));
    await press(tester, find.widgetWithText(FilledButton, Strings.edit));
  }

  /// Stores a meal of today at 08:00 and opens it for editing.
  Future<void> editStored(
    WidgetTester tester,
    AppServices services, {
    List<FoodItem> items = twoFoods,
    String? name,
  }) async {
    await services.meal.save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      name: name,
      items: items,
    );
    await openEdit(tester, services);
  }

  String textOf(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label)).controller!.text;

  /// The message shown under [label]'s field.
  String? errorOf(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label)).decoration!.errorText;

  /// Adds a food item through its own form. Nutrients left out stay empty.
  Future<void> addItem(
    WidgetTester tester, {
    String name = 'Test food',
    String? kcal,
    String? protein,
  }) async {
    await press(tester, addFood);
    await tester.enterText(field('Name'), name);
    await tester.enterText(field('Quantity'), '1');
    await tester.enterText(field('Unit'), 'piece');
    if (kcal != null) await tester.enterText(field('Calories (kcal)'), kcal);
    if (protein != null) await tester.enterText(field('Protein (g)'), protein);
    await press(tester, find.widgetWithText(FilledButton, 'Add item'));
  }

  Finder inForm(String text) =>
      find.descendant(of: find.byType(MealForm), matching: find.text(text));

  /// The names and values of the totals shown.
  List<String> totals(WidgetTester tester) => textsIn<MealTotalsList>(tester);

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

  Future<List<Meal>> meals(AppServices services) =>
      services.database.select(services.database.meals).get();
  Future<List<MealItem>> items(AppServices services) async =>
      [...await services.database.select(services.database.mealItems).get()]
        ..sort((a, b) => a.position.compareTo(b.position));

  /// Everything about the stored items except their IDs, which are new after
  /// every save.
  Future<List<Object>> storedItems(AppServices services) async => [
    for (final item in await items(services)) item.copyWith(id: ''),
  ];

  String enteredTimeOf(Meal meal) {
    final time = wallTimeOf(meal.occurredAtUtc, meal.utcOffsetMin);
    return '${meal.localDate} ${Strings.timeOfDay(time)}';
  }

  testWidgets('AC-03.2 a new meal from today has today\'s date and the time '
      'now, and nothing else filled in', (tester) async {
    await startForm(tester, testServices());

    expect(inForm(today), findsOneWidget);
    expect(inForm('18:00'), findsOneWidget);
    for (final textField in tester.widgetList<TextField>(
      find.byType(TextField),
    )) {
      expect(textField.controller!.text, isEmpty);
    }
    expect(
      tester.widgetList<ChoiceChip>(find.byType(ChoiceChip)),
      everyElement(
        isA<ChoiceChip>().having((c) => c.selected, 'selected', false),
      ),
    );
    expect(find.byType(MealTotalsList), findsNothing);
  });

  testWidgets('AC-10.1 a new meal asks for its name and nutrition values, not '
      'for a food name, quantity or unit', (tester) async {
    await startForm(tester, testServices());

    for (final label in [
      'Name',
      'Calories (kcal)',
      'Protein (g)',
      'Carbohydrates (g)',
      'Fat (g)',
    ]) {
      expect(field(label), findsOneWidget, reason: label);
    }
    expect(field('Quantity'), findsNothing);
    expect(field('Unit'), findsNothing);
    expect(addFood, findsNothing);
  });

  testWidgets(
    'AC-10.1 AC-03.4 a meal with a type, a name, notes and nutrition values '
    'is saved as one food and shown on the timeline',
    (tester) async {
      final services = testServices();
      await startForm(tester, services);

      await press(tester, find.widgetWithText(ChoiceChip, 'Lunch'));
      await tester.enterText(field('Name'), ' Test meal ');
      await tester.enterText(field('Calories (kcal)'), '550');
      await tester.enterText(field('Protein (g)'), '20,5');
      await tester.enterText(field('Notes'), 'At home');
      // Nothing is stored before Save.
      expect(await meals(services), isEmpty);
      await press(tester, saveButton);

      final meal = (await meals(services)).single;
      expect(meal.mealType, 'lunch');
      expect(meal.name, 'Test meal');
      expect(meal.notes, 'At home');
      expect(enteredTimeOf(meal), '2026-03-10 18:00');
      final item = (await items(services)).single;
      expect(
        (item.name, item.quantity, item.quantityUnit),
        ('Test meal', 1.0, 'serving'),
      );
      expect(
        (item.kcal, item.proteinG, item.carbsG, item.fatG),
        (550.0, 20.5, null, null),
      );
      expect(find.byType(MealForm), findsNothing);
      expect(find.text(Strings.saved), findsOneWidget);
      expect(textsIn<TimelineList>(tester), [
        'Meal',
        'Test meal · 550 kcal\nCarbs — · Protein 20.5 g · Fat —',
        '18:00',
      ]);
    },
  );

  testWidgets('AC-10.1 a name is enough: the meal type and the values are '
      'optional, and a chosen type can be taken away again', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await press(tester, find.widgetWithText(ChoiceChip, 'Snack'));
    await press(tester, find.widgetWithText(ChoiceChip, 'Snack'));
    await tester.enterText(field('Name'), 'Test meal');
    await press(tester, saveButton);

    expect((await meals(services)).single.mealType, isNull);
    final item = (await items(services)).single;
    expect(
      (item.kcal, item.proteinG, item.carbsG, item.fatG),
      (null, null, null, null),
    );
  });

  testWidgets('AC-10.1 the micronutrients are on the meal form, under "More '
      'nutrients"', (tester) async {
    final services = testServices();
    await startForm(tester, services);
    expect(field('Calcium (mg)'), findsNothing);

    await tester.enterText(field('Name'), 'Test meal');
    await press(tester, find.text('More nutrients'));
    await tester.enterText(field('Calcium (mg)'), '240');
    await press(tester, saveButton);

    expect((await items(services)).single.calciumMg, 240);
  });

  testWidgets('AC-10.2 a new meal without a name shows "Please enter a name." '
      'and nothing is saved', (tester) async {
    final services = testServices();
    await startForm(tester, services);
    await tester.enterText(field('Calories (kcal)'), '200');
    await tester.enterText(field('Name'), '  ');

    await press(tester, saveButton);

    expect(errorOf(tester, 'Name'), 'Please enter a name.');
    expect(await meals(services), isEmpty);
    expect(find.byType(MealForm), findsOneWidget);

    // The message goes once a name is typed.
    await tester.enterText(field('Name'), 'Test meal');
    await tester.pumpAndSettle();
    expect(find.text('Please enter a name.'), findsNothing);
  });

  testWidgets('AC-10.2 a meal saved earlier with several foods still needs at '
      'least one, and may be without a name', (tester) async {
    final services = testServices();
    await editStored(tester, services);
    final before = await storedItems(services);

    await press(tester, find.byTooltip('Remove food item').first);
    await press(tester, find.byTooltip('Remove food item'));
    await press(tester, saveButton);

    expect(inForm('Add at least one food item.'), findsOneWidget);
    expect(find.text('Please enter a name.'), findsNothing);
    expect(await storedItems(services), before);

    // The message goes once there is an item.
    await addItem(tester);
    expect(find.text('Add at least one food item.'), findsNothing);
    await press(tester, saveButton);
    expect((await meals(services)).single.name, isNull);
    expect((await items(services)).single.name, 'Test food');
  });

  testWidgets('AC-10.5 the totals in the form follow every item added, changed '
      'and removed', (tester) async {
    await editStored(tester, testServices());

    expect(totals(tester), [
      'Calories', '550 kcal', //
      'Protein', '15.0 g',
      'Carbohydrates', '— (not recorded)',
      'Fat', '— (not recorded)',
    ]);
    expect(inForm('1 piece · 200 kcal'), findsOneWidget);

    await press(tester, inForm('Second food'));
    await tester.enterText(field('Calories (kcal)'), '400');
    await press(tester, find.widgetWithText(FilledButton, 'Update item'));
    expect(totals(tester).take(2), ['Calories', '600 kcal']);

    await addItem(tester, name: 'Third food', kcal: '100');
    expect(totals(tester).take(2), ['Calories', '700 kcal']);

    await press(tester, find.byTooltip('Remove food item').first);
    expect(inForm('First food'), findsNothing);
    expect(totals(tester).take(2), ['Calories', '500 kcal']);
  });

  testWidgets('AC-10.6 a total with a missing value is marked incomplete, and '
      'one without any value is "not recorded", not 0', (tester) async {
    await editStored(
      tester,
      testServices(),
      items: const [
        FoodItem(
          name: 'First food',
          quantity: 1,
          quantityUnit: 'piece',
          nutrients: {Nutrient.kcal: 200},
        ),
        FoodItem(name: 'Second food', quantity: 1, quantityUnit: 'piece'),
      ],
    );

    expect(totals(tester), [
      'Calories', '200 kcal (incomplete)', //
      'Protein', '— (not recorded)',
      'Carbohydrates', '— (not recorded)',
      'Fat', '— (not recorded)',
    ]);
  });

  testWidgets(
    'AC-10.5 a micronutrient has a total once an item has a value for '
    'it',
    (tester) async {
      await editStored(tester, testServices());

      await press(tester, addFood);
      await tester.enterText(field('Name'), 'Test food');
      await tester.enterText(field('Quantity'), '1');
      await tester.enterText(field('Unit'), 'piece');
      await press(tester, find.text('More nutrients'));
      await tester.enterText(field('Calcium (mg)'), '240');
      await press(tester, find.widgetWithText(FilledButton, 'Add item'));

      expect(totals(tester).skip(8), ['Calcium', '240.0 mg (incomplete)']);
    },
  );

  testWidgets('AC-03.3 from a past day, Save needs the time confirmed', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services, forYesterday: true);
    expect(inForm(yesterday), findsOneWidget);

    await tester.enterText(field('Name'), 'Test meal');
    await press(tester, saveButton);
    expect(find.text('Please confirm the time.'), findsOneWidget);
    expect(await meals(services), isEmpty);

    await pickTime(tester, '07', '30');
    await press(tester, saveButton);
    expect(enteredTimeOf((await meals(services)).single), '2026-03-09 07:30');
  });

  testWidgets('AC-03.5 leaving a partly filled form saves nothing', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);
    await tester.enterText(field('Name'), 'Test meal');

    await press(tester, find.byType(BackButton));

    expect(find.byType(MealForm), findsNothing);
    expect(await meals(services), isEmpty);
    expect(await items(services), isEmpty);
    expect(find.text(Strings.nothingLogged), findsOneWidget);
  });

  testWidgets('AC-03.6 a time in the future is refused', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await pickTime(tester, '18', '06');
    await tester.enterText(field('Name'), 'Test meal');
    await press(tester, saveButton);

    expect(find.text("Time can't be in the future."), findsOneWidget);
    expect(await meals(services), isEmpty);
  });

  testWidgets('SPEC 10.1 a meal name over 100 characters is refused', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);

    await tester.enterText(field('Name'), 'n' * 101);
    await press(tester, saveButton);

    expect(find.text('Keep it under 100 characters.'), findsOneWidget);
    expect(await meals(services), isEmpty);
  });

  testWidgets('AC-25.4 the form closes and confirms only after the database '
      'reports success', (tester) async {
    late FakeMealRepository meal;
    final services = testServices(
      meal: (database, clock) => meal = FakeMealRepository(database, clock),
    );
    await startForm(tester, services);
    meal.hold = Completer<void>();

    await tester.enterText(field('Name'), 'Test meal');
    await press(tester, saveButton);
    // While saving, it cannot be saved again or left.
    await press(tester, saveButton);
    await press(tester, find.text('Save as saved meal'));
    await press(tester, find.byType(BackButton));

    expect(find.byType(AlertDialog), findsNothing);
    expect(inForm('Test meal'), findsOneWidget);
    expect(find.byType(MealForm), findsOneWidget);
    expect(find.text(Strings.saved), findsNothing);
    expect(meal.saveCalls, 1);

    meal.hold!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(MealForm), findsNothing);
    expect(find.text(Strings.saved), findsOneWidget);
  });

  testWidgets('AC-25.4 while a list of foods is saving, nothing can be added '
      'or removed', (tester) async {
    late FakeMealRepository meal;
    final services = testServices(
      meal: (database, clock) => meal = FakeMealRepository(database, clock),
    );
    await editStored(tester, services);
    meal.hold = Completer<void>();

    await press(tester, saveButton);
    await press(tester, addFood);
    await press(tester, find.byTooltip('Remove food item').first);

    expect(find.byType(FoodItemForm), findsNothing);
    expect(inForm('First food'), findsOneWidget);

    meal.hold!.complete();
    await tester.pumpAndSettle();
    expect(find.byType(MealForm), findsNothing);
  });

  testWidgets(
    'AC-25.5 a failed save keeps the form open with everything typed, '
    'and can be tried again',
    (tester) async {
      late FakeMealRepository meal;
      final services = testServices(
        meal: (database, clock) => meal = FakeMealRepository(database, clock),
      );
      await startForm(tester, services);
      meal.failing = true;

      await press(tester, find.widgetWithText(ChoiceChip, 'Dinner'));
      await tester.enterText(field('Name'), 'Test meal');
      await tester.enterText(field('Calories (kcal)'), '200');
      await tester.enterText(field('Notes'), 'At home');
      await press(tester, saveButton);

      expect(find.text("Couldn't save. Please try again."), findsOneWidget);
      expect(
        tester
            .widget<ChoiceChip>(find.widgetWithText(ChoiceChip, 'Dinner'))
            .selected,
        isTrue,
      );
      expect(inForm('Test meal'), findsOneWidget);
      expect(textOf(tester, 'Calories (kcal)'), '200');
      expect(inForm('At home'), findsOneWidget);
      expect(find.text(Strings.saved), findsNothing);
      expect(await meals(services), isEmpty);

      meal.failing = false;
      await press(tester, saveButton);

      expect(find.byType(MealForm), findsNothing);
      expect((await meals(services)).single.name, 'Test meal');
      expect((await items(services)).single.kcal, 200);
    },
  );

  testWidgets('AC-10.9 100 kcal and 200 g protein are refused next to the '
      'calories, and nothing is saved', (tester) async {
    final services = testServices();
    await startForm(tester, services);
    await tester.enterText(field('Name'), 'Test meal');
    await tester.enterText(field('Calories (kcal)'), '100');
    await tester.enterText(field('Protein (g)'), '200');

    await press(tester, saveButton);

    expect(errorOf(tester, 'Calories (kcal)'), rule1At800);
    expect(find.byType(MealForm), findsOneWidget);
    expect(await meals(services), isEmpty);

    // It cannot become a saved meal either.
    await press(tester, find.text('Save as saved meal'));
    expect(find.byType(AlertDialog), findsNothing);

    // The message goes once a value it is about is changed.
    await tester.enterText(field('Protein (g)'), '20');
    await tester.pumpAndSettle();
    expect(find.text(rule1At800), findsNothing);
    await press(tester, saveButton);
    expect((await items(services)).single.proteinG, 20);
  });

  testWidgets('AC-10.10 500 kcal, 10 g protein, 10 g carbs and 2 g fat are '
      'refused, and saved with one of the three left empty', (tester) async {
    final services = testServices();
    await startForm(tester, services);
    await tester.enterText(field('Name'), 'Test meal');
    await tester.enterText(field('Calories (kcal)'), '500');
    await tester.enterText(field('Protein (g)'), '10');
    await tester.enterText(field('Carbohydrates (g)'), '10');
    await tester.enterText(field('Fat (g)'), '2');

    await press(tester, saveButton);

    expect(errorOf(tester, 'Calories (kcal)'), rule2At98);
    expect(await meals(services), isEmpty);

    await tester.enterText(field('Fat (g)'), '');
    await press(tester, saveButton);

    expect(find.byType(MealForm), findsNothing);
    final item = (await items(services)).single;
    expect((item.kcal, item.fatG), (500.0, null));
  });

  testWidgets('AC-10.9 a food of an earlier meal that fails the check is named '
      'when the meal is saved, and stays as it was until then', (tester) async {
    final services = testServices();
    await editStored(
      tester,
      services,
      items: const [
        FoodItem(name: 'First food', quantity: 1, quantityUnit: 'piece'),
        FoodItem(
          name: 'Second food',
          quantity: 1,
          quantityUnit: 'piece',
          nutrients: {Nutrient.kcal: 100, Nutrient.protein: 200},
        ),
      ],
    );
    final before = await storedItems(services);

    await press(tester, saveButton);

    expect(inForm('Second food: $rule1At800'), findsOneWidget);
    expect(await storedItems(services), before);
    await press(tester, find.text('Save as saved meal'));
    expect(find.byType(AlertDialog), findsNothing);
  });

  testWidgets('AC-10.12 a meal with one food opens in the simple form, and '
      'saving without changes loses nothing', (tester) async {
    final services = testServices();
    await editStored(
      tester,
      services,
      name: 'Test lunch',
      items: const [
        FoodItem(
          name: 'Chicken',
          quantity: 150,
          quantityUnit: 'g',
          // 0.1 x 3 is shown as "0.3" and is not exactly that.
          nutrients: {
            Nutrient.kcal: 248,
            Nutrient.protein: 46.5,
            Nutrient.iron: 0.1 * 3,
          },
        ),
      ],
    );
    final before = await storedItems(services);

    expect(textOf(tester, 'Name'), 'Test lunch');
    expect(textOf(tester, 'Calories (kcal)'), '248');
    expect(textOf(tester, 'Protein (g)'), '46.5');
    // Open from the start, as the food has a micronutrient.
    expect(textOf(tester, 'Iron (mg)'), '0.3');
    expect(inForm('Food items'), findsNothing);
    expect(addFood, findsNothing);
    expect(find.byType(MealTotalsList), findsNothing);
    expect(field('Servings'), findsNothing);

    await press(tester, saveButton);

    expect(await storedItems(services), before);
    expect((await meals(services)).single.name, 'Test lunch');
  });

  testWidgets('AC-10.12 a one-food meal without a name shows the food\'s name, '
      'and saving writes it to both', (tester) async {
    final services = testServices();
    await editStored(tester, services, items: [twoFoods.first]);
    final before = await storedItems(services);

    expect(textOf(tester, 'Name'), 'First food');
    await press(tester, saveButton);

    expect((await meals(services)).single.name, 'First food');
    expect(await storedItems(services), before);
  });

  testWidgets('AC-10.12 a changed name goes to the meal and to its one food, '
      'whose quantity and unit are kept', (tester) async {
    final services = testServices();
    await editStored(
      tester,
      services,
      name: 'Test lunch',
      items: const [
        FoodItem(name: 'Chicken', quantity: 150, quantityUnit: 'g'),
      ],
    );

    await tester.enterText(field('Name'), 'Test dinner');
    await tester.enterText(field('Calories (kcal)'), '300');
    await press(tester, saveButton);

    expect((await meals(services)).single.name, 'Test dinner');
    final item = (await items(services)).single;
    expect(
      (item.name, item.quantity, item.quantityUnit, item.kcal),
      ('Test dinner', 150.0, 'g', 300.0),
    );
  });

  testWidgets('AC-10.12 a meal with two foods opens with the list, and saving '
      'without changes loses nothing', (tester) async {
    final services = testServices();
    await editStored(tester, services, name: 'Test lunch');
    final before = await storedItems(services);

    expect(inForm('Food items'), findsOneWidget);
    expect(inForm('First food'), findsOneWidget);
    expect(inForm('Second food'), findsOneWidget);
    expect(field('Calories (kcal)'), findsNothing);
    expect(field('Name (optional)'), findsOneWidget);

    await press(tester, saveButton);

    expect(await storedItems(services), before);
    expect((await meals(services)).single.name, 'Test lunch');
  });

  testWidgets('AC-10.12 the list stays while foods are removed, and a meal '
      'left with one food then opens in the simple form', (tester) async {
    final services = testServices();
    await editStored(tester, services, name: 'Test lunch');

    await press(tester, find.byTooltip('Remove food item').last);
    expect(inForm('Food items'), findsOneWidget);
    expect(field('Calories (kcal)'), findsNothing);
    await press(tester, saveButton);
    expect((await items(services)).single.name, 'First food');

    await press(tester, find.widgetWithText(FilledButton, Strings.edit));

    expect(textOf(tester, 'Name'), 'Test lunch');
    expect(textOf(tester, 'Calories (kcal)'), '200');
    expect(inForm('Food items'), findsNothing);
  });

  testWidgets('the calorie message is shown in full on an iPhone 16 Pro with '
      'large text', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await startForm(tester, testServices());
    await tester.enterText(field('Name'), 'Test meal');
    await tester.enterText(field('Calories (kcal)'), '100');
    await tester.enterText(field('Protein (g)'), '200');

    await press(tester, saveButton);

    final message = tester.renderObject<RenderParagraph>(find.text(rule1At800));
    expect(message.didExceedMaxLines, isFalse);
  });

  testWidgets('the form fits an iPhone 16 Pro with large text', (tester) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = testServices();
    await turnOffDailyChecks(services);
    await services.meal.save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      name: 'n' * 100,
      items: [
        for (final name in ['A long food name ' * 5, 'Test food'])
          FoodItem(
            name: name,
            quantity: 1000000,
            quantityUnit: 'u' * 20,
            nutrients: const {Nutrient.kcal: 5000, Nutrient.vitaminB12: 1},
          ),
      ],
    );

    // Anything that does not fit fails the test by itself.
    await pumpApp(tester, services);
    await press(tester, find.text('Meal'));
    await press(tester, find.widgetWithText(FilledButton, Strings.edit));
    await press(tester, saveButton);

    expect(find.byType(MealForm), findsNothing);
  });

  group('saved meals', () {
    final useSavedMeal = find.widgetWithText(OutlinedButton, 'Use saved meal');
    final saveAsSavedMeal = find.text('Save as saved meal');

    /// The "Save" button of the dialog that asks for a saved meal's name.
    final dialogSave = find.widgetWithText(TextButton, Strings.save);

    /// One food of 400 kcal and 20 g protein.
    const porridge = FoodItem(
      name: 'Oats',
      quantity: 60,
      quantityUnit: 'g',
      nutrients: {Nutrient.kcal: 400, Nutrient.protein: 20},
    );

    Future<void> storeSaved(
      AppServices services, {
      String name = 'Test porridge',
      List<FoodItem> items = const [porridge],
    }) => services.savedMeal.save(name: name, items: items);

    Future<void> pickSaved(
      WidgetTester tester, [
      String name = 'Test porridge',
    ]) async {
      await press(tester, useSavedMeal);
      await press(tester, find.widgetWithText(ListTile, name));
    }

    Future<List<SavedMeal>> savedMeals(AppServices services) =>
        services.database.select(services.database.savedMeals).get();
    Future<List<SavedMealItem>> savedItems(AppServices services) =>
        services.database.select(services.database.savedMealItems).get();

    const milk = FoodItem(
      name: 'Milk',
      quantity: 200,
      quantityUnit: 'ml',
      nutrients: {Nutrient.kcal: 100},
    );

    testWidgets(
      'AC-11.2 "Use saved meal" opens the simple form filled with the '
      'values of a one-food saved meal, ready to save',
      (tester) async {
        final services = testServices();
        await storeSaved(services);
        await startForm(tester, services);
        expect(field('Servings'), findsNothing);

        await pickSaved(tester);

        expect(find.byType(MealForm), findsOneWidget);
        expect(textOf(tester, 'Name'), 'Test porridge');
        expect(textOf(tester, 'Servings'), '1');
        expect(textOf(tester, 'Calories (kcal)'), '400');
        expect(textOf(tester, 'Protein (g)'), '20');
        expect(textOf(tester, 'Carbohydrates (g)'), isEmpty);
        expect(inForm('Food items'), findsNothing);
        // Filled in, but not stored before Save.
        expect(await meals(services), isEmpty);

        await press(tester, saveButton);

        expect(find.byType(MealForm), findsNothing);
        final meal = (await meals(services)).single;
        expect(meal.name, 'Test porridge');
        expect(enteredTimeOf(meal), '2026-03-10 18:00');
        final item = (await items(services)).single;
        expect(
          (item.name, item.quantity, item.quantityUnit),
          ('Test porridge', 60.0, 'g'),
        );
        expect((item.kcal, item.proteinG, item.carbsG), (400.0, 20.0, null));
      },
    );

    testWidgets('AC-11.2 a saved meal with two foods fills the list, ready to '
        'save', (tester) async {
      final services = testServices();
      await storeSaved(services, items: const [porridge, milk]);
      await startForm(tester, services);

      await pickSaved(tester);

      expect(textOf(tester, 'Name'), 'Test porridge');
      expect(textOf(tester, 'Servings'), '1');
      expect(inForm('60 g · 400 kcal'), findsOneWidget);
      expect(inForm('200 ml · 100 kcal'), findsOneWidget);
      expect(field('Calories (kcal)'), findsNothing);
      expect(totals(tester).take(4), [
        'Calories', '500 kcal', //
        'Protein', '20.0 g (incomplete)',
      ]);

      await press(tester, saveButton);

      expect((await meals(services)).single.name, 'Test porridge');
      expect(
        [for (final item in await items(services)) item.name],
        ['Oats', 'Milk'],
      );
    });

    testWidgets('AC-10.2 a new meal filled with a list needs a name too, and '
        'without its foods is a simple meal again', (tester) async {
      final services = testServices();
      await storeSaved(services, items: const [porridge, milk]);
      await startForm(tester, services);
      await pickSaved(tester);

      await tester.enterText(field('Name'), ' ');
      await press(tester, saveButton);
      expect(find.text('Please enter a name.'), findsOneWidget);
      expect(await meals(services), isEmpty);

      await press(tester, find.byTooltip('Remove food item').first);
      await press(tester, find.byTooltip('Remove food item'));

      expect(textOf(tester, 'Calories (kcal)'), isEmpty);
      expect(field('Servings'), findsNothing);
      expect(useSavedMeal, findsOneWidget);
    });

    testWidgets('AC-11.2 a name already typed is not replaced, and with no '
        'saved meals the list says so', (tester) async {
      final services = testServices();
      await startForm(tester, services);

      await press(tester, useSavedMeal);
      expect(find.text(Strings.noSavedMeals), findsOneWidget);
      await press(tester, find.byType(BackButton));
      expect(field('Servings'), findsNothing);

      await storeSaved(services);
      await tester.enterText(field('Name'), 'My breakfast');
      await pickSaved(tester);

      expect(textOf(tester, 'Name'), 'My breakfast');
      expect(textOf(tester, 'Calories (kcal)'), '400');
    });

    testWidgets(
      'AC-11.2 "Use saved meal" is off once a value is typed, and not '
      'offered when editing',
      (tester) async {
        final services = testServices();
        await storeSaved(services);
        await startForm(tester, services);
        bool enabled() => tester.widget<OutlinedButton>(useSavedMeal).enabled;
        expect(enabled(), isTrue);

        await tester.enterText(field('Calories (kcal)'), '100');
        await tester.pumpAndSettle();
        expect(enabled(), isFalse);
        await tester.enterText(field('Calories (kcal)'), '');
        await tester.pumpAndSettle();
        expect(enabled(), isTrue);

        await tester.enterText(field('Name'), 'Test meal');
        await press(tester, saveButton);
        await press(tester, find.text('Meal'));
        await press(tester, find.widgetWithText(FilledButton, Strings.edit));

        expect(useSavedMeal, findsNothing);
        expect(field('Servings'), findsNothing);
      },
    );

    testWidgets('AC-11.3 with 1.5 servings every quantity and nutrient is '
        'multiplied by 1.5', (tester) async {
      final services = testServices();
      await storeSaved(services);
      await startForm(tester, services);
      await pickSaved(tester);

      await tester.enterText(field('Servings'), '1.5');
      await tester.pumpAndSettle();

      // The fields show one serving, and the form says so.
      expect(textOf(tester, 'Calories (kcal)'), '400');
      expect(
        find.text(
          'The values below are for one serving. They are multiplied by the '
          'servings when saved.',
        ),
        findsOneWidget,
      );

      await press(tester, saveButton);

      final item = (await items(services)).single;
      expect((item.quantity, item.kcal, item.proteinG), (90.0, 600.0, 30.0));
      // The saved meal is as it was.
      final saved = (await savedItems(services)).single;
      expect((saved.quantity, saved.kcal, saved.proteinG), (60.0, 400.0, 20.0));
    });

    testWidgets('AC-11.3 a value changed for one serving is multiplied too', (
      tester,
    ) async {
      final services = testServices();
      await storeSaved(services);
      await startForm(tester, services);
      await pickSaved(tester);

      await tester.enterText(field('Calories (kcal)'), '300');
      await tester.enterText(field('Servings'), '2');
      await press(tester, saveButton);

      final item = (await items(services)).single;
      expect((item.quantity, item.kcal, item.proteinG), (120.0, 600.0, 40.0));
    });

    testWidgets('AC-10.9 the values of one serving are checked, before the '
        'servings are applied', (tester) async {
      final services = testServices();
      // 70 kcal from protein is within 20 of 50 kcal. Ten times that is not
      // within 50 of 500.
      await storeSaved(
        services,
        items: const [
          FoodItem(
            name: 'Test food',
            quantity: 1,
            quantityUnit: 'piece',
            nutrients: {Nutrient.kcal: 50, Nutrient.protein: 17.5},
          ),
        ],
      );
      await startForm(tester, services);
      await pickSaved(tester);
      await tester.enterText(field('Servings'), '10');

      // What is multiplied cannot become a saved meal of its own.
      await press(tester, saveAsSavedMeal);
      expect(find.byType(AlertDialog), findsNothing);
      expect(
        errorOf(tester, 'Servings'),
        'Protein, carbs and fat add up to about 700 kcal, which is more than '
        'the calories.',
      );

      await press(tester, saveButton);
      expect((await items(services)).single.kcal, 500);
    });

    testWidgets('AC-10.9 a saved meal that fails the check cannot be logged '
        'until its values are put right', (tester) async {
      final services = testServices();
      await storeSaved(
        services,
        items: const [
          FoodItem(
            name: 'Test food',
            quantity: 1,
            quantityUnit: 'piece',
            nutrients: {Nutrient.kcal: 100, Nutrient.protein: 200},
          ),
        ],
      );
      await startForm(tester, services);
      await pickSaved(tester);
      // Half a serving does not help: one serving is what is checked.
      await tester.enterText(field('Servings'), '0.5');

      await press(tester, saveButton);

      expect(errorOf(tester, 'Calories (kcal)'), rule1At800);
      expect(await meals(services), isEmpty);

      await tester.enterText(field('Protein (g)'), '20');
      await press(tester, saveButton);
      expect((await items(services)).single.proteinG, 10);
    });

    testWidgets('AC-11.3 servings that are not more than 0 and at most 10 are '
        'refused', (tester) async {
      final services = testServices();
      await storeSaved(services);
      await startForm(tester, services);
      await pickSaved(tester);

      for (final (typed, message) in [
        ('0', 'Enter servings between 0 and 10.'),
        ('10.5', 'Enter servings between 0 and 10.'),
        ('-1', 'Enter servings between 0 and 10.'),
        ('', 'This field is required.'),
        ('two', 'Enter a number of 0 or more.'),
      ]) {
        await tester.enterText(field('Servings'), typed);
        await press(tester, saveButton);
        expect(find.text(message), findsOneWidget, reason: typed);

        await press(tester, saveAsSavedMeal);
        expect(find.byType(AlertDialog), findsNothing, reason: typed);
      }
      expect(await meals(services), isEmpty);

      await tester.enterText(field('Servings'), '10');
      await press(tester, saveButton);
      expect((await items(services)).single.kcal, 4000);
    });

    testWidgets('AC-11.3 servings that take a food over its limit are refused, '
        'naming the food', (tester) async {
      final services = testServices();
      await storeSaved(
        services,
        items: const [
          FoodItem(
            name: 'Test food',
            quantity: 1,
            quantityUnit: 'piece',
            nutrients: {Nutrient.kcal: 600},
          ),
        ],
      );
      await startForm(tester, services);
      await pickSaved(tester);

      // 10 servings of 600 kcal are over the 5,000 kcal of one food.
      await tester.enterText(field('Servings'), '10');
      await press(tester, saveButton);

      expect(
        errorOf(tester, 'Servings'),
        'Enter a value between 0 and 5,000 kcal.',
      );
      expect(await meals(services), isEmpty);
    });

    testWidgets('AC-11.3 in a list, the food that is over its limit is named', (
      tester,
    ) async {
      final services = testServices();
      await storeSaved(
        services,
        items: const [
          milk,
          FoodItem(
            name: 'Test food',
            quantity: 1,
            quantityUnit: 'piece',
            nutrients: {Nutrient.kcal: 600},
          ),
        ],
      );
      await startForm(tester, services);
      await pickSaved(tester);

      await tester.enterText(field('Servings'), '10');
      await press(tester, saveButton);

      expect(
        errorOf(tester, 'Servings'),
        'Test food: Enter a value between 0 and 5,000 kcal.',
      );
      expect(await meals(services), isEmpty);
    });

    testWidgets('AC-11.3 a food that was only looked at is still multiplied; '
        'one typed in or changed is saved as typed', (tester) async {
      final services = testServices();
      await storeSaved(
        services,
        items: const [
          porridge,
          FoodItem(
            name: 'Milk',
            quantity: 0.1,
            quantityUnit: 'l',
            nutrients: {Nutrient.kcal: 50},
          ),
        ],
      );
      await startForm(tester, services);
      await pickSaved(tester);
      await tester.enterText(field('Servings'), '3');
      await tester.pumpAndSettle();

      // Milk is opened and closed without a change (3 x 0.1 is not exact in
      // binary); the oats are changed to 100 g.
      await press(tester, inForm('Milk'));
      await press(tester, find.widgetWithText(FilledButton, 'Update item'));
      await press(tester, inForm('Oats'));
      await tester.enterText(field('Quantity'), '100');
      await press(tester, find.widgetWithText(FilledButton, 'Update item'));
      await addItem(tester, name: 'Banana', kcal: '90');
      await tester.enterText(field('Servings'), '2');
      await press(tester, saveButton);

      expect(
        [
          for (final item in await items(services))
            (item.name, item.quantity, item.kcal),
        ],
        [('Oats', 100.0, 1200.0), ('Milk', 0.2, 100.0), ('Banana', 1.0, 90.0)],
      );
    });

    testWidgets('AC-11.1 a new meal can be saved as a saved meal, but not '
        'without a name', (tester) async {
      final services = testServices();
      await startForm(tester, services);
      await tester.enterText(field('Calories (kcal)'), '200');

      // The meal's one food takes the meal's name, so that is needed first.
      await press(tester, saveAsSavedMeal);
      expect(find.byType(AlertDialog), findsNothing);
      expect(errorOf(tester, 'Name'), 'Please enter a name.');

      await tester.enterText(field('Name'), 'Test meal');
      await press(tester, saveAsSavedMeal);
      // The meal's name is offered.
      expect(textOf(tester, 'Saved meal name'), 'Test meal');
      await tester.enterText(field('Saved meal name'), '   ');
      await press(tester, dialogSave);
      expect(find.text('Please enter a name.'), findsOneWidget);
      expect(await savedMeals(services), isEmpty);

      await tester.enterText(field('Saved meal name'), 'Test porridge');
      await press(tester, dialogSave);

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Added to saved meals'), findsOneWidget);
      expect((await savedMeals(services)).single.name, 'Test porridge');
      final item = (await savedItems(services)).single;
      expect(
        (item.name, item.quantity, item.quantityUnit, item.kcal),
        ('Test meal', 1.0, 'serving', 200.0),
      );
      // The meal itself is still only in the form.
      expect(find.byType(MealForm), findsOneWidget);
      expect(await meals(services), isEmpty);
    });

    testWidgets('AC-11.1 a logged meal can be saved as a saved meal, under its '
        'own name unless another is typed', (tester) async {
      final services = testServices();
      await services.meal.save(
        enteredTime: DateTime.utc(2026, 3, 10, 8),
        name: 'Test lunch',
        items: const [porridge],
      );
      await pumpApp(tester, services);
      await press(tester, find.text('Meal'));
      await press(tester, find.widgetWithText(FilledButton, Strings.edit));

      // Cancel creates nothing.
      await press(tester, saveAsSavedMeal);
      expect(textOf(tester, 'Saved meal name'), 'Test lunch');
      await press(tester, find.widgetWithText(TextButton, 'Cancel'));
      expect(await savedMeals(services), isEmpty);

      await press(tester, saveAsSavedMeal);
      await press(tester, dialogSave);

      expect((await savedMeals(services)).single.name, 'Test lunch');
      final saved = (await savedItems(services)).single;
      expect((saved.name, saved.quantity, saved.kcal), ('Oats', 60.0, 400.0));
      expect(await meals(services), hasLength(1));
    });

    testWidgets('AC-11.1 with servings set, the new saved meal holds the foods '
        'as they are shown', (tester) async {
      final services = testServices();
      await storeSaved(services);
      await startForm(tester, services);
      await pickSaved(tester);
      await tester.enterText(field('Servings'), '2');

      await press(tester, saveAsSavedMeal);
      await tester.enterText(field('Saved meal name'), 'Double porridge');
      await press(tester, dialogSave);

      final doubled = (await savedItems(services))
          .singleWhere((item) => item.quantity == 120);
      expect(doubled.kcal, 800);
      expect(await savedMeals(services), hasLength(2));
    });

    testWidgets('AC-25.4 AC-25.5 the name dialog closes only after the saved '
        'meal is stored, and keeps the name after a failure', (tester) async {
      late FakeSavedMealRepository savedMeal;
      final services = testServices(
        savedMeal: (database, clock) =>
            savedMeal = FakeSavedMealRepository(database, clock),
      );
      await startForm(tester, services);
      await tester.enterText(field('Name'), 'Test meal');
      await press(tester, saveAsSavedMeal);
      await tester.enterText(field('Saved meal name'), 'Test porridge');
      savedMeal.failing = true;
      await press(tester, dialogSave);

      expect(find.text("Couldn't save. Please try again."), findsOneWidget);
      expect(textOf(tester, 'Saved meal name'), 'Test porridge');
      expect(find.text('Added to saved meals'), findsNothing);
      expect(await savedMeals(services), isEmpty);

      savedMeal
        ..failing = false
        ..hold = Completer<void>();
      await press(tester, dialogSave);
      // While saving, it cannot be saved twice or left.
      await press(tester, dialogSave);
      await press(tester, find.widgetWithText(TextButton, 'Cancel'));
      await tester.tapAt(const Offset(5, 5));
      await tester.pumpAndSettle();
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(savedMeal.saveCalls, 2);

      savedMeal.hold!.complete();
      await tester.pumpAndSettle();

      expect(find.byType(AlertDialog), findsNothing);
      expect(await savedMeals(services), hasLength(1));
    });

    testWidgets('a saved meal fits an iPhone 16 Pro with large text', (
      tester,
    ) async {
      tester.view.physicalSize = const Size(1179, 2556);
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final services = testServices();
      final name = 'n' * 100;
      await storeSaved(services, name: name);
      await startForm(tester, services);

      // Anything that does not fit fails the test by itself.
      await pickSaved(tester, name);
      await press(tester, saveAsSavedMeal);
      await press(tester, dialogSave);

      expect(await savedMeals(services), hasLength(2));
    });
  });
}
