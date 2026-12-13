import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/models/timeline_item.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_item_tile.dart';

import '../../test_support/fixed_clock.dart';
import '../../test_support/test_app.dart';

void main() {
  /// Saves a water entry and returns its timeline item.
  Future<WaterItem> waterAt(
    DateTime wallTime,
    int amountMl, {
    FixedClock? clock,
  }) async {
    final services = testServices(clock: clock);
    return WaterItem(
      await services.water.save(enteredTime: wallTime, amountMl: amountMl),
    );
  }

  Future<void> showTile(WidgetTester tester, TimelineItem item) => tester
      .pumpWidget(MaterialApp(home: Scaffold(body: TimelineItemTile(item))));

  testWidgets('AC-01.4 a water item shows its type, local time and amount', (
    tester,
  ) async {
    await showTile(tester, await waterAt(DateTime.utc(2026, 3, 10, 8, 5), 250));

    expect(find.text('Water'), findsOneWidget);
    expect(find.text('08:05'), findsOneWidget);
    expect(find.text('250 ml'), findsOneWidget);
    expect(find.byIcon(Icons.water_drop_outlined), findsOneWidget);
  });

  testWidgets(
    'AC-01.4 the time shown is the time entered, on a 24-hour clock',
    (tester) async {
      final clock = FixedClock();
      final item = await waterAt(
        DateTime.utc(2026, 3, 9, 21, 45),
        250,
        clock: clock,
      );
      clock.zone = TestZone.london;

      await showTile(tester, item);

      expect(find.text('21:45'), findsOneWidget);
    },
  );

  testWidgets('AC-16.5 a saved water entry appears on its day\'s timeline at '
      'its time with its amount', (tester) async {
    final services = testServices();
    await services.water.save(
      enteredTime: DateTime.utc(2026, 3, 10, 15, 30),
      amountMl: 1500,
    );

    await pumpApp(tester, services);

    expect(textsIn<TimelineItemTile>(tester), ['Water', '1,500 ml', '15:30']);
  });
}
