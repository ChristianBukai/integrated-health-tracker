import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/models/summary.dart';
import 'package:integrated_health_tracker/screens/summaries/period_header.dart';
import 'package:integrated_health_tracker/screens/summaries/summaries_screen.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../safety/forbidden_terms_test.dart' show forbiddenTermsIn;
import '../../test_support/fake_healthkit_adapter.dart';
import '../../test_support/fixtures.dart';
import '../../test_support/test_app.dart';

// All records are invented test values (DESIGN §17.4). The clock shows 18:00 on
// Tuesday 10 March 2026 in Bratislava.
void main() {
  Future<void> openTab(WidgetTester tester, AppServices services) async {
    await pumpApp(tester, services);
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(Strings.tabSummaries),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(SummariesScreen), findsOneWidget);
  }

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder inSummaries(Finder finder) =>
      find.descendant(of: find.byType(SummariesScreen), matching: finder);

  /// The value and coverage lines under one figure's title.
  List<String> lines(WidgetTester tester, String title) {
    final tile = tester.widget<ListTile>(
      inSummaries(find.widgetWithText(ListTile, title)),
    );
    return (tile.subtitle! as Text).data!.split('\n');
  }

  /// The titles of the figures, top to bottom.
  List<String> titles(WidgetTester tester) => [
    for (final tile in tester.widgetList<ListTile>(
      inSummaries(find.byType(ListTile)),
    ))
      (tile.title! as Text).data!,
  ];

  Finder tooltip(String message) => inSummaries(find.byTooltip(message));

  testWidgets('AC-22.1 it opens on the current week, and previous and next '
      'move one week', (tester) async {
    await openTab(tester, testServices());

    expect(inSummaries(find.text('9 – 15 Mar 2026')), findsOneWidget);

    await tap(tester, tooltip(Strings.nextWeek));
    expect(inSummaries(find.text('16 – 22 Mar 2026')), findsOneWidget);

    await tap(tester, tooltip(Strings.previousWeek));
    await tap(tester, tooltip(Strings.previousWeek));
    expect(inSummaries(find.text('2 – 8 Mar 2026')), findsOneWidget);

    await tap(tester, inSummaries(find.text(Strings.thisWeek)));
    expect(inSummaries(find.text('9 – 15 Mar 2026')), findsOneWidget);
  });

  testWidgets('AC-22.1 a week over two months is named with both', (
    tester,
  ) async {
    await openTab(tester, testServices());

    await tap(tester, tooltip(Strings.nextWeek));
    await tap(tester, tooltip(Strings.nextWeek));
    expect(inSummaries(find.text('23 – 29 Mar 2026')), findsOneWidget);
    await tap(tester, tooltip(Strings.nextWeek));
    expect(inSummaries(find.text('30 Mar – 5 Apr 2026')), findsOneWidget);
  });

  testWidgets('AC-22.1 Month shows calendar months, and previous and next '
      'move one month', (tester) async {
    await openTab(tester, testServices());

    await tap(tester, inSummaries(find.text(Strings.summaryMonth)));
    expect(inSummaries(find.text('March 2026')), findsOneWidget);

    await tap(tester, tooltip(Strings.previousMonth));
    expect(inSummaries(find.text('February 2026')), findsOneWidget);

    await tap(tester, tooltip(Strings.nextMonth));
    await tap(tester, tooltip(Strings.nextMonth));
    expect(inSummaries(find.text('April 2026')), findsOneWidget);

    await tap(tester, inSummaries(find.text(Strings.thisMonth)));
    expect(inSummaries(find.text('March 2026')), findsOneWidget);

    await tap(tester, inSummaries(find.text(Strings.summaryWeek)));
    expect(inSummaries(find.text('9 – 15 Mar 2026')), findsOneWidget);
  });

  testWidgets('AC-22.2 a period with data shows every figure', (tester) async {
    final services = testServices();
    await storeTestWeek(services);

    await openTab(tester, services);

    expect(titles(tester), [
      'Average daily calories',
      'Average daily protein',
      'Average daily carbohydrates',
      'Average daily fat',
      'Average daily water',
      'Exercise',
      'Average sleep',
      'Weight',
      'Supplements',
    ]);
  });

  testWidgets(
    'AC-22.3 water logged on 5 of 7 days is labelled "avg over 5 of 7 '
    'days"',
    (tester) async {
      final services = testServices();
      await storeTestWeek(services);

      await openTab(tester, services);

      expect(lines(tester, 'Average daily water'), [
        '1,446 ml',
        'avg over 5 of 7 days',
      ]);
    },
  );

  testWidgets('AC-22.4 the hand-calculated test week', (tester) async {
    final services = testServices();
    await storeTestWeek(services);

    await openTab(tester, services);

    expect(lines(tester, 'Average daily calories'), [
      '1,600 kcal',
      'avg over 3 of 7 days',
    ]);
    expect(lines(tester, 'Average daily protein'), [
      '85.7 g',
      'avg over 3 of 7 days',
    ]);
    expect(lines(tester, 'Average daily carbohydrates'), [
      '194.3 g',
      'avg over 3 of 7 days',
    ]);
    expect(lines(tester, 'Average daily fat'), [
      '48.0 g',
      'avg over 3 of 7 days',
    ]);
    expect(lines(tester, 'Average daily water'), [
      '1,446 ml',
      'avg over 5 of 7 days',
    ]);
    expect(lines(tester, 'Exercise'), ['3 sessions, 135 min']);
    expect(lines(tester, 'Average sleep'), [
      '7 h 49 min',
      'avg over 4 of 7 days',
    ]);
    expect(lines(tester, 'Weight'), ['first 80.0 kg · last 79.2 kg']);
    expect(lines(tester, 'Supplements'), ['4 records']);
  });

  testWidgets('AC-22.4 the month containing the test week adds the same '
      'records up over 31 days', (tester) async {
    final services = testServices();
    await storeTestWeek(services);

    await openTab(tester, services);
    await tap(tester, inSummaries(find.text(Strings.summaryMonth)));

    expect(lines(tester, 'Average daily calories'), [
      '1,600 kcal',
      'avg over 3 of 31 days',
    ]);
    expect(lines(tester, 'Exercise'), ['3 sessions, 135 min']);
  });

  testWidgets('AC-22.4 weight and water are shown in the chosen units', (
    tester,
  ) async {
    final services = testServices();
    await storeTestWeek(services);
    await services.settings.update(weightUnit: 'lb', waterUnit: 'fl_oz');

    await openTab(tester, services);

    // 80.0 kg and 79.2 kg; 1,446 ml.
    expect(lines(tester, 'Weight'), ['first 176.4 lb · last 174.6 lb']);
    expect(lines(tester, 'Average daily water').first, '48.9 fl oz');
  });

  testWidgets('AC-22.2 the water average is rounded once, for display, when '
      'shown in fl oz', (tester) async {
    final services = testServices();
    // 1,450 ml and 1,451 ml average 1,450.5 ml, which is 49.0476... fl oz,
    // shown as 49.0. Rounding to whole ml first would give 1,451 ml, 49.1 fl oz.
    for (final (day, amountMl) in [(9, 1450), (10, 1451)]) {
      await services.water.save(
        enteredTime: DateTime.utc(2026, 3, day, 9),
        amountMl: amountMl,
      );
    }
    await services.settings.update(waterUnit: 'fl_oz');

    await openTab(tester, services);

    expect(lines(tester, 'Average daily water'), [
      '49.0 fl oz',
      'avg over 2 of 7 days',
    ]);
  });

  group('glucose statistics', () {
    testWidgets('AC-23.1 a week with readings shows their count, average, '
        'lowest and highest value and days with readings', (tester) async {
      final services = testServices();
      await storeTestWeek(services);
      await storeTestGlucoseWeek(services);

      await openTab(tester, services);

      expect(lines(tester, 'Glucose'), [
        'Readings: 5',
        'Average: 122 mg/dL',
        'Lowest: 90 mg/dL',
        'Highest: 180 mg/dL',
        'Days with readings: 3 of 7',
      ]);
      // It comes after the figures of the other records.
      expect(titles(tester).last, 'Glucose');
    });

    testWidgets('AC-23.1 a month shows its own statistics', (tester) async {
      final services = testServices();
      await storeTestGlucoseWeek(services);

      await openTab(tester, services);
      await tap(tester, inSummaries(find.text(Strings.summaryMonth)));

      expect(lines(tester, 'Glucose'), [
        'Readings: 7',
        'Average: 136 mg/dL',
        'Lowest: 40 mg/dL',
        'Highest: 300 mg/dL',
        'Days with readings: 5 of 31',
      ]);
    });

    testWidgets('AC-23.1 without readings there is no glucose figure', (
      tester,
    ) async {
      final services = testServices();
      await storeTestWeek(services);

      await openTab(tester, services);

      expect(titles(tester), isNot(contains('Glucose')));
    });

    testWidgets('AC-23.1 a period with only readings is not empty', (
      tester,
    ) async {
      final services = testServices();
      await storeTestGlucoseWeek(services);

      await openTab(tester, services);

      expect(find.text(Strings.noRecordsInPeriod), findsNothing);
      expect(lines(tester, 'Glucose').first, 'Readings: 5');
      // The other figures say that nothing is recorded.
      expect(lines(tester, 'Average daily water'), [Strings.notRecorded]);
    });

    testWidgets('AC-23.2 the statistics use the glucose unit setting', (
      tester,
    ) async {
      final services = testServices();
      await storeTestGlucoseWeek(services);
      await services.settings.update(glucoseUnit: 'mmol_l');

      await openTab(tester, services);

      // 122, 90 and 180 mg/dL divided by 18.016.
      expect(lines(tester, 'Glucose'), [
        'Readings: 5',
        'Average: 6.8 mmol/L',
        'Lowest: 5.0 mmol/L',
        'Highest: 10.0 mmol/L',
        'Days with readings: 3 of 7',
      ]);
    });

    testWidgets('AC-23.2 the unit follows a change in Settings while the '
        'tab is open', (tester) async {
      final services = testServices();
      await storeTestGlucoseWeek(services);
      await openTab(tester, services);
      expect(lines(tester, 'Glucose')[1], 'Average: 122 mg/dL');

      await services.settings.update(glucoseUnit: 'mmol_l');
      await tester.pumpAndSettle();

      expect(lines(tester, 'Glucose')[1], 'Average: 6.8 mmol/L');
    });

    testWidgets('AC-23.3 the statistics are numbers only: no rating, '
        'classification or advice', (tester) async {
      final services = testServices();
      await storeTestWeek(services);
      await storeTestGlucoseWeek(services);

      await openTab(tester, services);

      final texts = textsIn<SummariesScreen>(tester);
      expect(texts.where((text) => text.contains('Readings')), isNotEmpty);
      // Every text on the screen, apart from the figures themselves, is one
      // of the labels of the statistics.
      final tile = tester.widget<ListTile>(
        inSummaries(find.widgetWithText(ListTile, 'Glucose')),
      );
      final shown = [
        (tile.title! as Text).data!,
        ...(tile.subtitle! as Text).data!.split('\n'),
      ];
      expect(shown, [
        'Glucose',
        'Readings: 5',
        'Average: 122 mg/dL',
        'Lowest: 90 mg/dL',
        'Highest: 180 mg/dL',
        'Days with readings: 3 of 7',
      ]);
      for (final text in texts) {
        expect(forbiddenTermsIn(text), isEmpty, reason: text);
      }
      // No colour is given to the figure.
      expect(
        tester
            .widgetList<Text>(
              find.descendant(
                of: find.widgetWithText(ListTile, 'Glucose'),
                matching: find.byType(Text),
              ),
            )
            .every((text) => text.style?.color == null),
        isTrue,
      );
    });

    testWidgets('AC-26.3 the statistics follow a new update', (tester) async {
      final services = testServices();
      await storeTestWeek(services);
      await openTab(tester, services);
      expect(titles(tester), isNot(contains('Glucose')));

      await services.glucose.importReadings([
        fakeSample('g-new', DateTime.utc(2026, 3, 10, 9), mgPerDl: 150),
      ]);
      await tester.pumpAndSettle();

      expect(lines(tester, 'Glucose').first, 'Readings: 1');
    });
  });

  testWidgets('AC-22.6 a period with no records says so', (tester) async {
    final services = testServices();
    await storeTestWeek(services);

    await openTab(tester, services);
    expect(find.text(Strings.noRecordsInPeriod), findsNothing);

    // The week before the test week has nothing.
    await tap(tester, tooltip(Strings.previousWeek));

    expect(find.text('No records in this period.'), findsOneWidget);
    expect(inSummaries(find.byType(ListTile)), findsNothing);
  });

  testWidgets('AC-22.6 a new installation shows the message in the current '
      'week and month', (tester) async {
    await openTab(tester, testServices());
    expect(find.text('No records in this period.'), findsOneWidget);

    await tap(tester, inSummaries(find.text(Strings.summaryMonth)));
    expect(find.text('No records in this period.'), findsOneWidget);
  });

  testWidgets('AC-26.3 the figures follow a record that is added, changed and '
      'deleted', (tester) async {
    final services = testServices();
    await openTab(tester, services);
    expect(find.text(Strings.noRecordsInPeriod), findsOneWidget);

    final water = await services.water.save(
      enteredTime: DateTime.utc(2026, 3, 10, 9),
      amountMl: 500,
    );
    await tester.pumpAndSettle();
    expect(lines(tester, 'Average daily water'), [
      '500 ml',
      'avg over 1 of 7 days',
    ]);

    await services.water.update(
      water.id,
      enteredTime: DateTime.utc(2026, 3, 10, 9),
      amountMl: 750,
    );
    await tester.pumpAndSettle();
    expect(lines(tester, 'Average daily water').first, '750 ml');

    await services.water.delete(water.id);
    await tester.pumpAndSettle();
    expect(find.text(Strings.noRecordsInPeriod), findsOneWidget);
  });

  testWidgets('the summaries fit an iPhone 16 Pro with large text', (
    tester,
  ) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = testServices();
    await storeTestWeek(services);

    // Anything that does not fit fails the test by itself.
    await openTab(tester, services);

    expect(inSummaries(find.text('9 – 15 Mar 2026')), findsOneWidget);
    expect(inSummaries(find.text(Strings.thisWeek)), findsOneWidget);
  });

  testWidgets('AC-22.1 the month navigation row does not overflow with large '
      'text, and still moves month by month', (tester) async {
    // 393 x 852 points at 3 pixels per point, text at about the largest iOS
    // size. The row alone: the test font is far wider than the iPhone's.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    var day = DateTime.utc(2026, 3, 10);

    // Anything that does not fit fails the test by itself.
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Column(
              children: [
                PeriodHeader(
                  period: SummaryPeriod.containing(SummaryKind.month, day),
                  today: () => DateTime.utc(2026, 3, 10),
                  onDaySelected: (selected) => setState(() => day = selected),
                ),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('March 2026'), findsOneWidget);

    // September is the longest month name.
    for (var month = 0; month < 6; month++) {
      await tap(tester, find.byTooltip(Strings.nextMonth));
    }
    expect(find.text('September 2026'), findsOneWidget);
    for (final control in [
      find.byTooltip(Strings.previousMonth),
      find.byTooltip(Strings.nextMonth),
      find.text(Strings.thisMonth),
    ]) {
      expect(control.hitTestable(), findsOneWidget);
      expect(tester.getRect(control).right, lessThanOrEqualTo(393));
    }

    await tap(tester, find.text(Strings.thisMonth));
    expect(find.text('March 2026'), findsOneWidget);
  });
}
