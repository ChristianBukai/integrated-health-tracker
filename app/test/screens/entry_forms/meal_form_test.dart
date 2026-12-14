import 'dart:async';

import 'package:flutter/material.dart';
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
  Future<List<MealItem>> items(AppServices services) =>
      services.database.select(services.database.mealItems).get();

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

  testWidgets(
    'AC-10.1 AC-03.4 a meal with a type, a name, notes and food items '
    'is saved and shown on the timeline',
    (tester) async {
      final services = testServices();
      await startForm(tester, services);

      await press(tester, find.widgetWithText(ChoiceChip, 'Lunch'));
      await tester.enterText(field('Name (optional)'), 'Test meal');
      await addItem(tester, name: 'First food', kcal: '200');
      await addItem(tester, name: 'Second food', kcal: '350');
      await tester.enterText(field('Notes'), 'At home');
      // Nothing is stored before Save.
      expect(await meals(services), isEmpty);
      await press(tester, saveButton);

      final meal = (await meals(services)).single;
      expect(meal.mealType, 'lunch');
      expect(meal.name, 'Test meal');
      expect(meal.notes, 'At home');
      expect(enteredTimeOf(meal), '2026-03-10 18:00');
      expect(
        [for (final item in await items(services)) item.name],
        ['First food', 'Second food'],
      );
      expect(find.byType(MealForm), findsNothing);
      expect(find.text(Strings.saved), findsOneWidget);
      expect(textsIn<TimelineList>(tester), [
        'Meal',
        'Test meal · 550 kcal\nCarbs — · Protein — · Fat —',
        '18:00',
      ]);
    },
  );

  testWidgets('AC-10.1 meal type and name are optional, and a chosen type can '
      'be taken away again', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await press(tester, find.widgetWithText(ChoiceChip, 'Snack'));
    await press(tester, find.widgetWithText(ChoiceChip, 'Snack'));
    await addItem(tester);
    await press(tester, saveButton);

    final meal = (await meals(services)).single;
    expect(meal.mealType, isNull);
    expect(meal.name, isNull);
  });

  testWidgets('AC-10.2 a meal without a food item shows "Add at least one food '
      'item." and nothing is saved', (tester) async {
    final services = testServices();
    await startForm(tester, services);
    await tester.enterText(field('Name (optional)'), 'Test meal');

    await press(tester, saveButton);

    expect(inForm('Add at least one food item.'), findsOneWidget);
    expect(await meals(services), isEmpty);
    expect(find.byType(MealForm), findsOneWidget);

    // The message goes once there is an item.
    await addItem(tester);
    expect(find.text('Add at least one food item.'), findsNothing);
  });

  testWidgets('AC-10.5 the totals in the form follow every item added, changed '
      'and removed', (tester) async {
    await startForm(tester, testServices());

    await addItem(tester, name: 'First food', kcal: '200', protein: '10');
    await addItem(tester, name: 'Second food', kcal: '350', protein: '5');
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

    await press(tester, find.byTooltip('Remove food item').first);
    expect(inForm('First food'), findsNothing);
    expect(totals(tester).take(2), ['Calories', '400 kcal']);
  });

  testWidgets('AC-10.6 a total with a missing value is marked incomplete, and '
      'one without any value is "not recorded", not 0', (tester) async {
    await startForm(tester, testServices());

    await addItem(tester, name: 'First food', kcal: '200');
    await addItem(tester, name: 'Second food');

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
      await startForm(tester, testServices());

      await press(tester, addFood);
      await tester.enterText(field('Name'), 'Test food');
      await tester.enterText(field('Quantity'), '1');
      await tester.enterText(field('Unit'), 'piece');
      await press(tester, find.text('More nutrients'));
      await tester.enterText(field('Calcium (mg)'), '240');
      await press(tester, find.widgetWithText(FilledButton, 'Add item'));

      expect(totals(tester).skip(8), ['Calcium', '240.0 mg']);
    },
  );

  testWidgets('AC-03.3 from a past day, Save needs the time confirmed', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services, forYesterday: true);
    expect(inForm(yesterday), findsOneWidget);

    await addItem(tester);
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
    await addItem(tester);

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
    await addItem(tester);
    await press(tester, saveButton);

    expect(find.text("Time can't be in the future."), findsOneWidget);
    expect(await meals(services), isEmpty);
  });

  testWidgets('SPEC 10.1 a meal name over 100 characters is refused', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);

    await addItem(tester);
    await tester.enterText(field('Name (optional)'), 'n' * 101);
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

    await addItem(tester);
    await press(tester, saveButton);
    // While saving, nothing can be added, removed, saved again or left.
    await press(tester, saveButton);
    await press(tester, addFood);
    await press(tester, find.byTooltip('Remove food item'));
    await press(tester, find.byType(BackButton));

    expect(find.byType(FoodItemForm), findsNothing);
    expect(inForm('Test food'), findsOneWidget);
    expect(find.byType(MealForm), findsOneWidget);
    expect(find.text(Strings.saved), findsNothing);
    expect(meal.saveCalls, 1);

    meal.hold!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(MealForm), findsNothing);
    expect(find.text(Strings.saved), findsOneWidget);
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
      await tester.enterText(field('Name (optional)'), 'Test meal');
      await addItem(tester, name: 'Test food', kcal: '200');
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
      expect(inForm('Test food'), findsOneWidget);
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

  testWidgets('the form fits an iPhone 16 Pro with large text', (tester) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = testServices();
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
}
