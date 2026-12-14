import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/screens/glucose/connect_screen.dart';
import 'package:integrated_health_tracker/screens/settings/health_settings_screen.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_healthkit_adapter.dart';
import '../../test_support/test_app.dart';

void main() {
  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  /// Opens Settings → Apple Health.
  Future<void> openHealth(WidgetTester tester, AppServices services) async {
    await pumpApp(tester, services);
    await press(tester, find.text(Strings.tabSettings));
    await press(tester, find.text('Apple Health'));
  }

  AppServices connectable() => testServices(healthKit: FakeHealthKitAdapter());

  final connectButton = find.widgetWithText(FilledButton, 'Connect');

  testWidgets('AC-05.4 says that no connection was tried yet and how to change '
      'access', (tester) async {
    await openHealth(tester, connectable());

    expect(find.byType(HealthSettingsScreen), findsOneWidget);
    expect(find.text('You have not tried to connect yet.'), findsOneWidget);
    expect(find.text('You have tried to connect.'), findsNothing);
    expect(
      find.textContaining(
        "open the iPhone's Settings app, then Privacy & Security, Health",
      ),
      findsOneWidget,
    );
    expect(find.textContaining('open the Health app'), findsOneWidget);
    expect(find.text(Strings.accessNotShown), findsOneWidget);
    expect(connectButton, findsOneWidget);
  });

  testWidgets('AC-05.4 after "Continue" it says a connection was tried, also '
      'when opened again', (tester) async {
    final services = connectable();
    await openHealth(tester, services);

    await press(tester, connectButton);
    await press(tester, find.widgetWithText(FilledButton, 'Continue'));
    await press(tester, find.widgetWithText(FilledButton, 'Done'));

    expect(find.text('You have tried to connect.'), findsOneWidget);
    expect(find.text('You have not tried to connect yet.'), findsNothing);
    expect((await services.settings.get()).healthConnectAttempted, isTrue);

    await press(tester, find.byType(BackButton));
    await press(tester, find.text('Apple Health'));

    expect(find.text('You have tried to connect.'), findsOneWidget);
  });

  testWidgets('AC-05.4 "Not now" leaves it as not tried', (tester) async {
    await openHealth(tester, connectable());

    await press(tester, connectButton);
    await press(tester, find.text('Not now'));

    expect(find.byType(ConnectScreen), findsNothing);
    expect(find.text('You have not tried to connect yet.'), findsOneWidget);
  });

  testWidgets('says "not available" where there is no Apple Health', (
    tester,
  ) async {
    await openHealth(tester, testServices());

    expect(find.text(Strings.appleHealthUnavailable), findsOneWidget);
  });

  testWidgets('the temporary HealthKit test is gone from Settings', (
    tester,
  ) async {
    await pumpApp(tester, testServices());
    await press(tester, find.text(Strings.tabSettings));

    expect(find.text('HealthKit test'), findsNothing);
    expect(find.text('Apple Health'), findsOneWidget);
  });
}
