import 'dart:async';

import '../data/repositories/reminder_settings_repository.dart';
import '../data/repositories/saved_supplement_repository.dart';
import '../data/repositories/settings_repository.dart';
import '../data/repositories/supplement_repository.dart';
import '../models/daily_check.dart';
import '../platform/notifications_adapter.dart';
import '../strings.dart';
import 'clock.dart';
import 'record_time.dart';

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

/// What the daily-check reminder schedules for one day: [dayOffset] days after
/// today, with this [body].
typedef DailyCheckSlot = ({int dayOffset, String body});

/// Turns the reminder settings into notifications that repeat every day
/// (DESIGN §8.4), and the daily-check reminder into single notifications for the
/// next 7 days (DESIGN §8.5).
///
/// Whenever it applies settings it cancels every notification of that kind and
/// schedules them again from the stored settings, so that nothing old is left
/// behind. The same is done for both kinds when the app is opened. The text of
/// a notification is generic and has no health data (AC-27.6); the app has no
/// notification about glucose (AC-27.8).
class ReminderService {
  ReminderService(
    this._adapter,
    this._reminders,
    this._settings,
    this._savedSupplements,
    this._supplements,
    this._clock,
  );

  /// Water uses the notification ids 1000 to 1099, meals 2000 to 2099. Even
  /// with the most slots both stay far below the 64 notifications iOS keeps.
  static const waterFirstId = 1000;
  static const mealFirstId = 2000;
  static const idsPerKind = 100;

  /// The daily-check reminder uses the ids 3000 to 3006: today and the next 6
  /// days. With the water (at most 48) and the meal slots (at most 6) that is
  /// at most 61 notifications, below the 64 iOS keeps.
  static const dailyCheckFirstId = 3000;
  static const dailyCheckDays = 7;

  final NotificationsAdapter _adapter;
  final ReminderSettingsRepository _reminders;
  final SettingsRepository _settings;
  final SavedSupplementRepository _savedSupplements;
  final SupplementRepository _supplements;
  final Clock _clock;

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

  /// What the daily-check reminder schedules (DESIGN §8.5), one entry per day
  /// from today ([minuteNow] is the time of day now) up to 6 days ahead.
  ///
  /// Today's is there only if its time, [minuteOfDay], is still ahead and at
  /// least one daily check is not ticked yet. On the other days every daily
  /// check counts as not ticked. With no daily checks there is nothing. With
  /// exactly one open check the text names it (AC-27.10); with several it does
  /// not.
  static List<DailyCheckSlot> dailyCheckSlots({
    required int minuteOfDay,
    required int minuteNow,
    required List<DailyCheck> checks,
  }) {
    String body(List<DailyCheck> open) => open.length == 1
        ? Strings.dailyCheckReminderOne(open.single.entry.name)
        : Strings.dailyCheckReminderMany;
    final openToday = [
      for (final check in checks)
        if (!check.ticked) check,
    ];
    return [
      if (minuteOfDay > minuteNow && openToday.isNotEmpty)
        (dayOffset: 0, body: body(openToday)),
      if (checks.isNotEmpty)
        for (var day = 1; day < dailyCheckDays; day++)
          (dayOffset: day, body: body(checks)),
    ];
  }

  /// The settings now, and again after every change.
  Stream<Reminders> watch() => _reminders.watch();

  /// The time of the daily-check reminder, as minutes after midnight, or null
  /// while it is off. Again after every change.
  Stream<int?> watchDailyCheckTime() =>
      _settings.watch().map(SettingsRepository.dailyCheckMinute).distinct();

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

  /// Stores the time of the daily-check reminder, or switches it off with null,
  /// and schedules it again. Throws `SaveFailed` if it could not be stored.
  Future<ReminderResult> saveDailyCheckTime(int? minuteOfDay) async {
    await _askIfFirstReminder(minuteOfDay != null);
    await _settings.setDailyCheckTime(minuteOfDay);
    return rebuildDailyCheck();
  }

  /// Cancels and schedules every reminder again from the stored settings. It is
  /// done every time the app is opened.
  Future<void> rebuildAll() async {
    await _rebuildWater();
    await _rebuildMeal();
    await rebuildDailyCheck();
  }

  /// Cancels and schedules the daily-check reminder again, from the stored time,
  /// the saved supplements and today's supplement records. It is done when the
  /// app is opened or comes back to the foreground, and after a change of the
  /// time, the list or today's records (DESIGN §8.5).
  ///
  /// Calls run one after the other, so the last one always works from the
  /// latest data.
  Future<ReminderResult> rebuildDailyCheck() {
    final next = _dailyCheckQueue.then((_) => _rebuildDailyCheck());
    _dailyCheckQueue = next.then<void>((_) {}, onError: (_) {});
    return next;
  }

  Future<void> _dailyCheckQueue = Future.value();
  final List<StreamSubscription<Object?>> _watching = [];

  /// Schedules the daily-check reminder again whenever the saved supplements or
  /// today's supplement records change, until [stopKeepingDailyCheckCurrent].
  /// "Today" is the day it is called on: call it again when the app comes back
  /// to the foreground. Off the iPhone it does nothing.
  void keepDailyCheckCurrent() {
    stopKeepingDailyCheckCurrent();
    if (!_adapter.isAvailable) return;
    void changed(Object? _) {
      // Nothing to show here: it is done again at the next change or opening.
      rebuildDailyCheck().ignore();
    }

    final today = localDateOf(_clock.localNow());
    _watching
      ..add(_savedSupplements.watchAll().listen(changed, onError: (_) {}))
      ..add(_supplements.watchByDate(today).listen(changed, onError: (_) {}));
  }

  void stopKeepingDailyCheckCurrent() {
    for (final subscription in _watching) {
      subscription.cancel();
    }
    _watching.clear();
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

  Future<ReminderResult> _rebuildDailyCheck() async {
    await _adapter.cancelRange(
      dailyCheckFirstId,
      dailyCheckFirstId + dailyCheckDays - 1,
    );
    final minute = SettingsRepository.dailyCheckMinute(await _settings.get());
    if (minute == null) return ReminderResult.off;
    final now = _clock.localNow();
    final checks = DailyCheck.of(
      await _savedSupplements.getDailyChecks(),
      await _supplements.getByDate(localDateOf(now)),
    );
    final slots = dailyCheckSlots(
      minuteOfDay: minute,
      minuteNow: now.hour * 60 + now.minute,
      checks: checks,
    );
    for (final slot in slots) {
      await _adapter.scheduleOnce(
        id: dailyCheckFirstId + slot.dayOffset,
        date: DateTime.utc(now.year, now.month, now.day + slot.dayOffset),
        minuteOfDay: minute,
        title: Strings.appTitle,
        body: slot.body,
      );
    }
    return await _adapter.hasPermission()
        ? ReminderResult.scheduled
        : ReminderResult.permissionNotGranted;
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
