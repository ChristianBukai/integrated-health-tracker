import 'dart:convert';

import 'package:drift/drift.dart';

import '../../services/clock.dart';
import '../database.dart';
import '../tables/reminders.dart';
import 'repository_support.dart';

/// The settings of the water reminders. Times of day are minutes after
/// midnight.
class WaterReminder {
  const WaterReminder({
    this.enabled = false,
    this.intervalMin = defaultIntervalMin,
    this.fromMinute = defaultFromMinute,
    this.toMinute = defaultToMinute,
  });

  /// What the screen starts with before anything was set: every 2 hours from
  /// 08:00 to 20:00.
  static const defaultIntervalMin = 120;
  static const defaultFromMinute = 8 * 60;
  static const defaultToMinute = 20 * 60;

  final bool enabled;

  /// One of [waterReminderIntervals].
  final int intervalMin;

  /// The first and the last time of day a reminder may be at.
  final int fromMinute;
  final int toMinute;

  WaterReminder copyWith({
    bool? enabled,
    int? intervalMin,
    int? fromMinute,
    int? toMinute,
  }) => WaterReminder(
    enabled: enabled ?? this.enabled,
    intervalMin: intervalMin ?? this.intervalMin,
    fromMinute: fromMinute ?? this.fromMinute,
    toMinute: toMinute ?? this.toMinute,
  );

  @override
  bool operator ==(Object other) =>
      other is WaterReminder &&
      other.enabled == enabled &&
      other.intervalMin == intervalMin &&
      other.fromMinute == fromMinute &&
      other.toMinute == toMinute;

  @override
  int get hashCode => Object.hash(enabled, intervalMin, fromMinute, toMinute);

  @override
  String toString() =>
      'WaterReminder($enabled, every $intervalMin min, '
      '$fromMinute to $toMinute)';
}

/// The settings of the meal-logging reminders.
class MealReminder {
  const MealReminder({this.enabled = false, this.times = const []});

  final bool enabled;

  /// The times of day, as minutes after midnight, earliest first.
  final List<int> times;

  MealReminder copyWith({bool? enabled, List<int>? times}) => MealReminder(
    enabled: enabled ?? this.enabled,
    times: times ?? this.times,
  );

  @override
  bool operator ==(Object other) =>
      other is MealReminder &&
      other.enabled == enabled &&
      _sameTimes(other.times, times);

  static bool _sameTimes(List<int> a, List<int> b) {
    if (a.length != b.length) return false;
    for (var i = 0; i < a.length; i++) {
      if (a[i] != b[i]) return false;
    }
    return true;
  }

  @override
  int get hashCode => Object.hash(enabled, Object.hashAll(times));

  @override
  String toString() => 'MealReminder($enabled, $times)';
}

/// Both kinds of reminder together.
class Reminders {
  const Reminders({
    this.water = const WaterReminder(),
    this.meal = const MealReminder(),
  });

  final WaterReminder water;
  final MealReminder meal;

  @override
  bool operator ==(Object other) =>
      other is Reminders && other.water == water && other.meal == meal;

  @override
  int get hashCode => Object.hash(water, meal);

  @override
  String toString() => 'Reminders($water, $meal)';
}

/// The only code that reads and writes the reminder settings.
///
/// A kind that was never saved is read as switched off, with the starting
/// values. Every write runs in a transaction and fails with [SaveFailed].
class ReminderSettingsRepository {
  ReminderSettingsRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// A time of day as it is stored, for example 90 as `01:30`.
  static String timeText(int minuteOfDay) =>
      '${(minuteOfDay ~/ 60).toString().padLeft(2, '0')}:'
      '${(minuteOfDay % 60).toString().padLeft(2, '0')}';

  /// The minutes after midnight of a stored `HH:MM`, or null if it is not one.
  static int? parseTime(String? text) {
    final match = RegExp(r'^([0-2][0-9]):([0-5][0-9])$').firstMatch(text ?? '');
    if (match == null) return null;
    final hours = int.parse(match.group(1)!);
    return hours > 23 ? null : hours * 60 + int.parse(match.group(2)!);
  }

  /// The current settings.
  Future<Reminders> get() async =>
      _read(await _db.select(_db.reminderSettings).get());

  /// The current settings, and again after every change.
  Stream<Reminders> watch() =>
      _db.select(_db.reminderSettings).watch().map(_read);

  /// Stores the water reminder and returns the settings as stored.
  Future<WaterReminder> saveWater(WaterReminder reminder) => guardWrite(
    () => _db.transaction(() async {
      await _db
          .into(_db.reminderSettings)
          .insertOnConflictUpdate(
            ReminderSettingsCompanion.insert(
              kind: ReminderKind.water,
              enabled: reminder.enabled,
              intervalMin: Value(reminder.intervalMin),
              activeFrom: Value(timeText(reminder.fromMinute)),
              activeTo: Value(timeText(reminder.toMinute)),
              updatedAtUtc: _clock.now().millisecondsSinceEpoch,
            ),
          );
      return (await get()).water;
    }),
  );

  /// Stores the meal reminder, with its times in order, and returns the
  /// settings as stored.
  Future<MealReminder> saveMeal(MealReminder reminder) => guardWrite(
    () => _db.transaction(() async {
      final times = [...reminder.times]..sort();
      await _db
          .into(_db.reminderSettings)
          .insertOnConflictUpdate(
            ReminderSettingsCompanion.insert(
              kind: ReminderKind.meal,
              enabled: reminder.enabled,
              fixedTimes: Value(
                jsonEncode([for (final t in times) timeText(t)]),
              ),
              updatedAtUtc: _clock.now().millisecondsSinceEpoch,
            ),
          );
      return (await get()).meal;
    }),
  );

  Reminders _read(List<ReminderSettingsRow> rows) {
    var water = const WaterReminder();
    var meal = const MealReminder();
    for (final row in rows) {
      if (row.kind == ReminderKind.water) {
        water = WaterReminder(
          enabled: row.enabled,
          intervalMin: row.intervalMin ?? WaterReminder.defaultIntervalMin,
          fromMinute:
              parseTime(row.activeFrom) ?? WaterReminder.defaultFromMinute,
          toMinute: parseTime(row.activeTo) ?? WaterReminder.defaultToMinute,
        );
      } else if (row.kind == ReminderKind.meal) {
        meal = MealReminder(
          enabled: row.enabled,
          times: _readTimes(row.fixedTimes),
        );
      }
    }
    return Reminders(water: water, meal: meal);
  }

  List<int> _readTimes(String? json) {
    if (json == null) return const [];
    try {
      final list = jsonDecode(json);
      if (list is! List) return const [];
      return [
        for (final item in list)
          if (item is String && parseTime(item) != null) parseTime(item)!,
      ]..sort();
    } on FormatException {
      return const [];
    }
  }
}
