import '../data/repositories/reminder_settings_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../platform/notifications_adapter.dart';
import '../strings.dart';

/// How a saved reminder stands (DESIGN §3.1).
enum ReminderResult {
  /// The reminder is off. Nothing is scheduled.
  off,

  /// The reminder is on and its notifications are scheduled.
  scheduled,

  /// The reminder is on and scheduled, but iOS does not allow notifications
  /// for the app, so none will appear (FR-49).
  permissionNotGranted,
}

/// Turns the reminder settings into notifications that repeat every day
/// (DESIGN §8.4).
///
/// Whenever it applies settings it cancels every notification of that kind and
/// schedules them again from the stored settings, so that nothing old is left
/// behind. The same is done for both kinds when the app is opened. The text of
/// a notification is generic and has no health data (AC-27.6); the app has no
/// notification about glucose (AC-27.8).
class ReminderService {
  ReminderService(this._adapter, this._reminders, this._settings);

  /// Water uses the notification ids 1000 to 1099, meals 2000 to 2099. Even
  /// with the most slots both stay far below the 64 notifications iOS keeps.
  static const waterFirstId = 1000;
  static const mealFirstId = 2000;
  static const idsPerKind = 100;

  final NotificationsAdapter _adapter;
  final ReminderSettingsRepository _reminders;
  final SettingsRepository _settings;

  /// Whether there are notifications to schedule (iOS only).
  bool get isAvailable => _adapter.isAvailable;

  /// The times of the day a water reminder comes at, as minutes after
  /// midnight: from the start, every interval, up to and including the end.
  /// With 08:00 to 20:00 every 120 minutes that is 08:00, 10:00 ... 20:00.
  static List<int> waterSlots(WaterReminder reminder) => [
    if (reminder.intervalMin > 0)
      for (
        var minute = reminder.fromMinute;
        minute <= reminder.toMinute;
        minute += reminder.intervalMin
      )
        minute,
  ];

  /// The times of the day a meal reminder comes at: each time that was set.
  static List<int> mealSlots(MealReminder reminder) => [
    ...{...reminder.times},
  ]..sort();

  /// The settings now, and again after every change.
  Stream<Reminders> watch() => _reminders.watch();

  /// True if the user was asked for permission and iOS does not allow
  /// notifications. Then the Reminders screen explains how to turn them on
  /// (AC-27.4). It never asks.
  Future<bool> notificationsDeclined() async {
    if (!_adapter.isAvailable) return false;
    final settings = await _settings.get();
    if (!settings.notificationsRequested) return false;
    return !await _adapter.hasPermission();
  }

  /// Stores the water reminder and schedules it again. Throws `SaveFailed` if
  /// it could not be stored.
  Future<ReminderResult> saveWater(WaterReminder reminder) async {
    await _askIfFirstReminder(reminder.enabled);
    await _reminders.saveWater(reminder);
    return _rebuildWater();
  }

  /// Stores the meal reminder and schedules it again. Throws `SaveFailed` if
  /// it could not be stored.
  Future<ReminderResult> saveMeal(MealReminder reminder) async {
    await _askIfFirstReminder(reminder.enabled);
    await _reminders.saveMeal(reminder);
    return _rebuildMeal();
  }

  /// Cancels and schedules every reminder again from the stored settings. It is
  /// done every time the app is opened.
  Future<void> rebuildAll() async {
    await _rebuildWater();
    await _rebuildMeal();
  }

  /// iOS is asked for permission only when the first reminder is switched on,
  /// and only once (AC-27.3).
  Future<void> _askIfFirstReminder(bool enabled) async {
    if (!enabled || !_adapter.isAvailable) return;
    if ((await _settings.get()).notificationsRequested) return;
    await _adapter.requestPermission();
    await _settings.update(notificationsRequested: true);
  }

  Future<ReminderResult> _rebuildWater() async {
    final reminder = (await _reminders.get()).water;
    await _adapter.cancelRange(waterFirstId, waterFirstId + idsPerKind - 1);
    return _schedule(
      enabled: reminder.enabled,
      firstId: waterFirstId,
      slots: waterSlots(reminder),
      body: Strings.waterReminderText,
    );
  }

  Future<ReminderResult> _rebuildMeal() async {
    final reminder = (await _reminders.get()).meal;
    await _adapter.cancelRange(mealFirstId, mealFirstId + idsPerKind - 1);
    return _schedule(
      enabled: reminder.enabled,
      firstId: mealFirstId,
      slots: mealSlots(reminder),
      body: Strings.mealReminderText,
    );
  }

  Future<ReminderResult> _schedule({
    required bool enabled,
    required int firstId,
    required List<int> slots,
    required String body,
  }) async {
    if (!enabled) return ReminderResult.off;
    for (final (index, minute) in slots.indexed) {
      await _adapter.scheduleDaily(
        id: firstId + index,
        minuteOfDay: minute,
        title: Strings.appTitle,
        body: body,
      );
    }
    return await _adapter.hasPermission()
        ? ReminderResult.scheduled
        : ReminderResult.permissionNotGranted;
  }
}
