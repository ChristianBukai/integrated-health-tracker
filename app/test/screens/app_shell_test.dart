import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/screens/dashboard/dashboard_screen.dart';
import 'package:integrated_health_tracker/screens/glucose/glucose_screen.dart';
import 'package:integrated_health_tracker/screens/summaries/summaries_screen.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../test_support/fake_healthkit_adapter.dart';
import '../test_support/fake_notifications_adapter.dart';
import '../test_support/fixed_clock.dart';
import '../test_support/test_app.dart';

void main() {
  /// The title in the top bar of the tab that is currently visible. Hidden tabs
  /// are not found, because finders skip off-stage widgets.
  Finder screenTitle(String title) => find.widgetWithText(AppBar, title);

  NavigationBar navigationBar(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar));

  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the tabs Today, Glucose, Summaries and Settings, in that '
      'order', (tester) async {
    await pumpApp(tester, testServices());

    final labels = navigationBar(tester).destinations
        .map((destination) => (destination as NavigationDestination).label)
        .toList();

    expect(labels, ['Today', 'Glucose', 'Summaries', 'Settings']);
  });

  testWidgets('opens on the Today tab', (tester) async {
    await pumpApp(tester, testServices());

    expect(navigationBar(tester).selectedIndex, 0);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.byType(SummariesScreen), findsNothing);
    expect(find.text(Strings.settingsPlaceholder), findsNothing);
  });

  testWidgets('tapping a tab shows its screen', (tester) async {
    await pumpApp(tester, testServices());

    await tapTab(tester, Strings.tabGlucose);
    expect(screenTitle(Strings.tabGlucose), findsOneWidget);
    expect(find.byType(GlucoseScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);

    await tapTab(tester, Strings.tabSummaries);
    expect(screenTitle(Strings.tabSummaries), findsOneWidget);
    expect(find.byType(SummariesScreen), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);

    await tapTab(tester, Strings.tabSettings);
    expect(screenTitle(Strings.tabSettings), findsOneWidget);
    expect(find.text(Strings.settingsPlaceholder), findsOneWidget);
    expect(find.byType(SummariesScreen), findsNothing);

    await tapTab(tester, Strings.tabToday);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });

  // All readings are invented. The clock stands at 10 March 2026, 17:00 UTC.
  group('new glucose readings are fetched', () {
    final now = DateTime.utc(2026, 3, 10, 17);

    FakeHealthKitAdapter healthWithReading() => FakeHealthKitAdapter(
      samples: [fakeSample('one', now.subtract(const Duration(hours: 2)))],
    );

    /// Services on which the user has tried to connect, unless said otherwise.
    Future<AppServices> connected(
      FakeHealthKitAdapter health, {
      FixedClock? clock,
      bool attempted = true,
    }) async {
      final services = testServices(
        clock: clock ?? FixedClock(nowUtc: now),
        healthKit: health,
      );
      await services.settings.update(healthConnectAttempted: attempted);
      return services;
    }

    // A one-off query: listening to a stream here would stall the test's
    // clock.
    Future<int> storedReadings(AppServices services) async =>
        (await services.database
                .select(services.database.glucoseReadings)
                .get())
            .length;

    Future<void> lifecycle(
      WidgetTester tester,
      List<AppLifecycleState> states,
    ) async {
      for (final state in states) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
    }

    /// To the home screen and back again.
    Future<void> leaveAndReturn(WidgetTester tester) =>
        lifecycle(tester, const [
          AppLifecycleState.inactive,
          AppLifecycleState.hidden,
          AppLifecycleState.paused,
          AppLifecycleState.hidden,
          AppLifecycleState.inactive,
          AppLifecycleState.resumed,
        ]);

    testWidgets('AC-07.3 when the app is opened', (tester) async {
      final health = healthWithReading();
      final services = await connected(health);

      await pumpApp(tester, services);

      expect(health.reads, isNotEmpty);
      expect(health.accessRequests, 0);
      expect(await storedReadings(services), 1);
    });

    testWidgets('AC-07.3 when the app returns to the foreground', (
      tester,
    ) async {
      final health = healthWithReading();
      final clock = FixedClock(nowUtc: now);
      final services = await connected(health, clock: clock);
      await pumpApp(tester, services);
      final reads = health.reads.length;

      clock.nowUtc = now.add(const Duration(minutes: 30));
      health.samples.add(
        fakeSample('two', now.add(const Duration(minutes: 20))),
      );
      await leaveAndReturn(tester);

      expect(health.reads, hasLength(reads + 1));
      expect(health.accessRequests, 0);
      expect(await storedReadings(services), 2);
      expect(
        (await services.glucose.getStatus()).lastSuccessAtUtc,
        clock.nowUtc.millisecondsSinceEpoch,
      );
    });

    testWidgets('AC-07.3 not when something only covered part of the app', (
      tester,
    ) async {
      final health = healthWithReading();
      await pumpApp(tester, await connected(health));
      final reads = health.reads.length;

      await lifecycle(tester, const [
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]);

      expect(health.reads, hasLength(reads));
    });

    testWidgets('AC-07.3 AC-05.3 not before the user has tried to connect', (
      tester,
    ) async {
      final health = healthWithReading();
      final services = await connected(health, attempted: false);

      await pumpApp(tester, services);
      await leaveAndReturn(tester);

      expect(health.reads, isEmpty);
      expect(health.accessRequests, 0);
      expect((await services.glucose.getStatus()).lastAttemptAtUtc, isNull);
    });

    testWidgets('AC-07.3 while iOS is still asking, returning to the app '
        'leaves the import to the connect screen', (tester) async {
      final answer = Completer<void>();
      final health = healthWithReading()..holdRequest = answer.future;
      final services = await connected(health, attempted: false);
      await pumpApp(tester, services);
      await tapTab(tester, Strings.tabSettings);
      await tester.tap(find.text(Strings.appleHealthTitle));
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(FilledButton, Strings.connect));
      await tester.pumpAndSettle();
      final proceed = find.widgetWithText(
        FilledButton,
        Strings.continueConnect,
      );
      await tester.ensureVisible(proceed);
      await tester.pumpAndSettle();
      await tester.tap(proceed);
      // Not pumpAndSettle: the spinner keeps turning while iOS asks.
      await tester.pump(const Duration(milliseconds: 100));

      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pump(const Duration(milliseconds: 100));
      expect(health.reads, isEmpty);

      answer.complete();
      await tester.pumpAndSettle();

      expect(find.text(Strings.readingsImported(1)), findsOneWidget);
    });
  });

  group('the daily-check reminder', () {
    String? dayOf(FakeNotificationsAdapter adapter, int id) {
      final date = adapter.scheduled[id]?.date;
      return date == null
          ? null
          : '${date.year}-${date.month.toString().padLeft(2, '0')}-'
                '${date.day.toString().padLeft(2, '0')}';
    }

    Future<void> leaveAndReturn(WidgetTester tester) async {
      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
    }

    testWidgets('AC-27.9 it is scheduled for the next 7 days when the app is '
        'opened, and again from the new today when the app returns to the '
        'foreground the next day', (tester) async {
      final adapter = FakeNotificationsAdapter();
      // 18:00 on Tuesday 10 March 2026 in Bratislava.
      final clock = FixedClock();
      final services = testServices(clock: clock, notifications: adapter);
      await services.settings.setDailyCheckTime(20 * 60);
      expect(adapter.scheduled, isEmpty);

      await pumpApp(tester, services);

      expect(dayOf(adapter, 3000), '2026-03-10');
      expect(dayOf(adapter, 3006), '2026-03-16');
      // Opening the app never asks for permission.
      expect(adapter.permissionRequests, 0);

      clock.nowUtc = DateTime.utc(2026, 3, 11, 7);
      await leaveAndReturn(tester);

      expect(dayOf(adapter, 3000), '2026-03-11');
      expect(dayOf(adapter, 3006), '2026-03-17');
      expect(adapter.scheduled.keys.where((id) => id >= 3000), hasLength(7));
    });

    testWidgets(
      'AC-27.9 with the reminder off the app schedules nothing of it',
      (tester) async {
        final adapter = FakeNotificationsAdapter();
        await pumpApp(tester, testServices(notifications: adapter));
        await leaveAndReturn(tester);

        expect(adapter.scheduled, isEmpty);
      },
    );
  });
}
