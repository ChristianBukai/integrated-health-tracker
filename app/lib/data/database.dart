import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'database.steps.dart';
import 'starter_supplements.dart';
import 'tables/common.dart';
import 'tables/exercise.dart';
import 'tables/glucose.dart';
import 'tables/insulin.dart';
import 'tables/meals.dart';
import 'tables/reminders.dart';
import 'tables/saved_supplements.dart';
import 'tables/saved_meals.dart';
import 'tables/settings.dart';
import 'tables/sleep.dart';
import 'tables/supplements.dart';
import 'tables/targets.dart';
import 'tables/water.dart';
import 'tables/weight.dart';

part 'database.g.dart';

/// The app's only store: a SQLite database on the phone (DESIGN §9).
///
/// The database is never reset or recreated. A step that changes the tables
/// raises [schemaVersion] by one and adds an upgrade branch that only adds
/// (DESIGN §9.2).
@DriftDatabase(
  tables: [
    WaterIntakes,
    AppSettings,
    InsulinEvents,
    ExerciseSessions,
    SleepRecords,
    WeightMeasurements,
    SupplementIntakes,
    Meals,
    MealItems,
    SavedMeals,
    SavedMealItems,
    NutritionTargets,
    WaterTargets,
    GlucoseReadings,
    GlucoseSyncState,
    ReminderSettings,
    SavedSupplements,
  ],
)
class AppDatabase extends _$AppDatabase {
  /// Tests pass an in-memory or temporary-file database here.
  AppDatabase(super.executor);

  /// The real database file, `iht.sqlite` in the app's documents folder.
  AppDatabase.open() : super(driftDatabase(name: 'iht'));

  @override
  int get schemaVersion => 12;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Runs only when there is no database yet.
    onCreate: (migrator) => transaction(() async {
      await migrator.createAll();
      await into(appSettings).insert(
        const AppSettingsCompanion(id: Value(AppSettings.onlyRowId)),
        mode: InsertMode.insertOrIgnore,
      );
      await into(glucoseSyncState).insert(
        const GlucoseSyncStateCompanion(id: Value(GlucoseSyncState.onlyRowId)),
        mode: InsertMode.insertOrIgnore,
      );
      await insertStarterSupplements(this);
      await enableStarterDailyChecks(this);
    }),
    // Runs when the file was written by an older build. It all happens in one
    // transaction: a failure leaves the database exactly as it was.
    onUpgrade: (migrator, from, to) => transaction(() async {
      await _upgradeSteps(migrator, from, to);
      // drift writes the version only after this returns. Writing it here too
      // saves the change and its number together, so that an app stopped in
      // between does not try the same upgrade again.
      await customStatement('PRAGMA user_version = $to');
    }),
    beforeOpen: (details) async {
      // SQLite leaves foreign keys off unless asked (needed for cascades).
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );

  /// One step per schema version. Each one only adds (DESIGN §9.2).
  static final _upgradeSteps = stepByStep(
    // Step 7: insulin and exercise.
    from1To2: (migrator, schema) async {
      await migrator.createTable(schema.insulinEvents);
      await migrator.createTable(schema.exerciseSessions);
      await migrator.createIndex(schema.insulinEventsLocalDate);
      await migrator.createIndex(schema.exerciseSessionsLocalDate);
    },
    // Step 8: sleep and weight.
    from2To3: (migrator, schema) async {
      await migrator.createTable(schema.sleepRecords);
      await migrator.createTable(schema.weightMeasurements);
      await migrator.createIndex(schema.sleepRecordsLocalDate);
      await migrator.createIndex(schema.weightMeasurementsLocalDate);
    },
    // Step 9: supplements.
    from3To4: (migrator, schema) async {
      await migrator.createTable(schema.supplementIntakes);
      await migrator.createIndex(schema.supplementIntakesLocalDate);
    },
    // Step 10: meals and their food items.
    from4To5: (migrator, schema) async {
      await migrator.createTable(schema.meals);
      await migrator.createTable(schema.mealItems);
      await migrator.createIndex(schema.mealsLocalDate);
      await migrator.createIndex(schema.mealItemsMealId);
    },
    // Step 11: saved meals and their food items.
    from5To6: (migrator, schema) async {
      await migrator.createTable(schema.savedMeals);
      await migrator.createTable(schema.savedMealItems);
      await migrator.createIndex(schema.savedMealItemsSavedMealId);
    },
    // Step 12: nutrition and water targets.
    from6To7: (migrator, schema) async {
      await migrator.createTable(schema.nutritionTargets);
      await migrator.createTable(schema.waterTargets);
    },
    // Step 15: glucose readings and how their updates have gone.
    from7To8: (migrator, schema) async {
      await migrator.createTable(schema.glucoseReadings);
      await migrator.createTable(schema.glucoseSyncState);
      await migrator.createIndex(schema.glucoseReadingsLocalDate);
      // The one row of the new table (the same as in a new database).
      await migrator.database.customStatement(
        'INSERT INTO glucose_sync_state (id) VALUES (1)',
      );
    },
    // Step 20: the water and meal reminder settings.
    from8To9: (migrator, schema) async {
      await migrator.createTable(schema.reminderSettings);
    },
    // Step 22: saved supplements, with the starter list (DESIGN §6.8).
    from9To10: (migrator, schema) async {
      await migrator.createTable(schema.savedSupplements);
      await insertStarterSupplements(migrator.database);
    },
    // Step 22a: the micronutrients of one piece, on logged supplements. Records
    // logged before have none and stay without them.
    from10To11: (migrator, schema) async {
      final table = schema.supplementIntakes;
      for (final column in [
        table.fibreG,
        table.sodiumMg,
        table.potassiumMg,
        table.calciumMg,
        table.magnesiumMg,
        table.ironMg,
        table.vitaminAUg,
        table.vitaminCMg,
        table.vitaminDUg,
        table.vitaminEMg,
        table.vitaminKUg,
        table.vitaminB6Mg,
        table.vitaminB12Ug,
        table.folateUg,
      ]) {
        await migrator.addColumn(table, column);
      }
    },
    // Step 22b: the daily check of a saved supplement (on for the starter
    // entry Creatine, if its name is still the starter name), and the time of
    // the daily-check reminder (none: off).
    from11To12: (migrator, schema) async {
      await migrator.addColumn(
        schema.savedSupplements,
        schema.savedSupplements.dailyCheck,
      );
      await migrator.addColumn(
        schema.appSettings,
        schema.appSettings.dailyCheckTime,
      );
      await enableStarterDailyChecks(migrator.database);
    },
  );
}
