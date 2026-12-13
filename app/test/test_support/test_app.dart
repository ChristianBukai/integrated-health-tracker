import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/app.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/services_scope.dart';

import 'fixed_clock.dart';

/// Services for widget tests: a fresh in-memory database and a fixed clock.
AppServices testServices({FixedClock? clock}) {
  // Without the option, drift leaves a timer behind when a screen stops
  // listening, and `testWidgets` fails the test for it.
  final database = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(database.close);
  return AppServices(database: database, clock: clock ?? FixedClock());
}

/// Starts the whole app on [services] and waits for the first screen.
Future<void> pumpApp(WidgetTester tester, AppServices services) async {
  await tester.pumpWidget(HealthTrackerApp(openServices: () async => services));
  await tester.pumpAndSettle();
}

/// The text inside every widget of type [T], top to bottom.
List<String> textsIn<T extends Widget>(WidgetTester tester) => [
  for (final text in tester.widgetList<Text>(
    find.descendant(of: find.byType(T), matching: find.byType(Text)),
  ))
    text.data ?? '',
];
