import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/models/timeline_item.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_item_tile.dart';
import 'package:integrated_health_tracker/services/units_formatter.dart';
import 'package:integrated_health_tracker/services_scope.dart';

import '../../test_support/fixed_clock.dart';
import '../../test_support/test_app.dart';

void main() {
  /// Saves a water entry and returns its timeline item.
  Future<WaterItem> waterAt(
    DateTime wallTime,
    int amountMl, {
    FixedClock? clock,
  }) async {
    final services = testServices(clock: clock);
    return WaterItem(
      await services.water.save(enteredTime: wallTime, amountMl: amountMl),
    );
  }

  Future<void> showTile(
    WidgetTester tester,
    TimelineItem item, {
    Units units = const Units(),
  }) => tester.pumpWidget(
    MaterialApp(
      home: UnitsScope(
        units: units,
        child: Scaffold(body: TimelineItemTile(item)),
      ),
    ),
  );

  testWidgets('AC-01.4 a water item shows its type, local time and amount', (
    tester,
  ) async {
    await showTile(tester, await waterAt(DateTime.utc(2026, 3, 10, 8, 5), 250));

    expect(find.text('Water'), findsOneWidget);
    expect(find.text('08:05'), findsOneWidget);
    expect(find.text('250 ml'), findsOneWidget);
    expect(find.byIcon(Icons.water_drop_outlined), findsOneWidget);
  });

  testWidgets('AC-28.4 a water item is shown in the chosen unit', (
    tester,
  ) async {
    await showTile(
      tester,
      await waterAt(DateTime.utc(2026, 3, 10, 8, 5), 250),
      units: const Units(water: WaterUnit.flOz),
    );

    expect(find.text('8.5 fl oz'), findsOneWidget);
  });

  testWidgets(
    'AC-01.4 the time shown is the time entered, on a 24-hour clock',
    (tester) async {
      final clock = FixedClock();
      final item = await waterAt(
        DateTime.utc(2026, 3, 9, 21, 45),
        250,
        clock: clock,
      );
      clock.zone = TestZone.london;

      await showTile(tester, item);

      expect(find.text('21:45'), findsOneWidget);
    },
  );

  Future<InsulinItem> insulin(double units, {String? insulinType}) async =>
      InsulinItem(
        await testServices().insulin.save(
          enteredTime: DateTime.utc(2026, 3, 10, 12, 30),
          units: units,
          insulinType: insulinType,
        ),
      );

  Future<ExerciseItem> exercise(
    String activityType,
    int durationMin, {
    String? customName,
  }) async => ExerciseItem(
    await testServices().exercise.save(
      enteredTime: DateTime.utc(2026, 3, 10, 17, 15),
      activityType: activityType,
      durationMin: durationMin,
      customName: customName,
    ),
  );

  testWidgets('AC-01.4 AC-14.3 an insulin event shows its type, local time, '
      'units and insulin name', (tester) async {
    await showTile(tester, await insulin(4.5, insulinType: 'Test type A'));

    expect(find.text('Insulin'), findsOneWidget);
    expect(find.text('12:30'), findsOneWidget);
    expect(find.text('4.5 units · Test type A'), findsOneWidget);
    expect(find.byIcon(Icons.vaccines_outlined), findsOneWidget);
  });

  testWidgets('AC-14.3 an insulin event without a name shows its units only', (
    tester,
  ) async {
    await showTile(tester, await insulin(6));
    expect(find.text('6 units'), findsOneWidget);

    await showTile(tester, await insulin(1));
    expect(find.text('1 unit'), findsOneWidget);
  });

  testWidgets('AC-01.4 AC-15.3 an exercise session shows its type, start time '
      'and duration', (tester) async {
    await showTile(tester, await exercise('strength', 45));

    expect(find.text('Exercise'), findsOneWidget);
    expect(find.text('17:15'), findsOneWidget);
    expect(find.text('Gym/strength · 45 min'), findsOneWidget);
    expect(find.byIcon(Icons.fitness_center), findsOneWidget);
  });

  testWidgets('AC-15.3 a custom name is shown in place of the type', (
    tester,
  ) async {
    await showTile(
      tester,
      await exercise('other', 90, customName: 'Test activity'),
    );

    expect(find.text('Test activity · 1 h 30 min'), findsOneWidget);
    expect(find.textContaining('Other'), findsNothing);
  });

  Future<SleepItem> slept(DateTime start, DateTime end) async => SleepItem(
    await testServices().sleep.save(enteredStart: start, enteredEnd: end),
  );

  testWidgets('AC-01.4 a sleep shows its type, start, end, duration and wake '
      'time', (tester) async {
    await showTile(
      tester,
      await slept(
        DateTime.utc(2026, 3, 9, 23, 15),
        DateTime.utc(2026, 3, 10, 7, 4),
      ),
    );

    expect(find.text('Sleep'), findsOneWidget);
    expect(find.text('23:15 – 07:04 · 7 h 49 min'), findsOneWidget);
    // At its end.
    expect(find.text('07:04'), findsOneWidget);
    expect(find.byIcon(Icons.bedtime_outlined), findsOneWidget);
  });

  Future<WeightItem> weighed(double weightKg, [AppServices? services]) async =>
      WeightItem(
        await (services ?? testServices()).weight.save(
          enteredTime: DateTime.utc(2026, 3, 10, 7),
          weightKg: weightKg,
        ),
      );

  testWidgets('AC-01.4 AC-18.3 a weight shows its type, local time, value and '
      'unit', (tester) async {
    await showTile(tester, await weighed(80));

    expect(find.text('Weight'), findsOneWidget);
    expect(find.text('07:00'), findsOneWidget);
    expect(find.text('80.0 kg'), findsOneWidget);
    expect(find.byIcon(Icons.monitor_weight_outlined), findsOneWidget);
  });

  testWidgets('AC-18.3 a weight is shown with one decimal, a half going up', (
    tester,
  ) async {
    final services = testServices();
    for (final (stored, shown) in [
      (79.25, '79.3 kg'),
      (80.05, '80.1 kg'),
      (80.01, '80.0 kg'),
    ]) {
      await showTile(tester, await weighed(stored, services));
      expect(find.text(shown), findsOneWidget, reason: '$stored');
    }
  });

  Future<SupplementItem> supplement({double? amount, String? unit}) async =>
      SupplementItem(
        await testServices().supplement.save(
          enteredTime: DateTime.utc(2026, 3, 10, 8, 30),
          name: 'Test supplement',
          amount: amount,
          amountUnit: unit,
        ),
      );

  testWidgets('AC-01.4 AC-20.2 a supplement shows its type, local time, name '
      'and amount', (tester) async {
    await showTile(tester, await supplement(amount: 1, unit: 'capsule'));

    expect(find.text('Supplement'), findsOneWidget);
    expect(find.text('08:30'), findsOneWidget);
    expect(find.text('Test supplement · 1 capsule'), findsOneWidget);
    expect(find.byIcon(Icons.medication_outlined), findsOneWidget);
  });

  testWidgets('AC-20.2 a supplement shows as much of its amount as was '
      'given', (tester) async {
    for (final (amount, unit, shown) in [
      (null, null, 'Test supplement'),
      (1000.0, null, 'Test supplement · 1000'),
      (2.5, 'ml', 'Test supplement · 2.5 ml'),
      (null, 'spoon', 'Test supplement · spoon'),
    ]) {
      await showTile(tester, await supplement(amount: amount, unit: unit));
      expect(find.text(shown), findsOneWidget);
    }
  });

  testWidgets('AC-21.6 "tablet" and "capsule" are shown in the plural unless '
      'the amount is 1, and other units as typed', (tester) async {
    for (final (amount, unit, shown) in [
      (1.0, 'tablet', 'Test supplement · 1 tablet'),
      (2.0, 'tablet', 'Test supplement · 2 tablets'),
      (2.0, 'capsule', 'Test supplement · 2 capsules'),
      (0.5, 'capsule', 'Test supplement · 0.5 capsules'),
      (0.0, 'tablet', 'Test supplement · 0 tablets'),
      (2.0, 'Tablet', 'Test supplement · 2 Tablets'),
      (2.0, 'ml', 'Test supplement · 2 ml'),
      (2.0, 'softgel', 'Test supplement · 2 softgel'),
      (null, 'tablet', 'Test supplement · tablet'),
    ]) {
      await showTile(tester, await supplement(amount: amount, unit: unit));
      expect(find.text(shown), findsOneWidget, reason: '$amount $unit');
    }
  });

  FoodItem food([Map<Nutrient, double> nutrients = const {}]) => FoodItem(
    name: 'Test food',
    quantity: 1,
    quantityUnit: 'piece',
    nutrients: nutrients,
  );

  Future<MealTimelineItem> meal(
    List<FoodItem> items, {
    String? mealType,
    String? name,
  }) async => MealTimelineItem(
    await testServices().meal.save(
      enteredTime: DateTime.utc(2026, 3, 10, 7, 30),
      items: items,
      mealType: mealType,
      name: name,
    ),
  );

  /// The breakfast of the test day of DESIGN §17.4.
  List<FoodItem> breakfast() => [
    food({
      Nutrient.kcal: 228,
      Nutrient.protein: 8.0,
      Nutrient.carbs: 40.0,
      Nutrient.fat: 4.0,
    }),
    food({
      Nutrient.kcal: 92,
      Nutrient.protein: 6.6,
      Nutrient.carbs: 9.6,
      Nutrient.fat: 3.0,
    }),
  ];

  testWidgets('AC-01.4 AC-10.7 a meal shows its type, local time, name, total '
      'kcal and macros', (tester) async {
    await showTile(
      tester,
      await meal(breakfast(), mealType: 'breakfast', name: 'Porridge'),
    );

    expect(find.text('Meal'), findsOneWidget);
    expect(find.text('07:30'), findsOneWidget);
    expect(
      find.text(
        'Porridge · 320 kcal\nCarbs 49.6 g · Protein 14.6 g · Fat 7.0 g',
      ),
      findsOneWidget,
    );
    expect(find.byIcon(Icons.restaurant), findsOneWidget);
  });

  testWidgets('AC-10.7 a meal without a name shows its meal type, and one with '
      'neither only its figures', (tester) async {
    await showTile(tester, await meal(breakfast(), mealType: 'breakfast'));
    expect(find.textContaining('Breakfast · 320 kcal'), findsOneWidget);

    await showTile(tester, await meal(breakfast()));
    expect(
      find.text('320 kcal\nCarbs 49.6 g · Protein 14.6 g · Fat 7.0 g'),
      findsOneWidget,
    );
  });

  testWidgets('AC-10.6 AC-10.7 on the timeline, a total is marked incomplete, '
      'and one that was never recorded is a dash, not 0', (tester) async {
    await showTile(
      tester,
      await meal([
        food({Nutrient.kcal: 248, Nutrient.carbs: 0}),
        food({Nutrient.carbs: 6}),
      ], name: 'Lunch box'),
    );

    expect(
      find.text(
        'Lunch box · 248 kcal (incomplete)\n'
        'Carbs 6.0 g · Protein — · Fat —',
      ),
      findsOneWidget,
    );

    await showTile(tester, await meal([food()]));
    expect(find.text('— kcal\nCarbs — · Protein — · Fat —'), findsOneWidget);
  });

  testWidgets('AC-10.7 totals are rounded only when shown, a half going up', (
    tester,
  ) async {
    // Added as binary numbers, 1.3 + 0.95 falls just short of 2.25, and
    // 0.25 + 0.25 is exactly a half of a kilocalorie.
    await showTile(
      tester,
      await meal([
        food({Nutrient.kcal: 0.25, Nutrient.carbs: 1.3, Nutrient.fat: 0.04}),
        food({Nutrient.kcal: 0.25, Nutrient.carbs: 0.95, Nutrient.fat: 0.04}),
      ]),
    );

    expect(find.textContaining('1 kcal\nCarbs 2.3 g'), findsOneWidget);
    // Not 0.0, as rounding each item first would give.
    expect(find.textContaining('Fat 0.1 g'), findsOneWidget);
  });

  testWidgets('the longest meal name and large figures fit an iPhone 16 Pro '
      'with large text', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Anything that does not fit fails the test by itself.
    await showTile(
      tester,
      await meal([
        food({
          Nutrient.kcal: 5000,
          Nutrient.protein: 1000,
          Nutrient.carbs: 1000,
          Nutrient.fat: 1000,
        }),
        food(),
      ], name: 'n' * 100),
    );

    expect(find.byType(TimelineItemTile), findsOneWidget);
  });

  testWidgets('the longest names fit an iPhone 16 Pro with large text', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Anything that does not fit fails the test by itself.
    await showTile(
      tester,
      await exercise('cardio', 600, customName: 'n' * 100),
    );

    expect(find.byType(TimelineItemTile), findsOneWidget);
  });

  testWidgets('AC-16.5 a saved water entry appears on its day\'s timeline at '
      'its time with its amount', (tester) async {
    final services = testServices();
    await services.water.save(
      enteredTime: DateTime.utc(2026, 3, 10, 15, 30),
      amountMl: 1500,
    );

    await pumpApp(tester, services);

    expect(textsIn<TimelineItemTile>(tester), ['Water', '1,500 ml', '15:30']);
  });
}
