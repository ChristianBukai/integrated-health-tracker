import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/screens/app_shell.dart';
import 'package:integrated_health_tracker/screens/glucose/connect_screen.dart';
import 'package:integrated_health_tracker/screens/onboarding/welcome_screen.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_healthkit_adapter.dart';
import '../../test_support/fake_settings_repository.dart';
import '../../test_support/fixed_clock.dart';
import '../../test_support/test_app.dart';

// All readings are invented. The clock stands at 10 March 2026, 17:00 UTC.
void main() {
  final now = DateTime.utc(2026, 3, 10, 17);

  final understand = find.widgetWithText(FilledButton, Strings.understand);

  Future<void> tapUnderstand(WidgetTester tester) async {
    await tester.tap(understand);
    await tester.pumpAndSettle();
  }

  testWidgets('AC-29.1 on the first launch the welcome screen states what the '
      'app is and is not, and the app is not reached', (tester) async {
    await pumpApp(tester, testServices(), acceptDisclaimer: false);

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.textContaining('personal tracking tool'), findsOneWidget);
    expect(
      find.textContaining('does not provide medical advice'),
      findsOneWidget,
    );
    expect(
      find.textContaining('does not replace the Dexcom app'),
      findsOneWidget,
    );
    expect(understand, findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('AC-29.1 the dashboard is reached only after "I understand"', (
    tester,
  ) async {
    final services = testServices();
    await pumpApp(tester, services, acceptDisclaimer: false);
    expect((await services.settings.get()).disclaimerAccepted, isFalse);

    await tapUnderstand(tester);

    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.byType(AppShell), findsOneWidget);
    expect((await services.settings.get()).disclaimerAccepted, isTrue);
  });

  testWidgets('AC-29.1 when the answer cannot be stored the welcome screen '
      'stays, and tapping again works once it can', (tester) async {
    final services = testServices(settings: FakeSettingsRepository.new);
    final settings = services.settings as FakeSettingsRepository;
    await pumpApp(tester, services, acceptDisclaimer: false);

    settings.failing = true;
    await tapUnderstand(tester);

    expect(find.byType(WelcomeScreen), findsOneWidget);
    expect(find.text(Strings.saveFailed), findsOneWidget);
    expect(find.byType(AppShell), findsNothing);

    settings.failing = false;
    await tapUnderstand(tester);

    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('AC-29.2 once acknowledged, the welcome screen is not shown '
      'again when the app is opened again', (tester) async {
    final services = testServices();
    await pumpApp(tester, services, acceptDisclaimer: false);
    await tapUnderstand(tester);

    // Closing the app and opening it again: a new widget tree on the same
    // stored data.
    await tester.pumpWidget(const SizedBox());
    await pumpApp(tester, services, acceptDisclaimer: false);

    expect(find.byType(WelcomeScreen), findsNothing);
    expect(find.text(Strings.welcomeTitle), findsNothing);
    expect(find.byType(AppShell), findsOneWidget);
  });

  group('the Apple Health offer', () {
    FakeHealthKitAdapter health() => FakeHealthKitAdapter(
      samples: [fakeSample('one', now.subtract(const Duration(hours: 2)))],
    );

    testWidgets('AC-29.1 AC-05.3 after "I understand" the offer comes, and '
        '"Not now" goes to the app without asking iOS', (tester) async {
      final fake = health();
      final services = testServices(
        clock: FixedClock(nowUtc: now),
        healthKit: fake,
      );
      await pumpApp(tester, services, acceptDisclaimer: false);

      await tapUnderstand(tester);

      expect(find.byType(ConnectScreen), findsOneWidget);
      expect(find.byType(AppShell), findsNothing);
      expect(find.textContaining('your blood glucose'), findsOneWidget);

      await tester.tap(find.widgetWithText(TextButton, Strings.notNow));
      await tester.pumpAndSettle();

      expect(find.byType(AppShell), findsOneWidget);
      expect(find.byType(ConnectScreen), findsNothing);
      expect(fake.accessRequests, 0);
      expect(fake.reads, isEmpty);
      expect((await services.settings.get()).healthConnectAttempted, isFalse);
    });

    testWidgets('AC-29.1 "Continue" in the offer asks iOS, imports, and "Done" '
        'goes to the app', (tester) async {
      final fake = health();
      final services = testServices(
        clock: FixedClock(nowUtc: now),
        healthKit: fake,
      );
      await pumpApp(tester, services, acceptDisclaimer: false);
      await tapUnderstand(tester);

      await tester.tap(
        find.widgetWithText(FilledButton, Strings.continueConnect),
      );
      await tester.pumpAndSettle();

      expect(fake.accessRequests, 1);
      expect(find.text(Strings.readingsImported(1)), findsOneWidget);

      await tester.tap(find.widgetWithText(FilledButton, Strings.done));
      await tester.pumpAndSettle();

      expect(find.byType(AppShell), findsOneWidget);
      expect((await services.settings.get()).healthConnectAttempted, isTrue);
    });

    testWidgets('AC-29.2 the offer is not shown again after the app was '
        'opened again', (tester) async {
      final fake = health();
      final services = testServices(
        clock: FixedClock(nowUtc: now),
        healthKit: fake,
      );
      await pumpApp(tester, services, acceptDisclaimer: false);
      await tapUnderstand(tester);

      await tester.pumpWidget(const SizedBox());
      await pumpApp(tester, services, acceptDisclaimer: false);

      expect(find.byType(ConnectScreen), findsNothing);
      expect(find.byType(AppShell), findsOneWidget);
    });

    testWidgets('AC-29.1 where Apple Health does not exist there is no offer', (
      tester,
    ) async {
      final services = testServices(
        healthKit: FakeHealthKitAdapter(isAvailable: false),
      );
      await pumpApp(tester, services, acceptDisclaimer: false);

      await tapUnderstand(tester);

      expect(find.byType(ConnectScreen), findsNothing);
      expect(find.byType(AppShell), findsOneWidget);
    });
  });
}
