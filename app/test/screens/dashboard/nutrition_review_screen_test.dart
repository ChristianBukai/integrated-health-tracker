import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/repositories/meal_repository.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/screens/dashboard/nutrition_review_screen.dart';
import 'package:integrated_health_tracker/screens/dashboard/overview_panel.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fixtures.dart';
import '../../test_support/test_app.dart';

// All foods and amounts are invented test values. The clock shows 18:00 on
// Tuesday 10 March 2026 in Bratislava.
void main() {
  List<FoodItem> foods(Map<Nutrient, double> nutrients) => [
    FoodItem(
      name: 'Test food',
      quantity: 1,
      quantityUnit: 'piece',
      nutrients: nutrients,
    ),
  ];

  Future<MealWithItems> eat(
    AppServices services,
    Map<Nutrient, double> nutrients, {
    int day = 10,
  }) => services.meal.save(
    enteredTime: DateTime.utc(2026, 3, day, 12),
    items: foods(nutrients),
  );

  Future<void> setKcal(AppServices services, double amount) => services.targets
      .setNutritionTarget(Nutrient.kcal, amount, effectiveFrom: '2026-03-01');

  /// Opens the app and the review of today, from the overview.
  Future<void> openReview(WidgetTester tester, AppServices services) async {
    await pumpApp(tester, services);
    await tester.tap(find.byType(OverviewPanel));
    await tester.pumpAndSettle();
    expect(find.byType(NutritionReviewScreen), findsOneWidget);
  }

  /// The nutrients listed, in order.
  List<String> listed(WidgetTester tester) => [
    for (final tile in tester.widgetList<ListTile>(
      find.descendant(
        of: find.byType(NutritionReviewScreen),
        matching: find.byType(ListTile),
      ),
    ))
      (tile.title! as Text).data!,
  ];

  /// The lines shown under one nutrient.
  List<String> lines(WidgetTester tester, Nutrient nutrient) {
    final tile = tester.widget<ListTile>(
      find.descendant(
        of: find.byKey(ValueKey(nutrient)),
        matching: find.byType(ListTile),
      ),
    );
    return (tile.subtitle! as Text).data!.split('\n');
  }

  testWidgets('AC-13.1 kcal, macros and every micronutrient recorded that day '
      'are listed, and no other', (tester) async {
    final services = testServices();
    await eat(services, {Nutrient.kcal: 400, Nutrient.sodium: 150});
    await eat(services, {Nutrient.vitaminC: 12, Nutrient.iron: 0});
    // Another day's micronutrient is not listed.
    await eat(services, {Nutrient.calcium: 100}, day: 9);

    await openReview(tester, services);

    expect(listed(tester), [
      'Calories',
      'Protein',
      'Carbohydrates',
      'Fat',
      'Sodium',
      // A recorded 0 is a value.
      'Iron',
      'Vitamin C',
    ]);
    expect(lines(tester, Nutrient.kcal), ['consumed 400 kcal (incomplete)']);
    expect(lines(tester, Nutrient.protein), ['consumed — (not recorded)']);
    expect(lines(tester, Nutrient.iron), ['consumed 0.0 mg (incomplete)']);
  });

  testWidgets('AC-13.1 a day with no meals lists kcal and macros as not '
      'recorded', (tester) async {
    await openReview(tester, testServices());

    expect(find.text('Tue, 10 Mar 2026'), findsOneWidget);
    expect(listed(tester), ['Calories', 'Protein', 'Carbohydrates', 'Fat']);
    for (final nutrient in Nutrient.energyAndMacros) {
      expect(lines(tester, nutrient), ['consumed — (not recorded)']);
    }
  });

  testWidgets('AC-13.1 a micronutrient with a target is listed before anything '
      'of it is recorded, with nothing remaining worked out', (tester) async {
    final services = testServices();
    await services.targets.setNutritionTarget(
      Nutrient.vitaminD,
      15,
      effectiveFrom: '2026-03-01',
    );

    await openReview(tester, services);

    expect(listed(tester).last, 'Vitamin D');
    expect(lines(tester, Nutrient.vitaminD), [
      'consumed — (not recorded)',
      'target 15.0 µg',
    ]);
  });

  testWidgets('AC-13.2 1,650 of 2,000 kcal shows target, consumed and '
      '350 remaining', (tester) async {
    final services = testServices();
    await setKcal(services, 2000);
    await eat(services, {Nutrient.kcal: 1650});

    await openReview(tester, services);

    expect(lines(tester, Nutrient.kcal), [
      'consumed 1,650 kcal',
      'target 2,000 kcal',
      'remaining 350 kcal',
    ]);
  });

  testWidgets('AC-13.2 with 2,150 of 2,000 kcal it shows "exceeded by 150"', (
    tester,
  ) async {
    final services = testServices();
    await setKcal(services, 2000);
    await eat(services, {Nutrient.kcal: 2150});

    await openReview(tester, services);

    expect(lines(tester, Nutrient.kcal), [
      'consumed 2,150 kcal',
      'target 2,000 kcal',
      'exceeded by 150 kcal',
    ]);
  });

  testWidgets('AC-13.3 the hand-calculated test day', (tester) async {
    final services = testServices();
    await storeTestDay(services);

    await openReview(tester, services);

    expect(listed(tester), [
      'Calories',
      'Protein',
      'Carbohydrates',
      'Fat',
      'Fibre',
      'Calcium',
    ]);
    expect(lines(tester, Nutrient.kcal), [
      'consumed 897 kcal (incomplete)',
      'target 1,800 kcal',
      'remaining 903 kcal',
    ]);
    expect(lines(tester, Nutrient.protein), [
      'consumed 66.5 g (incomplete)',
      'target 120.0 g',
      'remaining 53.5 g',
    ]);
    expect(lines(tester, Nutrient.carbs), [
      'consumed 132.1 g',
      'target 250.0 g',
      'remaining 117.9 g',
    ]);
    expect(lines(tester, Nutrient.fat), ['consumed 13.2 g (incomplete)']);
    expect(lines(tester, Nutrient.fibre), ['consumed 13.4 g (incomplete)']);
    expect(lines(tester, Nutrient.calcium), ['consumed 240.0 mg (incomplete)']);
  });

  testWidgets('AC-13.4 the totals follow a meal that is added, changed and '
      'deleted', (tester) async {
    final services = testServices();
    await setKcal(services, 2000);
    await openReview(tester, services);
    expect(lines(tester, Nutrient.kcal), [
      'consumed — (not recorded)',
      'target 2,000 kcal',
    ]);

    final meal = await eat(services, {Nutrient.kcal: 500});
    await tester.pumpAndSettle();
    expect(lines(tester, Nutrient.kcal), [
      'consumed 500 kcal',
      'target 2,000 kcal',
      'remaining 1,500 kcal',
    ]);

    await services.meal.update(
      meal.meal.id,
      enteredTime: DateTime.utc(2026, 3, 10, 12),
      items: foods({Nutrient.kcal: 2100}),
    );
    await tester.pumpAndSettle();
    expect(lines(tester, Nutrient.kcal).last, 'exceeded by 100 kcal');

    await services.meal.delete(meal.meal.id);
    await tester.pumpAndSettle();
    expect(lines(tester, Nutrient.kcal), [
      'consumed — (not recorded)',
      'target 2,000 kcal',
    ]);
  });

  testWidgets('the review fits an iPhone 16 Pro with large text', (
    tester,
  ) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = testServices();
    await storeTestDay(services);

    // Anything that does not fit fails the test by itself.
    await openReview(tester, services);

    expect(find.text(Strings.nutritionReviewTitle), findsOneWidget);
    expect(listed(tester), hasLength(6));
  });
}
