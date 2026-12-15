import 'package:drift/drift.dart';

/// The two kinds of reminder, as stored in the `kind` column (DESIGN §6.4).
abstract final class ReminderKind {
  static const water = 'water';
  static const meal = 'meal';

  static const all = [water, meal];
}

/// The repeat intervals of a water reminder, in minutes (SPEC FR-48).
const waterReminderIntervals = [30, 60, 90, 120, 180, 240];

/// The settings of the water and the meal reminders: one row per kind, made
/// the first time the user saves that kind (DESIGN §6.4).
///
/// Times of day are `HH:MM` on the 24-hour clock, so that comparing them as
/// text is the same as comparing them as times.
@DataClassName('ReminderSettingsRow')
class ReminderSettings extends Table {
  TextColumn get kind => text().check(
    // ignore: recursive_getters
    kind.isIn(ReminderKind.all),
  )();

  BoolColumn get enabled => boolean()();

  /// Water only: minutes between two reminders.
  IntColumn get intervalMin => integer().nullable().check(
    // ignore: recursive_getters
    intervalMin.isIn(waterReminderIntervals),
  )();

  /// Water only: the first and the last time of day a reminder may be at.
  TextColumn get activeFrom => text().nullable()();
  TextColumn get activeTo => text().nullable()();

  /// Meal only: a JSON list of 1 to 6 times of day, for example
  /// `["08:00","12:30"]`.
  TextColumn get fixedTimes => text().nullable()();

  IntColumn get updatedAtUtc => integer()();

  @override
  Set<Column<Object>> get primaryKey => {kind};

  @override
  List<String> get customConstraints => [
    // Times are written as HH:MM, and the start is before the end.
    "CHECK (active_from IS NULL OR active_from GLOB '[0-2][0-9]:[0-5][0-9]')",
    "CHECK (active_to IS NULL OR active_to GLOB '[0-2][0-9]:[0-5][0-9]')",
    'CHECK (active_from IS NULL OR active_to IS NULL '
        'OR active_from < active_to)',
    // Each kind has its own columns only.
    "CHECK (kind = 'water' OR (interval_min IS NULL AND active_from IS NULL "
        'AND active_to IS NULL))',
    "CHECK (kind = 'meal' OR fixed_times IS NULL)",
  ];
}
