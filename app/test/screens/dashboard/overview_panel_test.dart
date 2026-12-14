import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/platform/healthkit_adapter.dart';
import 'package:integrated_health_tracker/screens/dashboard/nutrition_review_screen.dart';
import 'package:integrated_health_tracker/screens/dashboard/overview_panel.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_healthkit_adapter.dart';
import '../../test_support/fixed_clock.dart';
import '../../test_support/fixtures.dart';
import '../../test_support/test_app.dart';

// All foods and amounts are invented test values. The clock shows 18:00 on
// Tuesday 10 March 2026 in Bratislava.
void main() {
  /// The overview's texts: each measure's name, then its figures.
  List<String> overview(WidgetTester tester) => textsIn<OverviewPanel>(tester);

  /// The figures alone, in the order kcal, protein, carbs, fat, water.
  List<String> figures(WidgetTester tester) => [
    for (final (index, text) in overview(tester).indexed)
      if (index.isOdd) text,
  ];

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> eat(
    AppServices services,
    Map<Nutrient, double> nutrients, {
    int day = 10,
  }) => services.meal.save(
    enteredTime: DateTime.utc(2026, 3, day, 12),
    items: [
      FoodItem(
        name: 'Test food',
        quantity: 1,
        quantityUnit: 'piece',
        nutrients: nutrients,
      ),
    ],
  );

  Future<void> drink(AppServices services, int amountMl, {int day = 10}) =>
      services.water.save(
        enteredTime: DateTime.utc(2026, 3, day, 8),
        amountMl: amountMl,
      );

  Future<void> setTargets(AppServices services) => services.targets.setTargets(
    nutrition: {
      Nutrient.kcal: 2000,
      Nutrient.protein: 120,
      Nutrient.carbs: 250,
      Nutrient.fat: 70,
    },
    water: (dailyAmountMl: 2000),
    effectiveFrom: '2026-03-01',
  );

  testWidgets('AC-02.1 kcal and macros are shown as consumed / target', (
    tester,
  ) async {
    final services = testServices();
    await setTargets(services);
    await eat(services, {
      Nutrient.kcal: 1000,
      Nutrient.protein: 60,
      Nutrient.carbs: 100,
      Nutrient.fat: 20,
    });
    await eat(services, {
      Nutrient.kcal: 650,
      Nutrient.protein: 25.5,
      Nutrient.carbs: 80,
      Nutrient.fat: 15,
    });

    await pumpApp(tester, services);

    expect(overview(tester), [
      'Calories',
      '1,650 / 2,000 kcal',
      'Protein',
      '85.5 / 120.0 g',
      'Carbohydrates',
      '180.0 / 250.0 g',
      'Fat',
      '35.0 / 70.0 g',
      'Water',
      '0 / 2,000 ml',
      'No glucose data available',
    ]);
  });

  testWidgets('AC-02.2 the water total is shown against the water target', (
    tester,
  ) async {
    final services = testServices();
    await setTargets(services);
    await drink(services, 750);
    await drink(services, 500);
    // Another day's water does not count.
    await drink(services, 300, day: 9);

    await pumpApp(tester, services);

    expect(figures(tester).last, '1,250 / 2,000 ml');
  });

  testWidgets('AC-02.3 without a target a measure shows its total only', (
    tester,
  ) async {
    final services = testServices();
    await eat(services, {
      Nutrient.kcal: 1650,
      Nutrient.protein: 85,
      Nutrient.carbs: 180,
      Nutrient.fat: 35,
    });
    await drink(services, 1250);

    await pumpApp(tester, services);

    expect(figures(tester), [
      '1,650 kcal',
      '85.0 g',
      '180.0 g',
      '35.0 g',
      '1,250 ml',
    ]);
    expect(find.textContaining('/'), findsNothing);
  });

  testWidgets('AC-02.3 one measure can have a target and another none, and a '
      'cleared target is gone', (tester) async {
    final services = testServices();
    await setTargets(services);
    await services.targets.setNutritionTarget(
      Nutrient.kcal,
      null,
      effectiveFrom: '2026-03-10',
    );
    await eat(services, {Nutrient.kcal: 500, Nutrient.protein: 30});

    await pumpApp(tester, services);

    expect(figures(tester).take(2), ['500 kcal', '30.0 / 120.0 g']);
  });

  testWidgets('AC-02.3 what was not recorded is a dash, never 0', (
    tester,
  ) async {
    final services = testServices();
    await services.targets.setNutritionTarget(
      Nutrient.kcal,
      2000,
      effectiveFrom: '2026-03-01',
    );

    await pumpApp(tester, services);

    expect(figures(tester), ['— / 2,000 kcal', '— g', '— g', '— g', '0 ml']);
  });

  testWidgets('AC-02.1 the hand-calculated test day, with totals that are '
      'marked incomplete', (tester) async {
    final services = testServices();
    await storeTestDay(services);

    await pumpApp(tester, services);

    expect(figures(tester), [
      '897 / 1,800 kcal (incomplete)',
      '66.5 / 120.0 g (incomplete)',
      '132.1 / 250.0 g',
      '13.2 g (incomplete)',
      '1,080 / 2,000 ml',
    ]);
  });

  testWidgets('AC-02.1 another day is shown with the targets it had then', (
    tester,
  ) async {
    final services = testServices();
    await storeTestTargets(services);
    await eat(services, {Nutrient.kcal: 400}, day: 9);
    await pumpApp(tester, services);
    expect(figures(tester).first, '— / 1,800 kcal');

    await press(tester, find.byTooltip(Strings.previousDay));

    expect(figures(tester).first, '400 / 2,000 kcal');
  });

  testWidgets('AC-16.4 250 ml and 500 ml are 750 ml of a 2,000 ml target', (
    tester,
  ) async {
    final services = testServices();
    await setTargets(services);
    await drink(services, 250);
    await drink(services, 500);

    await pumpApp(tester, services);

    expect(figures(tester).last, '750 / 2,000 ml');
  });

  // All readings are invented. The clock stands at 17:00 UTC, which is 18:00
  // in Bratislava.
  group('the glucose line', () {
    GlucoseSample reading(int day, int hourUtc, int minute) => fakeSample(
      'r-$day-$hourUtc-$minute',
      DateTime.utc(2026, 3, day, hourUtc, minute),
    );

    testWidgets('AC-02.4 AC-07.1 says when glucose was last updated and when '
        'the newest reading was taken, and follows a new update', (
      tester,
    ) async {
      final clock = FixedClock(nowUtc: DateTime.utc(2026, 3, 10, 13, 5));
      final services = testServices(clock: clock);
      await services.glucose.importReadings([reading(10, 10, 2)]);
      await services.glucose.recordSuccess();

      await pumpApp(tester, services);

      expect(
        overview(tester).last,
        'Last updated 14:05 · newest reading 11:02',
      );

      clock.nowUtc = DateTime.utc(2026, 3, 10, 16, 30);
      await services.glucose.importReadings([reading(10, 15, 45)]);
      await services.glucose.recordSuccess();
      await tester.pumpAndSettle();

      expect(
        overview(tester).last,
        'Last updated 17:30 · newest reading 16:45',
      );
    });

    testWidgets('AC-02.4 a time from an earlier day is given with its date, on '
        'every day of the dashboard', (tester) async {
      final services = testServices(
        clock: FixedClock(nowUtc: DateTime.utc(2026, 3, 9, 20)),
      );
      await services.glucose.importReadings([reading(9, 19, 30)]);
      await services.glucose.recordSuccess();
      (services.clock as FixedClock).nowUtc = DateTime.utc(2026, 3, 10, 7);
      const line =
          'Last updated Mon, 9 Mar 2026, 21:00 · '
          'newest reading Mon, 9 Mar 2026, 20:30';

      await pumpApp(tester, services);
      expect(overview(tester).last, line);

      await press(tester, find.byTooltip(Strings.previousDay));
      expect(overview(tester).last, line);
    });

    testWidgets('AC-02.4 AC-07.6 without any glucose data it says so, also '
        'after an update that brought nothing', (tester) async {
      final services = testServices();
      await pumpApp(tester, services);
      expect(overview(tester).last, 'No glucose data available');

      await services.glucose.recordSuccess();
      await tester.pumpAndSettle();

      expect(overview(tester).last, 'No glucose data available');
    });

    testWidgets('AC-02.4 readings left by a first import that stopped are not '
        'called updated', (tester) async {
      final services = testServices();
      await services.glucose.importReadings([reading(10, 10, 2)]);
      await services.glucose.recordFailure('synthetic failure');

      await pumpApp(tester, services);

      expect(overview(tester).last, 'Newest reading 11:02');
    });
  });

  testWidgets('AC-02.6 figures over a target look like any other: numbers '
      'only, with no colour or word of their own', (tester) async {
    final services = testServices();
    await setTargets(services);
    await eat(services, {Nutrient.kcal: 2500, Nutrient.protein: 10});
    await drink(services, 3000);

    await pumpApp(tester, services);

    expect(overview(tester), [
      'Calories',
      '2,500 / 2,000 kcal',
      'Protein',
      '10.0 / 120.0 g',
      'Carbohydrates',
      '— / 250.0 g',
      'Fat',
      '— / 70.0 g',
      'Water',
      '3,000 / 2,000 ml',
      'No glucose data available',
    ]);
    Finder within(Type type) => find.descendant(
      of: find.byType(OverviewPanel),
      matching: find.byType(type),
    );
    for (final text in tester.widgetList<Text>(within(Text))) {
      expect(text.style, isNull);
    }
    // Only the arrow that says the panel can be opened.
    expect(tester.widget<Icon>(within(Icon)).icon, Icons.chevron_right);
    expect(within(LinearProgressIndicator), findsNothing);
  });

  testWidgets('AC-26.3 the figures follow records that are changed and '
      'deleted', (tester) async {
    final services = testServices();
    await setTargets(services);
    final meal = await services.meal.save(
      enteredTime: DateTime.utc(2026, 3, 10, 12),
      items: [
        const FoodItem(
          name: 'Test food',
          quantity: 1,
          quantityUnit: 'piece',
          nutrients: {Nutrient.kcal: 600},
        ),
      ],
    );
    final water = await services.water.save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      amountMl: 250,
    );
    await pumpApp(tester, services);
    expect(figures(tester).first, '600 / 2,000 kcal');
    expect(figures(tester).last, '250 / 2,000 ml');

    await services.meal.update(
      meal.meal.id,
      enteredTime: DateTime.utc(2026, 3, 10, 12),
      items: [
        const FoodItem(
          name: 'Test food',
          quantity: 1,
          quantityUnit: 'piece',
          nutrients: {Nutrient.kcal: 450},
        ),
      ],
    );
    await services.water.update(
      water.id,
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      amountMl: 400,
    );
    await tester.pumpAndSettle();
    expect(figures(tester).first, '450 / 2,000 kcal');
    expect(figures(tester).last, '400 / 2,000 ml');

    await services.meal.delete(meal.meal.id);
    await services.water.delete(water.id);
    await tester.pumpAndSettle();
    expect(figures(tester).first, '— / 2,000 kcal');
    expect(figures(tester).last, '0 / 2,000 ml');
  });

  testWidgets('AC-02.5 a target that is set while the app is open is shown', (
    tester,
  ) async {
    final services = testServices();
    await pumpApp(tester, services);
    expect(figures(tester).last, '0 ml');

    await services.targets.setWaterTarget(1500, effectiveFrom: '2026-03-10');
    await tester.pumpAndSettle();

    expect(figures(tester).last, '0 / 1,500 ml');
  });

  testWidgets('AC-13.1 tapping the overview opens the nutrition review of the '
      'day shown', (tester) async {
    await pumpApp(tester, testServices());
    await press(tester, find.byTooltip(Strings.previousDay));

    await press(tester, find.byType(OverviewPanel));

    expect(
      tester
          .widget<NutritionReviewScreen>(find.byType(NutritionReviewScreen))
          .day,
      DateTime.utc(2026, 3, 9),
    );
    expect(find.text('Mon, 9 Mar 2026'), findsOneWidget);
  });

  testWidgets('the overview is read as one button', (tester) async {
    final handle = tester.ensureSemantics();
    final services = testServices();
    await drink(services, 250);
    await pumpApp(tester, services);

    expect(
      tester.getSemantics(find.byType(InkWell).first),
      isSemantics(isButton: true, hasTapAction: true),
    );
    handle.dispose();
  });

  testWidgets('the dashboard with a full overview fits an iPhone 16 Pro with '
      'large text', (tester) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = testServices();
    await storeTestDay(services);

    // Anything that does not fit fails the test by itself.
    await pumpApp(tester, services);

    expect(figures(tester).first, '897 / 1,800 kcal (incomplete)');
    // The timeline can be scrolled to, below the overview.
    await tester.scrollUntilVisible(
      find.text('330 ml'),
      200,
      scrollable: find.descendant(
        of: find.byType(CustomScrollView),
        matching: find.byType(Scrollable),
      ),
    );
    expect(find.text('330 ml'), findsOneWidget);
  });
}
