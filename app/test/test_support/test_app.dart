import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/app.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/exercise_repository.dart';
import 'package:integrated_health_tracker/data/repositories/insulin_repository.dart';
import 'package:integrated_health_tracker/data/repositories/meal_repository.dart';
import 'package:integrated_health_tracker/data/repositories/saved_meal_repository.dart';
import 'package:integrated_health_tracker/data/repositories/saved_supplement_repository.dart';
import 'package:integrated_health_tracker/data/repositories/settings_repository.dart';
import 'package:integrated_health_tracker/data/repositories/sleep_repository.dart';
import 'package:integrated_health_tracker/data/repositories/supplement_repository.dart';
import 'package:integrated_health_tracker/data/repositories/target_repository.dart';
import 'package:integrated_health_tracker/data/repositories/water_repository.dart';
import 'package:integrated_health_tracker/data/repositories/weight_repository.dart';
import 'package:integrated_health_tracker/platform/healthkit_adapter.dart';
import 'package:integrated_health_tracker/platform/notifications_adapter.dart';
import 'package:integrated_health_tracker/services_scope.dart';

import 'fixed_clock.dart';

/// Services for widget tests: a fresh in-memory database and a fixed clock.
///
/// [settings], [water], [insulin], [exercise], [sleep], [weight],
/// [supplement], [meal], [savedMeal], [savedSupplement] and [target] replace a
/// repository with a fake one. [healthKit] stands in for Apple Health and
/// [notifications] for the iOS notification system; without them there are
/// none, as on the PC.
AppServices testServices({
  FixedClock? clock,
  HealthKitAdapter? healthKit,
  NotificationsAdapter? notifications,
  SettingsRepository Function(AppDatabase database)? settings,
  WaterRepository Function(AppDatabase database, FixedClock clock)? water,
  InsulinRepository Function(AppDatabase database, FixedClock clock)? insulin,
  ExerciseRepository Function(AppDatabase database, FixedClock clock)? exercise,
  SleepRepository Function(AppDatabase database, FixedClock clock)? sleep,
  WeightRepository Function(AppDatabase database, FixedClock clock)? weight,
  SupplementRepository Function(AppDatabase database, FixedClock clock)?
  supplement,
  MealRepository Function(AppDatabase database, FixedClock clock)? meal,
  SavedMealRepository Function(AppDatabase database, FixedClock clock)?
  savedMeal,
  SavedSupplementRepository Function(AppDatabase database, FixedClock clock)?
  savedSupplement,
  TargetRepository Function(AppDatabase database, FixedClock clock)? target,
}) {
  // Without the option, drift leaves a timer behind when a screen stops
  // listening, and `testWidgets` fails the test for it.
  final database = AppDatabase(
    DatabaseConnection(
      NativeDatabase.memory(),
      closeStreamsSynchronously: true,
    ),
  );
  addTearDown(database.close);
  final usedClock = clock ?? FixedClock();
  return AppServices(
    database: database,
    clock: usedClock,
    healthKit: healthKit,
    notifications: notifications,
    settings: settings?.call(database),
    water: water?.call(database, usedClock),
    insulin: insulin?.call(database, usedClock),
    exercise: exercise?.call(database, usedClock),
    sleep: sleep?.call(database, usedClock),
    weight: weight?.call(database, usedClock),
    supplement: supplement?.call(database, usedClock),
    meal: meal?.call(database, usedClock),
    savedMeal: savedMeal?.call(database, usedClock),
    savedSupplement: savedSupplement?.call(database, usedClock),
    target: target?.call(database, usedClock),
  );
}

/// Turns the daily check off for every saved supplement. A new database has it
/// on for Creatine (DESIGN §8.5), and its tick box takes room on the dashboard:
/// a test about the layout of something else calls this first.
Future<void> turnOffDailyChecks(AppServices services) => services.database
    .customStatement('UPDATE saved_supplements SET daily_check = 0');

/// Starts the whole app on [services] and waits for the first screen.
///
/// Unless [acceptDisclaimer] is false, the welcome screen has been
/// acknowledged already, so that the app opens on its tabs.
Future<void> pumpApp(
  WidgetTester tester,
  AppServices services, {
  bool acceptDisclaimer = true,
}) async {
  if (acceptDisclaimer) {
    await services.settings.update(disclaimerAccepted: true);
  }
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
