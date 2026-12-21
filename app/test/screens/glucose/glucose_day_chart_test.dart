import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/platform/healthkit_adapter.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_list.dart';
import 'package:integrated_health_tracker/screens/entry_detail/entry_detail_screen.dart';
import 'package:integrated_health_tracker/screens/glucose/glucose_day_chart.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_healthkit_adapter.dart';
import '../../test_support/test_app.dart';

// All readings are invented. The clock shows 18:00 on Tuesday 10 March 2026 in
// Bratislava, which is UTC+1.
void main() {
  /// A reading at [hour]:[minute] on 10 March on a clock in Bratislava.
  GlucoseSample at(
    int hour,
    int minute, {
    double mgPerDl = 100,
    int day = 10,
  }) => fakeSample(
    '$day-$hour-$minute',
    DateTime.utc(2026, 3, day, hour - 1, minute),
    mgPerDl: mgPerDl,
  );

  Future<AppServices> withReadings(List<GlucoseSample> readings) async {
    final services = testServices();
    await turnOffDailyChecks(services);
    await services.glucose.importReadings(readings);
    return services;
  }

  LineChartData chart(WidgetTester tester) =>
      tester.widget<LineChart>(find.byType(LineChart)).data;

  /// The texts written along the axes.
  List<String> axisTexts(WidgetTester tester) => [
    for (final text in tester.widgetList<Text>(
      find.descendant(of: find.byType(LineChart), matching: find.byType(Text)),
    ))
      text.data!,
  ];

  /// Where on the screen the graph has the time [hour]:[minute].
  Offset positionOf(WidgetTester tester, int hour, [int minute = 0]) {
    final rect = tester.getRect(find.byType(LineChart));
    const left = GlucoseDayChart.valueAxisWidth;
    final x = left + (rect.width - left) * (hour * 60 + minute) / (24 * 60);
    return Offset(rect.left + x, rect.center.dy);
  }

  Future<void> tapAt(WidgetTester tester, int hour, [int minute = 0]) async {
    await tester.tapAt(positionOf(tester, hour, minute));
    await tester.pumpAndSettle();
  }

  testWidgets('AC-08.1 the graph above the timeline runs from midnight to '
      'midnight and holds that day\'s readings alone', (tester) async {
    final services = await withReadings([
      at(23, 58, day: 9),
      at(0, 0),
      at(8, 5),
      at(23, 55),
      at(0, 3, day: 11),
    ]);
    await services.water.save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      amountMl: 250,
    );

    await pumpApp(tester, services);

    expect(chart(tester).minX, 0);
    expect(chart(tester).maxX, 24 * 60);
    expect(
      [
        for (final bar in chart(tester).lineBarsData)
          for (final spot in bar.spots) spot.x,
      ],
      [0, 8 * 60 + 5, 23 * 60 + 55],
    );
    expect(
      axisTexts(tester),
      containsAll(['00:00', '06:00', '12:00', '18:00', '24:00']),
    );
    expect(
      tester.getBottomLeft(find.byType(GlucoseDayChart)).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(ListTile).last).dy),
    );
    expect(find.byType(TimelineList), findsOneWidget);
  });

  testWidgets('AC-08.2 tapping a point shows that reading\'s value, unit and '
      'time, and tapping elsewhere puts it away', (tester) async {
    await pumpApp(
      tester,
      await withReadings([at(6, 0, mgPerDl: 91), at(12, 0, mgPerDl: 134)]),
    );
    expect(find.text(Strings.tapGraph), findsOneWidget);
    expect(find.text('134 mg/dL'), findsNothing);

    await tapAt(tester, 12);
    expect(find.text('134 mg/dL'), findsOneWidget);
    expect(find.text('12:00'), findsNWidgets(2), reason: 'axis and reading');
    expect(find.text(Strings.tapGraph), findsNothing);

    await tapAt(tester, 6);
    expect(find.text('91 mg/dL'), findsOneWidget);
    expect(find.text('134 mg/dL'), findsNothing);

    await tapAt(tester, 18);
    expect(find.text('91 mg/dL'), findsNothing);
    expect(find.text(Strings.tapGraph), findsOneWidget);
  });

  testWidgets('AC-08.2 sliding along the graph follows the readings', (
    tester,
  ) async {
    await pumpApp(
      tester,
      await withReadings([at(6, 0, mgPerDl: 91), at(12, 0, mgPerDl: 134)]),
    );

    final gesture = await tester.startGesture(positionOf(tester, 4));
    await gesture.moveTo(positionOf(tester, 6));
    await tester.pumpAndSettle();
    expect(find.text('91 mg/dL'), findsOneWidget);
    await gesture.moveTo(positionOf(tester, 12));
    await tester.pumpAndSettle();
    expect(find.text('134 mg/dL'), findsOneWidget);
    await gesture.up();
    await tester.pumpAndSettle();

    expect(find.text('134 mg/dL'), findsOneWidget);
  });

  testWidgets('AC-08.2 scrolling the screen from the graph selects nothing', (
    tester,
  ) async {
    final services = await withReadings([at(12, 0, mgPerDl: 134)]);
    for (var hour = 8; hour < 18; hour++) {
      await services.water.save(
        enteredTime: DateTime.utc(2026, 3, 10, hour),
        amountMl: 100,
      );
    }
    await pumpApp(tester, services);
    final before = tester.getTopLeft(find.byType(LineChart)).dy;

    await tester.dragFrom(positionOf(tester, 12), const Offset(0, -100));
    await tester.pumpAndSettle();

    expect(tester.getTopLeft(find.byType(LineChart)).dy, lessThan(before));
    expect(find.text('134 mg/dL'), findsNothing);
  });

  testWidgets('AC-08.2 the value shown opens the reading', (tester) async {
    await pumpApp(tester, await withReadings([at(12, 0, mgPerDl: 134)]));
    await tapAt(tester, 12);

    await tester.tap(find.text('134 mg/dL'));
    await tester.pumpAndSettle();

    expect(find.byType(GlucoseReadingDetailScreen), findsOneWidget);
  });

  testWidgets('AC-08.3 the line is broken where readings are more than 15 '
      'minutes apart', (tester) async {
    await pumpApp(
      tester,
      await withReadings([at(8, 0), at(8, 5), at(9, 0), at(9, 15), at(12, 0)]),
    );

    final bars = chart(tester).lineBarsData;
    expect(
      [
        for (final bar in bars) [for (final spot in bar.spots) spot.x],
      ],
      [
        [480, 485],
        [540, 555],
        [720],
      ],
    );
    // Only the lone reading needs a dot to be seen.
    expect([for (final bar in bars) bar.dotData.show], [false, false, true]);
  });

  testWidgets('AC-08.4 with mg/dL the axis and the values are whole numbers', (
    tester,
  ) async {
    await pumpApp(
      tester,
      await withReadings([at(6, 0, mgPerDl: 72), at(12, 0, mgPerDl: 191)]),
    );

    expect(find.text('Glucose (mg/dL)'), findsOneWidget);
    expect(axisTexts(tester), containsAll(['50', '100', '150', '200']));
    await tapAt(tester, 6);
    expect(find.text('72 mg/dL'), findsOneWidget);
  });

  testWidgets('AC-08.4 with mmol/L the axis and the values are in mmol/L with '
      'one decimal', (tester) async {
    final services = await withReadings([
      at(6, 0, mgPerDl: 72),
      at(12, 0, mgPerDl: 191),
    ]);
    await services.settings.update(glucoseUnit: 'mmol_l');

    await pumpApp(tester, services);

    expect(find.text('Glucose (mmol/L)'), findsOneWidget);
    // 72 and 191 mg/dL are 4.0 and 10.6 mmol/L.
    expect(chart(tester).minY, 2);
    expect(chart(tester).maxY, 12);
    expect(axisTexts(tester), containsAll(['2.0', '4.0', '10.0', '12.0']));
    await tapAt(tester, 6);
    expect(find.text('4.0 mmol/L'), findsOneWidget);
  });

  testWidgets('AC-08.5 the graph draws the readings and nothing else: no band, '
      'no threshold line, no colour by value', (tester) async {
    // Far apart values, so that colouring by level would show.
    await pumpApp(
      tester,
      await withReadings([at(6, 0, mgPerDl: 45), at(12, 0, mgPerDl: 320)]),
    );
    await tapAt(tester, 12);

    final data = chart(tester);
    expect(data.rangeAnnotations.horizontalRangeAnnotations, isEmpty);
    expect(data.rangeAnnotations.verticalRangeAnnotations, isEmpty);
    expect(data.extraLinesData.horizontalLines, isEmpty);
    expect(data.extraLinesData.verticalLines, isEmpty);
    expect(data.betweenBarsData, isEmpty);
    expect({for (final bar in data.lineBarsData) bar.color}, hasLength(1));
    for (final bar in data.lineBarsData) {
      expect(bar.gradient, isNull);
      expect(bar.belowBarData.show, isFalse);
      expect(bar.aboveBarData.show, isFalse);
      expect(bar.isCurved, isFalse);
    }
    // No trend arrow or warning sign: the source mark and the way to the
    // reading are the only icons.
    expect(
      [
        for (final icon in tester.widgetList<Icon>(
          find.descendant(
            of: find.byType(GlucoseDayChart),
            matching: find.byType(Icon),
          ),
        ))
          icon.icon,
      ],
      [Icons.monitor_heart_outlined, Icons.chevron_right],
    );
  });

  testWidgets('the graph is described to VoiceOver', (tester) async {
    final handle = tester.ensureSemantics();
    await pumpApp(tester, await withReadings([at(6, 0), at(6, 5)]));

    expect(
      find.bySemanticsLabel(
        'Glucose graph from midnight to midnight. Readings: 2',
      ),
      findsOneWidget,
    );
    handle.dispose();
  });

  testWidgets('a full day of readings fits an iPhone 16 Pro with large text', (
    tester,
  ) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = await withReadings([
      for (var minute = 0; minute < 24 * 60; minute += 5)
        at(minute ~/ 60, minute % 60, mgPerDl: 90 + (minute % 120) / 2),
    ]);

    // Anything that does not fit fails the test by itself.
    await pumpApp(tester, services);

    expect(chart(tester).lineBarsData.single.spots, hasLength(288));
    expect(axisTexts(tester), containsAll(['00:00', '12:00', '24:00']));
    expect(axisTexts(tester), isNot(contains('06:00')));
  });
}
