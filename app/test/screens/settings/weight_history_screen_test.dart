import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/screens/settings/weight_history_screen.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/test_app.dart';

// All weights and times are invented test values.
void main() {
  Future<void> openHistory(WidgetTester tester, AppServices services) async {
    await pumpApp(tester, services);
    await tester.tap(find.text(Strings.tabSettings));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Weight history'));
    await tester.pumpAndSettle();
  }

  Future<void> weigh(AppServices services, DateTime time, double weightKg) =>
      services.weight.save(enteredTime: time, weightKg: weightKg);

  testWidgets('AC-18.4 Settings → Weight history lists every weight, newest '
      'first', (tester) async {
    final services = testServices();
    // Saved in another order than they were measured.
    await weigh(services, DateTime.utc(2026, 3, 9, 7), 80);
    await weigh(services, DateTime.utc(2025, 12, 31, 7, 5), 81.5);
    await weigh(services, DateTime.utc(2026, 3, 10, 7), 79.2);
    await weigh(services, DateTime.utc(2026, 3, 9, 18, 30), 80.4);

    await openHistory(tester, services);

    // The title comes last: the app bar is built after the body.
    expect(textsIn<WeightHistoryScreen>(tester), [
      '79.2 kg',
      'Tue, 10 Mar 2026, 07:00',
      '80.4 kg',
      'Mon, 9 Mar 2026, 18:30',
      '80.0 kg',
      'Mon, 9 Mar 2026, 07:00',
      '81.5 kg',
      'Wed, 31 Dec 2025, 07:05',
      'Weight history',
    ]);
  });

  testWidgets('AC-18.4 with no weights it says so, and follows a new one', (
    tester,
  ) async {
    final services = testServices();

    await openHistory(tester, services);
    expect(find.text('No weights logged yet'), findsOneWidget);

    await weigh(services, DateTime.utc(2026, 3, 10, 7), 80);
    await tester.pumpAndSettle();

    expect(find.text('80.0 kg'), findsOneWidget);
    expect(find.text('No weights logged yet'), findsNothing);
  });

  testWidgets('AC-18.4 a long history scrolls, with large text too', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = testServices();
    for (var day = 1; day <= 10; day++) {
      await weigh(services, DateTime.utc(2026, 3, day, 7), 70.0 + day);
    }

    await openHistory(tester, services);
    await tester.scrollUntilVisible(
      find.text('71.0 kg'),
      200,
      scrollable: find.descendant(
        of: find.byType(WeightHistoryScreen),
        matching: find.byType(Scrollable),
      ),
    );

    expect(find.text('71.0 kg'), findsOneWidget);
  });
}
