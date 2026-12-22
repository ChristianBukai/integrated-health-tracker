import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_filter.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_item_tile.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_list.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/test_app.dart';

// All records are invented. The clock shows 18:00 on Tuesday 10 March 2026 in
// Bratislava.
void main() {
  /// Today has two water entries and one insulin record.
  Future<AppServices> aDay() async {
    final services = testServices();
    await turnOffDailyChecks(services);
    await services.water.save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      amountMl: 250,
    );
    await services.insulin.save(
      enteredTime: DateTime.utc(2026, 3, 10, 9),
      units: 4,
      insulinType: 'Test insulin',
    );
    await services.water.save(
      enteredTime: DateTime.utc(2026, 3, 10, 10),
      amountMl: 500,
    );
    return services;
  }

  Future<List<WaterIntake>> storedWater(AppServices services) =>
      services.database.select(services.database.waterIntakes).get();

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// The button that opens the filter, before anything is hidden.
  final filterButton = find.byTooltip(Strings.filter);
  final indicator = find.text(Strings.filterOn);

  Future<void> openFilter(WidgetTester tester) async {
    await tester.tap(indicator.evaluate().isEmpty ? filterButton : indicator);
    await tester.pumpAndSettle();
    expect(find.byType(TimelineFilterSheet), findsOneWidget);
  }

  Finder switchOf(String type) => find.widgetWithText(SwitchListTile, type);

  Future<void> closeSheet(WidgetTester tester) async {
    // A tap on the dimmed screen above the sheet.
    await tester.tapAt(const Offset(20, 20));
    await tester.pumpAndSettle();
    expect(find.byType(TimelineFilterSheet), findsNothing);
  }

  /// What the timeline lists, top to bottom: each item's type and time.
  List<String> listed(WidgetTester tester) => [
    for (final tile in tester.widgetList<TimelineItemTile>(
      find.byType(TimelineItemTile),
    ))
      '${tile.item.type.name} ${Strings.timeOfDay(tile.item.time)}',
  ];

  const all = ['water 08:00', 'insulin 09:00', 'water 10:00'];

  testWidgets('AC-04.1 hiding a type takes its records off the timeline and '
      'leaves all others', (tester) async {
    await pumpApp(tester, await aDay());
    expect(listed(tester), all);

    await openFilter(tester);
    // Every record type has its switch, and all start on.
    for (final type in [
      Strings.typeMeal,
      Strings.typeInsulin,
      Strings.typeExercise,
      Strings.typeWater,
      Strings.typeSleep,
      Strings.typeWeight,
      Strings.typeSupplement,
    ]) {
      expect(tester.widget<SwitchListTile>(switchOf(type)).value, isTrue);
    }
    await tap(tester, switchOf(Strings.typeWater));
    expect(
      tester.widget<SwitchListTile>(switchOf(Strings.typeWater)).value,
      isFalse,
    );
    await closeSheet(tester);

    expect(listed(tester), ['insulin 09:00']);
  });

  testWidgets('AC-04.2 showing a type again brings its records back '
      'unchanged', (tester) async {
    final services = await aDay();
    await pumpApp(tester, services);
    final before = await storedWater(services);

    await openFilter(tester);
    await tap(tester, switchOf(Strings.typeWater));
    // Hiding deletes nothing.
    expect(await storedWater(services), before);
    await tap(tester, switchOf(Strings.typeWater));
    await closeSheet(tester);

    expect(listed(tester), all);
    expect(await storedWater(services), before);
    expect(indicator, findsNothing);
  });

  testWidgets('AC-04.2 "Show all" brings every hidden type back', (
    tester,
  ) async {
    await pumpApp(tester, await aDay());
    await openFilter(tester);
    await tap(tester, switchOf(Strings.typeWater));
    await tap(tester, switchOf(Strings.typeInsulin));

    await tap(tester, find.widgetWithText(TextButton, Strings.showAll));
    await closeSheet(tester);

    expect(listed(tester), all);
    expect(indicator, findsNothing);
  });

  testWidgets('AC-04.3 "Filter on" is shown while at least one type is '
      'hidden, also above a scrolled timeline, and opens the filter', (
    tester,
  ) async {
    final services = await aDay();
    for (var hour = 11; hour < 18; hour++) {
      await services.water.save(
        enteredTime: DateTime.utc(2026, 3, 10, hour),
        amountMl: 250,
      );
    }
    await pumpApp(tester, services);
    expect(indicator, findsNothing);

    await openFilter(tester);
    await tap(tester, switchOf(Strings.typeSleep));
    await closeSheet(tester);
    // Also when the hidden type has no records today.
    expect(indicator.hitTestable(), findsOneWidget);

    await tester.drag(find.byType(CustomScrollView), const Offset(0, -600));
    await tester.pumpAndSettle();
    expect(indicator.hitTestable(), findsOneWidget);

    await openFilter(tester);
    await tap(tester, switchOf(Strings.typeSleep));
    await closeSheet(tester);
    expect(indicator, findsNothing);
  });

  testWidgets('AC-04.1 a day with nothing logged offers no filter', (
    tester,
  ) async {
    await pumpApp(tester, testServices());

    expect(find.text(Strings.nothingLogged), findsOneWidget);
    expect(filterButton, findsNothing);
    expect(indicator, findsNothing);
  });

  testWidgets('AC-04.3 the filter stays on for another day, also one with '
      'nothing logged', (tester) async {
    await pumpApp(tester, await aDay());
    await openFilter(tester);
    await tap(tester, switchOf(Strings.typeWater));
    await closeSheet(tester);

    await tap(tester, find.byTooltip(Strings.previousDay));
    expect(find.text(Strings.nothingLogged), findsOneWidget);
    expect(find.text(Strings.allHidden), findsNothing);
    expect(indicator, findsOneWidget);

    await tap(tester, find.byTooltip(Strings.nextDay));
    expect(listed(tester), ['insulin 09:00']);
  });

  testWidgets('AC-04.1 AC-04.2 with every record of a day hidden it says so, '
      'not "Nothing logged"', (tester) async {
    await pumpApp(tester, await aDay());
    await openFilter(tester);
    await tap(tester, switchOf(Strings.typeWater));
    await tap(tester, switchOf(Strings.typeInsulin));
    await closeSheet(tester);

    expect(listed(tester), isEmpty);
    expect(find.byType(TimelineList), findsNothing);
    expect(find.text(Strings.allHidden), findsOneWidget);
    expect(find.text(Strings.nothingLogged), findsNothing);

    await tap(tester, find.widgetWithText(OutlinedButton, Strings.showAll));
    expect(listed(tester), all);
  });

  testWidgets('AC-04.1 a record added of a hidden type stays hidden, and the '
      'indicator says why', (tester) async {
    final services = await aDay();
    await pumpApp(tester, services);
    await openFilter(tester);
    await tap(tester, switchOf(Strings.typeWater));
    await closeSheet(tester);

    await services.water.save(
      enteredTime: DateTime.utc(2026, 3, 10, 11),
      amountMl: 250,
    );
    await tester.pumpAndSettle();

    expect(listed(tester), ['insulin 09:00']);
    expect(indicator, findsOneWidget);
  });

  testWidgets('AC-04.3 the indicator and the filter fit an iPhone 16 Pro with '
      'large text', (tester) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // Anything that does not fit fails the test by itself.
    await pumpApp(tester, await aDay());

    await openFilter(tester);
    await tap(tester, switchOf(Strings.typeWater));
    await tester.scrollUntilVisible(
      switchOf(Strings.typeSupplement),
      100,
      scrollable: find.descendant(
        of: find.byType(TimelineFilterSheet),
        matching: find.byType(Scrollable),
      ),
    );
    await closeSheet(tester);

    expect(indicator.hitTestable(), findsOneWidget);
  });
}
