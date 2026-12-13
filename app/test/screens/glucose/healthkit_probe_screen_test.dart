import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/app.dart';
import 'package:integrated_health_tracker/platform/healthkit_adapter.dart';
import 'package:integrated_health_tracker/screens/glucose/healthkit_probe_screen.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_health.dart';

void main() {
  final now = DateTime(2026, 3, 10, 12);

  Future<void> showProbe(
    WidgetTester tester,
    FakeHealth health, {
    bool isIOS = true,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: HealthKitProbeScreen(
          adapter: HealthKitAdapter(isIOS: isIOS, health: health),
          now: () => now,
        ),
      ),
    );
  }

  Future<void> press(WidgetTester tester, String label) async {
    await tester.tap(find.text(label));
    await tester.pumpAndSettle();
  }

  testWidgets('opens from Settings and says "not available" on the PC', (
    tester,
  ) async {
    await tester.pumpWidget(const HealthTrackerApp());
    await tester.tap(find.text(Strings.tabSettings));
    await tester.pumpAndSettle();

    await press(tester, Strings.probeTitle);

    expect(find.text(Strings.probeUnavailable), findsOneWidget);
    for (final button in tester.widgetList<FilledButton>(
      find.byWidgetPredicate((widget) => widget is FilledButton),
    )) {
      expect(button.onPressed, isNull);
    }
  });

  testWidgets('"Request access" asks once and does not claim a result', (
    tester,
  ) async {
    final health = FakeHealth();
    await showProbe(tester, health);
    expect(health.calls, isEmpty, reason: 'nothing happens before a tap');

    await press(tester, Strings.probeRequestAccess);

    expect(health.calls, ['configure', 'requestAuthorization']);
    expect(find.text(Strings.probeRequestFinished), findsOneWidget);
  });

  testWidgets('"Last 24 h" lists time, value, source and ID', (tester) async {
    final health = FakeHealth(
      points: [
        fakeGlucosePoint('synthetic-1', 101.4, DateTime(2026, 3, 10, 8, 5)),
      ],
    );
    await showProbe(tester, health);

    await press(tester, Strings.probeLast24Hours);

    expect(health.readStart, DateTime(2026, 3, 9, 12));
    expect(health.readEnd, now);
    expect(find.text(Strings.probeReadingCount(1)), findsOneWidget);
    expect(find.text('2026-03-10 08:05, 101 mg/dL'), findsOneWidget);
    expect(
      find.text('Source: Synthetic source\nID: synthetic-1'),
      findsOneWidget,
    );
  });

  testWidgets('"Read 90 days" shows the count and seconds only', (tester) async {
    final health = FakeHealth(
      points: [
        fakeGlucosePoint('synthetic-1', 101, DateTime(2026, 3, 1, 8)),
        fakeGlucosePoint('synthetic-2', 102, DateTime(2026, 3, 2, 8)),
      ],
    );
    await showProbe(tester, health);

    await press(tester, Strings.probeRead90Days);

    expect(health.readStart, now.subtract(const Duration(days: 90)));
    expect(health.readEnd, now);
    expect(find.text(Strings.probeReadingCount(2)), findsOneWidget);
    expect(find.textContaining('Seconds: '), findsOneWidget);
    expect(find.textContaining('mg/dL'), findsNothing);
    expect(find.textContaining('synthetic-1'), findsNothing);
  });

  testWidgets('an empty read gets a neutral message', (tester) async {
    await showProbe(tester, FakeHealth());

    await press(tester, Strings.probeLast24Hours);

    expect(find.text(Strings.probeReadingCount(0)), findsOneWidget);
    expect(find.text(Strings.probeNoReadings), findsOneWidget);
  });

  testWidgets('a failed read shows the error and the buttons work again', (
    tester,
  ) async {
    await showProbe(tester, _FailingHealth());

    await press(tester, Strings.probeRead90Days);

    expect(find.text(Strings.probeFailed), findsOneWidget);
    expect(find.textContaining('synthetic failure'), findsOneWidget);
    expect(
      tester
          .widget<FilledButton>(
            find.widgetWithText(FilledButton, Strings.probeRead90Days),
          )
          .onPressed,
      isNotNull,
    );
  });
}

class _FailingHealth extends FakeHealth {
  @override
  Future<void> configure() async => throw StateError('synthetic failure');
}
