import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/platform/healthkit_adapter.dart';
import 'package:integrated_health_tracker/screens/glucose/connect_screen.dart';
import 'package:integrated_health_tracker/screens/glucose/glucose_screen.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_healthkit_adapter.dart';
import '../../test_support/fixed_clock.dart';
import '../../test_support/test_app.dart';

// All readings are invented. The clock starts at 13:05 UTC on Tuesday 10 March
// 2026, which is 14:05 in Bratislava.
void main() {
  final start = DateTime.utc(2026, 3, 10, 13, 5);
  const failed =
      "Couldn't update glucose data. Your existing data is unchanged.";

  GlucoseSample reading(String uuid, int day, int hourUtc, int minute) =>
      fakeSample(uuid, DateTime.utc(2026, 3, day, hourUtc, minute));

  final refreshButton = find.ancestor(
    of: find.text('Refresh'),
    matching: find.bySubtype<FilledButton>(),
  );

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> openTab(WidgetTester tester, AppServices services) async {
    await pumpApp(tester, services);
    await press(
      tester,
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Glucose'),
      ),
    );
  }

  /// Services on which the user has tried to connect, unless said otherwise.
  Future<AppServices> servicesWith(
    HealthKitAdapter health, {
    FixedClock? clock,
    bool attempted = true,
  }) async {
    final services = testServices(
      clock: clock ?? FixedClock(nowUtc: start),
      healthKit: health,
    );
    await services.settings.update(healthConnectAttempted: attempted);
    return services;
  }

  Finder onScreen(Finder finder) =>
      find.descendant(of: find.byType(GlucoseScreen), matching: finder);

  /// The readings on the graph, however many pieces of line they make.
  int drawn(WidgetTester tester) => tester
      .widget<LineChart>(onScreen(find.byType(LineChart)))
      .data
      .lineBarsData
      .fold(0, (sum, bar) => sum + bar.spots.length);

  testWidgets('AC-07.1 shows when glucose was last updated and when the newest '
      'reading was taken', (tester) async {
    final health = FakeHealthKitAdapter(samples: [reading('one', 10, 10, 2)]);

    await openTab(tester, await servicesWith(health));

    expect(
      onScreen(find.text('Last updated 14:05 · newest reading 11:02')),
      findsOneWidget,
    );
    expect(drawn(tester), 1);
    expect(onScreen(find.text('Imported from Apple Health')), findsOneWidget);
    expect(find.text(failed), findsNothing);
  });

  testWidgets('AC-07.2 says that Dexcom data may be delayed by up to three '
      'hours, with data and without', (tester) async {
    const note =
        'Dexcom data in Apple Health may be delayed by up to three hours.';

    await openTab(tester, await servicesWith(FakeHealthKitAdapter()));
    expect(onScreen(find.text(note)), findsOneWidget);

    await tester.pumpWidget(const SizedBox.shrink());
    await openTab(
      tester,
      await servicesWith(
        FakeHealthKitAdapter(samples: [reading('one', 10, 10, 2)]),
      ),
    );
    expect(onScreen(find.text(note)), findsOneWidget);
  });

  testWidgets('AC-07.4 "Refresh" fetches what is new and updates the status', (
    tester,
  ) async {
    final clock = FixedClock(nowUtc: start);
    final health = FakeHealthKitAdapter(samples: [reading('one', 10, 10, 2)]);
    await openTab(tester, await servicesWith(health, clock: clock));
    final reads = health.reads.length;

    clock.nowUtc = DateTime.utc(2026, 3, 10, 14, 30);
    health.samples.add(reading('two', 10, 13, 45));
    await press(tester, refreshButton);

    expect(health.reads, hasLength(reads + 1));
    expect(health.accessRequests, 0);
    expect(
      onScreen(find.text('Last updated 15:30 · newest reading 14:45')),
      findsOneWidget,
    );
    expect(drawn(tester), 2);
  });

  testWidgets('AC-07.4 while a refresh runs, the button is off and the screen '
      'says so', (tester) async {
    final health = FakeHealthKitAdapter();
    await openTab(tester, await servicesWith(health));
    final held = Completer<void>();
    health.hold = held.future;
    final reads = health.reads.length;

    await tester.ensureVisible(refreshButton);
    await tester.pumpAndSettle();
    await tester.tap(refreshButton);
    // Not pumpAndSettle: the progress bar keeps moving.
    await tester.pump(const Duration(milliseconds: 100));

    expect(tester.widget<FilledButton>(refreshButton).onPressed, isNull);
    expect(find.text('Updating glucose data.'), findsOneWidget);

    held.complete();
    health.hold = null;
    await tester.pumpAndSettle();

    expect(health.reads.length, greaterThan(reads));
    expect(tester.widget<FilledButton>(refreshButton).onPressed, isNotNull);
    expect(find.text('Updating glucose data.'), findsNothing);
  });

  testWidgets('AC-06.6 a failed update says so, and every stored reading is '
      'still there', (tester) async {
    final health = FakeHealthKitAdapter(
      samples: [reading('one', 10, 10, 2), reading('two', 10, 10, 7)],
    );
    final services = await servicesWith(health);
    await openTab(tester, services);
    expect(drawn(tester), 2);

    health.failFromRead = health.reads.length + 1;
    await press(tester, refreshButton);

    expect(find.text(failed), findsOneWidget);
    expect(find.textContaining('synthetic'), findsNothing);
    expect(drawn(tester), 2);
    expect(
      onScreen(find.text('Last updated 14:05 · newest reading 11:07')),
      findsOneWidget,
    );

    // It goes away with the next update that works.
    health.failFromRead = null;
    await press(tester, refreshButton);
    expect(find.text(failed), findsNothing);
  });

  testWidgets('AC-06.6 a failure of an update the app started itself is shown '
      'too', (tester) async {
    final health = FakeHealthKitAdapter()..failFromRead = 1;

    await openTab(tester, await servicesWith(health));

    expect(find.text(failed), findsOneWidget);
  });

  testWidgets('AC-07.6 without any data the message covers both no data and no '
      'access, and never claims a refusal', (tester) async {
    await openTab(tester, await servicesWith(FakeHealthKitAdapter()));
    await press(tester, refreshButton);

    expect(onScreen(find.text('No glucose data available')), findsOneWidget);
    expect(
      onScreen(
        find.text(
          'There may be no readings yet, or reading Apple Health may not be '
          'allowed.',
        ),
      ),
      findsOneWidget,
    );
    expect(onScreen(find.text(Strings.changeAccessHelp)), findsOneWidget);
    // The update itself worked.
    expect(onScreen(find.text('Last updated 14:05')), findsOneWidget);
    expect(find.text(failed), findsNothing);
    expect(find.textContaining('denied'), findsNothing);
    expect(find.textContaining('refused'), findsNothing);
    expect(find.byType(LineChart), findsNothing);
  });

  testWidgets('before a connection was tried it offers to connect, and nothing '
      'is asked or read', (tester) async {
    final health = FakeHealthKitAdapter();
    await openTab(tester, await servicesWith(health, attempted: false));

    expect(refreshButton, findsNothing);
    expect(onScreen(find.text('No glucose data available')), findsOneWidget);
    expect(health.reads, isEmpty);
    expect(health.accessRequests, 0);

    await press(tester, find.widgetWithText(FilledButton, 'Connect'));

    expect(find.byType(ConnectScreen), findsOneWidget);
    expect(health.accessRequests, 0);
  });

  testWidgets('without Apple Health it says so and offers nothing', (
    tester,
  ) async {
    await openTab(tester, testServices());

    expect(onScreen(find.text(Strings.appleHealthUnavailable)), findsOneWidget);
    expect(refreshButton, findsNothing);
    expect(find.widgetWithText(FilledButton, 'Connect'), findsNothing);
    expect(onScreen(find.text('No glucose data available')), findsOneWidget);
  });

  testWidgets('another day can be chosen, and a day without readings says so', (
    tester,
  ) async {
    final health = FakeHealthKitAdapter(
      samples: [reading('one', 9, 10, 2), reading('two', 9, 10, 7)],
    );
    await openTab(tester, await servicesWith(health));
    expect(find.text('No glucose readings on this day.'), findsOneWidget);
    expect(find.byType(LineChart), findsNothing);

    await press(tester, onScreen(find.byTooltip(Strings.previousDay)));

    expect(onScreen(find.text('Mon, 9 Mar 2026')), findsOneWidget);
    expect(drawn(tester), 2);
    expect(find.text('No glucose readings on this day.'), findsNothing);
  });

  testWidgets('the Glucose tab fits an iPhone 16 Pro with large text', (
    tester,
  ) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Anything that does not fit fails the test by itself.
    await openTab(tester, await servicesWith(FakeHealthKitAdapter()));
    await tester.ensureVisible(find.text(Strings.glucoseDelayNote));
    await tester.pumpAndSettle();

    expect(find.text(Strings.glucoseDelayNote), findsOneWidget);
  });
}
