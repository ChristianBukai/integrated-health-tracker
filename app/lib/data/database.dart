import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'tables/common.dart';
import 'tables/settings.dart';
import 'tables/water.dart';

part 'database.g.dart';

/// The app's only store: a SQLite database on the phone (DESIGN §9).
///
/// The database is never reset or recreated. A step that changes the tables
/// raises [schemaVersion] by one and adds an upgrade branch that only adds
/// (DESIGN §9.2).
@DriftDatabase(tables: [WaterIntakes, AppSettings])
class AppDatabase extends _$AppDatabase {
  /// Tests pass an in-memory or temporary-file database here.
  AppDatabase(super.executor);

  /// The real database file, `iht.sqlite` in the app's documents folder.
  AppDatabase.open() : super(driftDatabase(name: 'iht'));

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    // Runs only when there is no database yet.
    onCreate: (migrator) => transaction(() async {
      await migrator.createAll();
      await into(appSettings).insert(
        const AppSettingsCompanion(id: Value(AppSettings.onlyRowId)),
        mode: InsertMode.insertOrIgnore,
      );
    }),
    beforeOpen: (details) async {
      // SQLite leaves foreign keys off unless asked (needed for cascades).
      await customStatement('PRAGMA foreign_keys = ON');
    },
  );
}
