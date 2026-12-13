import 'package:drift/drift.dart';

import '../database.dart';
import '../tables/settings.dart';
import 'repository_support.dart';

/// The only code that reads and writes the app's settings (one row).
class SettingsRepository {
  SettingsRepository(this._db);

  final AppDatabase _db;

  SimpleSelectStatement<$AppSettingsTable, AppSettingsRow> get _onlyRow =>
      _db.select(_db.appSettings)
        ..where((row) => row.id.equals(AppSettings.onlyRowId));

  /// The current settings.
  Future<AppSettingsRow> get() => _onlyRow.getSingle();

  /// The current settings, and again after every change.
  Stream<AppSettingsRow> watch() => _onlyRow.watchSingle();

  /// Changes the settings that are given and leaves the others as they are.
  /// Returns the settings as stored. Fails with [SaveFailed].
  ///
  /// The allowed unit values are those of DESIGN §6.4.
  Future<AppSettingsRow> update({
    String? glucoseUnit,
    String? weightUnit,
    String? waterUnit,
    bool? disclaimerAccepted,
    bool? healthConnectAttempted,
    bool? notificationsRequested,
  }) => guardWrite(
    () => _db.transaction(() async {
      final changes = AppSettingsCompanion(
        glucoseUnit: Value.absentIfNull(glucoseUnit),
        weightUnit: Value.absentIfNull(weightUnit),
        waterUnit: Value.absentIfNull(waterUnit),
        disclaimerAccepted: Value.absentIfNull(disclaimerAccepted),
        healthConnectAttempted: Value.absentIfNull(healthConnectAttempted),
        notificationsRequested: Value.absentIfNull(notificationsRequested),
      );
      await (_db.update(
        _db.appSettings,
      )..where((row) => row.id.equals(AppSettings.onlyRowId))).write(changes);
      return get();
    }),
  );
}
