import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:integrated_health_tracker/platform/healthkit_adapter.dart';
import 'package:integrated_health_tracker/screens/glucose/connect_screen.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_health.dart';
import '../../test_support/fake_healthkit_adapter.dart';
import '../../test_support/fake_settings_repository.dart';
import '../../test_support/fixed_clock.dart';
import '../../test_support/test_app.dart';

// All readings are invented. The clock stands at 10 March 2026, 17:00 UTC.
void main() {
  final now = DateTime.utc(2026, 3, 10, 17);

  final continueButton = find.widgetWithText(FilledButton, 'Continue');
  final notNowButton = find.widgetWithText(TextButton, 'Not now');
  final doneButton = find.widgetWithText(FilledButton, 'Done');

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens Settings → Apple Health → Connect.
  Future<void> openConnect(WidgetTester tester, AppServices services) async {
    await pumpApp(tester, services);
    await press(tester, find.text(Strings.tabSettings));
    await press(tester, find.text('Apple Health'));
    await press(tester, find.widgetWithText(FilledButton, 'Connect'));
  }

  AppServices servicesWith(HealthKitAdapter health) => testServices(
    clock: FixedClock(nowUtc: now),
    healthKit: health,
  );

  /// Two readings of the last days.
  FakeHealthKitAdapter healthWithReadings() => FakeHealthKitAdapter(
    samples: [
      fakeSample('one', now.subtract(const Duration(days: 3))),
      fakeSample('two', now.subtract(const Duration(hours: 2))),
    ],
  );

  Future<bool> attempted(AppServices services) async =>
      (await services.settings.get()).healthConnectAttempted;

  // A one-off query: listening to a stream here would stall the test's clock.
  Future<int> storedReadings(AppServices services) async =>
      (await services.database.select(services.database.glucoseReadings).get())
          .length;

  VoidCallback? onPressed(WidgetTester tester, Finder button) =>
      tester.widget<ButtonStyleButton>(button).onPressed;

  testWidgets('AC-05.1 says that only blood glucose is read, why, and that '
      'nothing is written, before anything is asked', (tester) async {
    final health = healthWithReadings();

    await openConnect(tester, servicesWith(health));

    expect(find.byType(ConnectScreen), findsOneWidget);
    expect(find.textContaining('your blood glucose'), findsOneWidget);
    expect(find.textContaining('reads nothing else'), findsOneWidget);
    expect(find.textContaining('next to your meals'), findsOneWidget);
    expect(find.textContaining('never writes to Apple Health'), findsOneWidget);
    expect(continueButton, findsOneWidget);
    expect(notNowButton, findsOneWidget);
    expect(health.accessRequests, 0);
    expect(health.reads, isEmpty);
  });

  testWidgets('AC-05.1 only "Continue" asks iOS, once, and then the last 90 '
      'days are imported', (tester) async {
    final health = healthWithReadings();
    final services = servicesWith(health);
    await openConnect(tester, services);

    await press(tester, continueButton);

    expect(health.accessRequests, 1);
    expect(health.readsAtLastRequest, 0, reason: 'asked before reading');
    expect(health.reads.first.start, now.subtract(const Duration(days: 90)));
    expect(health.reads.last.end, now);
    expect(await storedReadings(services), 2);
    expect(find.text('Readings imported: 2'), findsOneWidget);
    expect(continueButton, findsNothing);
    expect(notNowButton, findsNothing);

    await press(tester, doneButton);

    expect(find.byType(ConnectScreen), findsNothing);
    expect(find.text('You have tried to connect.'), findsOneWidget);
  });

  testWidgets('AC-05.5 "Continue" asks the plug-in for read access to blood '
      'glucose only', (tester) async {
    final health = FakeHealth();
    await openConnect(
      tester,
      servicesWith(HealthKitAdapter(isIOS: true, health: health)),
    );
    expect(health.calls, isEmpty);

    await press(tester, continueButton);

    expect(health.requestedTypes, [HealthDataType.BLOOD_GLUCOSE]);
    expect(health.requestedPermissions, [HealthDataAccess.READ]);
    expect(health.readTypes, [HealthDataType.BLOOD_GLUCOSE]);
    expect(
      health.calls.where((call) => call == 'requestAuthorization'),
      hasLength(1),
    );
  });

  testWidgets('AC-05.3 "Not now" closes the screen without asking iOS or '
      'reading, and the rest of the app works', (tester) async {
    final health = healthWithReadings();
    final services = servicesWith(health);
    await openConnect(tester, services);

    await press(tester, notNowButton);

    expect(find.byType(ConnectScreen), findsNothing);
    expect(health.accessRequests, 0);
    expect(health.reads, isEmpty);
    expect(await attempted(services), isFalse);

    // Logging on the dashboard works as before.
    await press(tester, find.byType(BackButton));
    await press(
      tester,
      find.widgetWithText(NavigationDestination, Strings.tabToday),
    );
    await press(tester, find.byType(FloatingActionButton));
    await press(tester, find.widgetWithText(ListTile, Strings.typeWater));
    await press(tester, find.text('250 ml'));
    expect(find.text(Strings.saved), findsOneWidget);
    expect(health.accessRequests, 0);
  });

  testWidgets('while the import runs, it says so and neither button can be '
      'tapped', (tester) async {
    final hold = Completer<void>();
    final health = healthWithReadings()..hold = hold.future;
    await openConnect(tester, servicesWith(health));

    await tester.tap(continueButton);
    // Not pumpAndSettle: the progress circle never stops.
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.text(Strings.importing), findsOneWidget);
    expect(onPressed(tester, continueButton), isNull);
    expect(onPressed(tester, notNowButton), isNull);

    hold.complete();
    await tester.pumpAndSettle();

    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.text('Readings imported: 2'), findsOneWidget);
  });

  testWidgets('leaving while the import runs does not stop it', (tester) async {
    final hold = Completer<void>();
    final health = healthWithReadings()..hold = hold.future;
    final services = servicesWith(health);
    await openConnect(tester, services);
    await tester.tap(continueButton);
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    await tester.tap(find.byType(BackButton));
    for (var i = 0; i < 5; i++) {
      await tester.pump(const Duration(milliseconds: 200));
    }
    expect(find.byType(ConnectScreen), findsNothing);
    hold.complete();
    await tester.pumpAndSettle();

    expect(await storedReadings(services), 2);
  });

  testWidgets('no readings gets a neutral message and how to change access', (
    tester,
  ) async {
    await openConnect(tester, servicesWith(FakeHealthKitAdapter()));

    await press(tester, continueButton);

    expect(find.text(Strings.noReadingsImported), findsOneWidget);
    expect(find.text(Strings.changeAccessHelp), findsOneWidget);
    expect(doneButton, findsOneWidget);
  });

  testWidgets('a failed import says the existing data is unchanged, and '
      '"Continue" tries again', (tester) async {
    final health = healthWithReadings()..failFromRead = 1;
    final services = servicesWith(health);
    await openConnect(tester, services);

    await press(tester, continueButton);

    expect(
      find.text(
        "Couldn't update glucose data. Your existing data is unchanged.",
      ),
      findsOneWidget,
    );
    expect(find.textContaining('synthetic'), findsNothing);
    expect(onPressed(tester, notNowButton), isNotNull);

    health.failFromRead = null;
    await press(tester, continueButton);

    expect(find.text(Strings.glucoseUpdateFailed), findsNothing);
    expect(find.text('Readings imported: 2'), findsOneWidget);
    expect(await storedReadings(services), 2);
  });

  testWidgets('a request that does not finish imports nothing and can be '
      'tried again', (tester) async {
    final health = healthWithReadings()..requestFinishes = false;
    await openConnect(tester, servicesWith(health));

    await press(tester, continueButton);

    expect(find.text(Strings.accessRequestFailed), findsOneWidget);
    expect(health.reads, isEmpty);

    health
      ..requestFinishes = true
      ..requestError = StateError('synthetic failure');
    await press(tester, continueButton);

    expect(find.text(Strings.accessRequestFailed), findsOneWidget);
    expect(find.textContaining('synthetic'), findsNothing);
    expect(health.reads, isEmpty);

    health.requestError = null;
    await press(tester, continueButton);

    expect(find.text('Readings imported: 2'), findsOneWidget);
  });

  testWidgets('if the attempt cannot be saved, iOS is not asked', (
    tester,
  ) async {
    final health = healthWithReadings();
    late FakeSettingsRepository settings;
    final services = testServices(
      healthKit: health,
      settings: (database) => settings = FakeSettingsRepository(database),
    );
    await openConnect(tester, services);
    settings.failing = true;

    await press(tester, continueButton);

    expect(find.text(Strings.saveFailed), findsOneWidget);
    expect(health.accessRequests, 0);
    expect(health.reads, isEmpty);
  });

  testWidgets('where there is no Apple Health, "Continue" is off and "Not '
      'now" works', (tester) async {
    final services = testServices();
    await openConnect(tester, services);

    expect(find.text(Strings.appleHealthUnavailable), findsOneWidget);
    expect(onPressed(tester, continueButton), isNull);

    await press(tester, notNowButton);

    expect(find.byType(ConnectScreen), findsNothing);
    expect(await attempted(services), isFalse);
  });

  testWidgets('fits an iPhone 16 Pro with large text', (tester) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.view.padding = const FakeViewPadding(top: 177, bottom: 102);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Anything that does not fit fails the test by itself.
    await openConnect(tester, servicesWith(FakeHealthKitAdapter()));
    await press(tester, continueButton);
    await press(tester, doneButton);

    expect(find.byType(ConnectScreen), findsNothing);
  });
}
