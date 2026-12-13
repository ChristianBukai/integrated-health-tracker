import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/screens/entry_forms/add_entry_chooser.dart';
import 'package:integrated_health_tracker/screens/entry_forms/water_form.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/test_app.dart';

void main() {
  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final addButton = find.widgetWithText(FloatingActionButton, Strings.add);

  // This grows with each record type, up to the seven of AC-03.1 (step 10).
  testWidgets('AC-03.1 on any day, "Add" opens a chooser that offers water', (
    tester,
  ) async {
    await pumpApp(tester, testServices());

    for (final direction in [
      null, // today
      Strings.previousDay,
      Strings.nextDay,
      Strings.nextDay, // tomorrow
    ]) {
      if (direction != null) {
        await press(tester, find.byTooltip(direction));
      }
      await press(tester, addButton);

      expect(find.byType(AddEntryChooser), findsOneWidget);
      expect(textsIn<AddEntryChooser>(tester), ['Water']);

      // Tapping outside the sheet closes it and opens no form.
      await tester.tapAt(const Offset(20, 20));
      await tester.pumpAndSettle();
      expect(find.byType(AddEntryChooser), findsNothing);
      expect(find.byType(WaterForm), findsNothing);
    }
  });

  testWidgets('AC-03.1 the "Add" button stays visible below a long day', (
    tester,
  ) async {
    final services = testServices();
    for (var hour = 0; hour < 15; hour++) {
      await services.water.save(
        enteredTime: DateTime.utc(2026, 3, 10, hour),
        amountMl: 100,
      );
    }

    await pumpApp(tester, services);

    expect(addButton.hitTestable(), findsOneWidget);
  });
}
