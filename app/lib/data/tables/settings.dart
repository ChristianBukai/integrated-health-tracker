import 'package:drift/drift.dart';

/// The app's settings: exactly one row, with `id` = 1 (DESIGN §6.4).
@DataClassName('AppSettingsRow')
class AppSettings extends Table {
  /// The `id` of the only row.
  static const onlyRowId = 1;

  IntColumn get id => integer().check(
    // ignore: recursive_getters
    id.equals(AppSettings.onlyRowId),
  )();

  TextColumn get glucoseUnit => text()
      .withDefault(const Constant('mg_dl'))
      // ignore: recursive_getters
      .check(glucoseUnit.isIn(const ['mg_dl', 'mmol_l']))();

  TextColumn get weightUnit => text()
      .withDefault(const Constant('kg'))
      // ignore: recursive_getters
      .check(weightUnit.isIn(const ['kg', 'lb']))();

  TextColumn get waterUnit => text()
      .withDefault(const Constant('ml'))
      // ignore: recursive_getters
      .check(waterUnit.isIn(const ['ml', 'fl_oz']))();

  BoolColumn get disclaimerAccepted =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get healthConnectAttempted =>
      boolean().withDefault(const Constant(false))();

  BoolColumn get notificationsRequested =>
      boolean().withDefault(const Constant(false))();

  /// The time of the daily-check reminder as `HH:MM`. Null means that the
  /// reminder is off (DESIGN §8.5). Added in version 12.
  TextColumn get dailyCheckTime => text().nullable()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
