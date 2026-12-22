import 'dart:io';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/models/summary.dart';
import 'package:integrated_health_tracker/platform/healthkit_adapter.dart';
import 'package:integrated_health_tracker/screens/dashboard/dashboard_screen.dart';
import 'package:integrated_health_tracker/screens/glucose/glucose_day_chart.dart';
import 'package:integrated_health_tracker/screens/glucose/glucose_range_chart.dart';
import 'package:integrated_health_tracker/screens/glucose/glucose_screen.dart';
import 'package:integrated_health_tracker/services/units_formatter.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_healthkit_adapter.dart';
import '../../test_support/test_app.dart';

// All readings are invented. The clock shows 18:00 on Tuesday 10 March 2026 in
// Bratislava, which is UTC+1.
void main() {
  // The test font is as wide in bold as otherwise, so the tests with Bold Text
  // use the Roboto that comes with the Flutter SDK, where bold is wider.
  const realFont = 'RobotoFromSdk';
  setUpAll(() async {
    // The names are capitalised in some copies of the SDK and not in others,
    // and Linux tells the two apart, so the folder is searched ignoring case.
    final folder = Directory(
      '${Platform.environment['FLUTTER_ROOT']}'
      '/bin/cache/artifacts/material_fonts',
    );
    final files = folder.existsSync()
        ? folder.listSync().whereType<File>().toList()
        : <File>[];
    final loader = FontLoader(realFont);
    for (final name in ['roboto-regular.ttf', 'roboto-bold.ttf']) {
      final file = files.firstWhere(
        (file) => file.uri.pathSegments.last.toLowerCase() == name,
        orElse: () => throw StateError(
          'The Bold Text tests need $name from the Flutter SDK, and it is not '
          'in ${folder.path}. "flutter precache" downloads it.',
        ),
      );
      loader.addFont(
        Future.value(ByteData.sublistView(file.readAsBytesSync())),
      );
    }
    await loader.load();
  });

  /// A reading at [hour]:[minute] on a clock in Bratislava in winter.
  GlucoseSample at(
    int day,
    int hour, [
    int minute = 0,
    double mgPerDl = 100,
    int month = 3,
  ]) => fakeSample(
    '$month-$day-$hour-$minute',
    DateTime.utc(2026, month, day, hour - 1, minute),
    mgPerDl: mgPerDl,
  );

  Future<AppServices> withReadings(List<GlucoseSample> readings) async {
    final services = testServices();
    await turnOffDailyChecks(services);
    await services.glucose.importReadings(readings);
    return services;
  }

  Finder onTab(Finder finder) =>
      find.descendant(of: find.byType(GlucoseScreen), matching: finder);

  Future<void> tap(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> goTo(WidgetTester tester, String tab) => tap(
    tester,
    find.descendant(of: find.byType(NavigationBar), matching: find.text(tab)),
  );

  Future<void> choose(WidgetTester tester, String span) =>
      tap(tester, onTab(find.text(span)));

  Future<void> openTab(
    WidgetTester tester,
    AppServices services, [
    String span = Strings.summaryWeek,
  ]) async {
    await pumpApp(tester, services);
    await goTo(tester, Strings.tabGlucose);
    await choose(tester, span);
  }

  final chartFinder = onTab(find.byType(LineChart));

  LineChartData chart(WidgetTester tester) =>
      tester.widget<LineChart>(chartFinder).data;

  /// The hours, counted from the start of the period, of each piece of line.
  List<List<double>> drawn(WidgetTester tester) => [
    for (final bar in chart(tester).lineBarsData)
      [for (final spot in bar.spots) spot.x],
  ];

  List<String> axisTexts(WidgetTester tester) => [
    for (final text in tester.widgetList<Text>(
      find.descendant(of: chartFinder, matching: find.byType(Text)),
    ))
      text.data!,
  ];

  /// The strip over the graph that stands for [day] of March 2026.
  Finder dayStrip(int day, [int month = 3]) => find.descendant(
    of: find.byType(GlucoseRangeChart),
    matching: find.byKey(ValueKey(DateTime.utc(2026, month, day))),
  );

  void expectDashboardOn(WidgetTester tester, String day) {
    expect(
      tester.widget<NavigationBar>(find.byType(NavigationBar)).selectedIndex,
      0,
    );
    expect(
      find.descendant(
        of: find.byType(DashboardScreen),
        matching: find.text(day),
      ),
      findsOneWidget,
    );
  }

  testWidgets('AC-09.1 Week shows the week\'s readings, one averaged point per '
      'hour, and no other week\'s', (tester) async {
    final services = await withReadings([
      at(8, 23, 55),
      at(9, 0, 0, 90),
      at(9, 0, 5, 110),
      at(10, 8),
      at(15, 23),
      at(16, 0),
    ]);

    await openTab(tester, services);

    expect(onTab(find.text('9 – 15 Mar 2026')), findsOneWidget);
    expect(chart(tester).minX, 0);
    expect(chart(tester).maxX, 7 * 24);
    expect(drawn(tester), [
      [0.5],
      [32.5],
      [167.5],
    ]);
    expect(chart(tester).lineBarsData.first.spots.single.y, 100);
    expect(onTab(find.text('Glucose (mg/dL)')), findsOneWidget);
    expect(onTab(find.text(Strings.importedFromAppleHealth)), findsOneWidget);
    expect(onTab(find.text(Strings.rangeGraphNote)), findsOneWidget);
    // Every day of the week is named under the graph.
    expect(
      axisTexts(tester),
      containsAll([
        'Mon\n9',
        'Tue\n10',
        'Wed\n11',
        'Thu\n12',
        'Fri\n13',
        'Sat\n14',
        'Sun\n15',
      ]),
    );
    // Readings alone: no bands, no levels, one colour (AC-08.5).
    expect(chart(tester).rangeAnnotations.horizontalRangeAnnotations, isEmpty);
    expect(chart(tester).extraLinesData.horizontalLines, isEmpty);
    expect({
      for (final bar in chart(tester).lineBarsData) bar.color,
    }, hasLength(1));
  });

  testWidgets('AC-09.1 previous, next and This week move between weeks', (
    tester,
  ) async {
    final services = await withReadings([at(3, 8), at(10, 8), at(10, 9)]);
    await openTab(tester, services);
    expect(drawn(tester).expand((hours) => hours), [32.5, 33.5]);

    await tap(tester, onTab(find.byTooltip(Strings.previousWeek)));
    expect(onTab(find.text('2 – 8 Mar 2026')), findsOneWidget);
    expect(drawn(tester), [
      [32.5],
    ]);

    await tap(tester, onTab(find.byTooltip(Strings.nextWeek)));
    await tap(tester, onTab(find.byTooltip(Strings.nextWeek)));
    expect(onTab(find.text('16 – 22 Mar 2026')), findsOneWidget);
    expect(chartFinder, findsNothing);
    expect(onTab(find.text(Strings.noReadingsThisPeriod)), findsOneWidget);

    await tap(tester, onTab(find.text(Strings.thisWeek)));
    expect(onTab(find.text('9 – 15 Mar 2026')), findsOneWidget);
    expect(drawn(tester).expand((hours) => hours), [32.5, 33.5]);
  });

  testWidgets('AC-09.1 Month shows the calendar month, and moves month by '
      'month', (tester) async {
    final services = await withReadings([
      at(28, 8, 0, 100, 2),
      at(1, 0),
      // Summer time by then: 11:00 UTC is 13:00 on the clock.
      at(31, 12),
    ]);

    await openTab(tester, services, Strings.summaryMonth);

    expect(onTab(find.text('March 2026')), findsOneWidget);
    expect(chart(tester).maxX, 31 * 24);
    expect(drawn(tester), [
      [0.5],
      [30 * 24 + 13.5],
    ]);
    expect(axisTexts(tester), containsAll(['1', '8', '15', '22', '29']));

    await tap(tester, onTab(find.byTooltip(Strings.previousMonth)));
    expect(onTab(find.text('February 2026')), findsOneWidget);
    expect(chart(tester).maxX, 28 * 24);
    expect(drawn(tester), [
      [27 * 24 + 8.5],
    ]);
  });

  testWidgets('AC-09.1 Day brings the day graph back', (tester) async {
    final services = await withReadings([at(10, 8)]);
    await openTab(tester, services);

    await choose(tester, Strings.graphDay);

    expect(onTab(find.byType(GlucoseRangeChart)), findsNothing);
    expect(onTab(find.byType(GlucoseDayChart)), findsOneWidget);
    expect(onTab(find.text('Tue, 10 Mar 2026')), findsOneWidget);
  });

  testWidgets('AC-09.1 the graph follows the chosen unit and new readings', (
    tester,
  ) async {
    final services = await withReadings([at(10, 8, 0, 90.08)]);
    await services.settings.update(glucoseUnit: 'mmol_l');
    await openTab(tester, services);

    expect(onTab(find.text('Glucose (mmol/L)')), findsOneWidget);
    expect(
      chart(tester).lineBarsData.single.spots.single.y,
      closeTo(5.0, 0.000001),
    );

    await services.glucose.importReadings([at(11, 8)]);
    await tester.pumpAndSettle();

    expect(drawn(tester), hasLength(2));
  });

  testWidgets('AC-09.2 days without readings are empty on the graph, between '
      'lines that mark the days', (tester) async {
    final services = await withReadings([at(9, 23, 55), at(12, 0)]);

    await openTab(tester, services);

    // Nothing on Tuesday or Wednesday, and no line across them.
    expect(drawn(tester), [
      [23.5],
      [72.5],
    ]);
    expect(
      [for (final line in chart(tester).extraLinesData.verticalLines) line.x],
      [24, 48, 72, 96, 120, 144],
    );
    // A lone point has no line, so it is drawn as a dot.
    expect(chart(tester).lineBarsData.every((bar) => bar.dotData.show), isTrue);
  });

  testWidgets('AC-09.2 VoiceOver reads each day with its number of readings', (
    tester,
  ) async {
    final semantics = tester.ensureSemantics();
    final services = await withReadings([at(9, 8), at(9, 9)]);

    await openTab(tester, services);

    expect(
      find.bySemanticsLabel('Mon, 9 Mar 2026. Readings: 2'),
      findsOneWidget,
    );
    expect(
      find.bySemanticsLabel('Tue, 10 Mar 2026. Readings: 0'),
      findsOneWidget,
    );
    semantics.dispose();
  });

  testWidgets('AC-09.3 tapping a day on the week graph opens the dashboard on '
      'that day', (tester) async {
    final services = await withReadings([at(9, 8), at(12, 8)]);
    await openTab(tester, services);

    // Where the graph itself has midday of Thursday the 12th.
    final rect = tester.getRect(chartFinder);
    const left = GlucoseDayChart.valueAxisWidth;
    await tester.tapAt(
      Offset(rect.left + left + (rect.width - left) * 3.5 / 7, rect.center.dy),
    );
    await tester.pumpAndSettle();

    expectDashboardOn(tester, 'Thu, 12 Mar 2026');
    expect(
      find.descendant(
        of: find.byType(DashboardScreen),
        matching: find.byType(LineChart),
      ),
      findsOneWidget,
    );
  });

  testWidgets('AC-09.3 a day without readings can be opened too, and the same '
      'day again after the dashboard has moved on', (tester) async {
    final services = await withReadings([at(9, 8)]);
    await openTab(tester, services);

    await tap(tester, dayStrip(11));
    expectDashboardOn(tester, 'Wed, 11 Mar 2026');

    await tap(
      tester,
      find.descendant(
        of: find.byType(DashboardScreen),
        matching: find.byTooltip(Strings.previousDay),
      ),
    );
    await goTo(tester, Strings.tabGlucose);
    // The graph is where it was left.
    expect(onTab(find.text('9 – 15 Mar 2026')), findsOneWidget);
    await tap(tester, dayStrip(11));

    expectDashboardOn(tester, 'Wed, 11 Mar 2026');
  });

  testWidgets('AC-09.3 tapping a day on the month graph opens it, also the '
      'last one', (tester) async {
    final services = await withReadings([at(10, 8)]);
    await openTab(tester, services, Strings.summaryMonth);

    await tap(tester, dayStrip(31));

    expectDashboardOn(tester, 'Tue, 31 Mar 2026');
  });

  testWidgets('without any data the week graph is left out and the tab says '
      'so', (tester) async {
    await openTab(tester, testServices());

    expect(chartFinder, findsNothing);
    expect(onTab(find.text(Strings.noGlucoseData)), findsOneWidget);
    expect(onTab(find.text(Strings.noReadingsThisPeriod)), findsNothing);
  });

  /// The graph alone, as wide as on an iPhone 16 Pro and inside the Glucose
  /// tab's padding, at about the largest iOS text size: 3.1 times the normal
  /// one. (The test font is far wider than the iPhone's, so the rest of the
  /// app is left out.) [boldText] is the iOS setting of that name.
  Future<void> pumpLargeGraph(
    WidgetTester tester,
    SummaryKind kind,
    GlucoseUnit unit, {
    bool boldText = false,
  }) async {
    if (boldText) {
      tester.platformDispatcher.accessibilityFeaturesTestValue =
          const FakeAccessibilityFeatures(boldText: true);
      addTearDown(
        tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
      );
    }
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 3.1;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    // Far apart, for an axis with many steps.
    final services = await withReadings([
      at(9, 8, 0, 45),
      at(10, 8, 0, 390),
      at(15, 8, 0, 200),
    ]);
    final readings = await services.database
        .select(services.database.glucoseReadings)
        .get();

    await tester.pumpWidget(
      MaterialApp(
        theme: boldText ? ThemeData(fontFamily: realFont) : null,
        home: UnitsScope(
          units: Units(glucose: unit),
          child: Scaffold(
            body: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: GlucoseRangeChart(
                period: SummaryPeriod.containing(
                  kind,
                  DateTime.utc(2026, 3, 10),
                ),
                readings: readings,
                onOpenDay: (_) {},
              ),
            ),
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  for (final (kind, unit, boldText) in [
    for (final kind in SummaryKind.values)
      for (final unit in GlucoseUnit.values)
        for (final boldText in [false, true]) (kind, unit, boldText),
  ]) {
    testWidgets('AC-09.1 the day and value labels of the ${kind.name} graph in '
        '${unit.label} do not run into each other at the largest text size'
        '${boldText ? ' with Bold Text on' : ''}', (tester) async {
      await pumpLargeGraph(tester, kind, unit, boldText: boldText);

      final chartOnly = find.byType(LineChart);
      final labels = find.descendant(
        of: chartOnly,
        matching: find.byType(Text),
      );
      final rects = <String, Rect>{
        for (var i = 0; i < labels.evaluate().length; i++)
          '${tester.widget<Text>(labels.at(i)).data} (#$i)': tester.getRect(
            labels.at(i),
          ),
      };
      // No number is broken in the middle: each label is on one line.
      for (var i = 0; i < labels.evaluate().length; i++) {
        final paragraph = tester.renderObject<RenderParagraph>(
          find.descendant(of: labels.at(i), matching: find.byType(RichText)),
        );
        final text = paragraph.text.toPlainText();
        final lineTops = paragraph
            .getBoxesForSelection(
              TextSelection(baseOffset: 0, extentOffset: text.length),
            )
            .map((box) => box.top)
            .toSet();
        expect(lineTops, hasLength(1), reason: text);
      }
      for (final first in rects.entries) {
        // On the screen.
        expect(first.value.left, greaterThanOrEqualTo(0), reason: first.key);
        expect(first.value.right, lessThanOrEqualTo(393), reason: first.key);
        for (final second in rects.entries) {
          if (first.key == second.key) continue;
          expect(
            first.value.overlaps(second.value),
            isFalse,
            reason: '${first.key} and ${second.key}',
          );
        }
      }
      // Thinned out, not gone: several of each are left. The values are
      // left of the plot, the days below it.
      final plotLeft = tester
          .getRect(
            find.byKey(
              ValueKey(
                SummaryPeriod.containing(
                  kind,
                  DateTime.utc(2026, 3, 10),
                ).firstDay,
              ),
            ),
          )
          .left;
      final values = rects.values.where((rect) => rect.right < plotLeft);
      expect(values.length, greaterThanOrEqualTo(2));
      expect(rects.length - values.length, greaterThanOrEqualTo(2));
      // The heading stays clear of the top value.
      final heading = tester.getRect(
        find.text(Strings.importedFromAppleHealth),
      );
      for (final rect in rects.values) {
        expect(rect.overlaps(heading), isFalse);
      }
    });
  }

  for (final span in [Strings.summaryWeek, Strings.summaryMonth]) {
    testWidgets('the $span graph fits an iPhone 16 Pro with large text', (
      tester,
    ) async {
      // 393 x 852 points at 3 pixels per point, text twice the normal size.
      tester.view.physicalSize = const Size(1179, 2556);
      tester.view.devicePixelRatio = 3;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      final services = await withReadings([at(10, 8), at(10, 9)]);

      // Anything that does not fit fails the test by itself.
      await openTab(tester, services, span);
      await tester.ensureVisible(find.text(Strings.rangeGraphNote));
      await tester.pumpAndSettle();

      expect(chartFinder, findsOneWidget);
      // Day numbers alone, so that they do not run into each other.
      expect(axisTexts(tester).where((text) => text.contains('\n')), isEmpty);
    });
  }
}
