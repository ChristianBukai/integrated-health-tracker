import 'package:flutter/material.dart';

import '../../data/repositories/reminder_settings_repository.dart';
import '../../data/tables/reminders.dart';
import '../../services/reminder_service.dart';
import '../../services/validation.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../entry_forms/entry_form_fields.dart';

/// Settings → Reminders: water reminders (on or off, how often, and between
/// which times), meal reminders (on or off, and up to 6 times a day) and the
/// daily-check reminder (on or off, and one time) (FR-48).
///
/// A change is stored and scheduled as soon as it is made, like on the Units
/// screen. iOS is asked for permission only when the first reminder is
/// switched on (FR-49). If the user declined, the screen says so and explains
/// how to turn notifications on again (AC-27.4).
class RemindersScreen extends StatefulWidget {
  const RemindersScreen({super.key});

  @override
  State<RemindersScreen> createState() => _RemindersScreenState();
}

class _RemindersScreenState extends State<RemindersScreen> {
  late ReminderService _service;
  Stream<Reminders>? _reminders;
  Stream<int?>? _dailyCheckTime;

  /// Whether iOS does not allow notifications after the user was asked.
  bool _declined = false;
  bool _saving = false;
  bool _saveFailed = false;
  String? _hoursError;
  String? _timesError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _service = ServicesScope.of(context).reminders;
    if (_reminders == null) {
      _reminders = _service.watch();
      _dailyCheckTime = _service.watchDailyCheckTime();
      _checkDeclined();
    }
  }

  Future<void> _checkDeclined() async {
    bool declined;
    try {
      declined = await _service.notificationsDeclined();
    } catch (_) {
      declined = false;
    }
    if (mounted) setState(() => _declined = declined);
  }

  /// Stores a change. The screen shows what was stored, so a change that fails
  /// leaves the screen as it was.
  Future<void> _apply(Future<ReminderResult> Function() save) async {
    if (_saving) return;
    setState(() {
      _saving = true;
      _saveFailed = false;
    });
    try {
      await save();
    } catch (_) {
      if (mounted) {
        setState(() {
          _saving = false;
          _saveFailed = true;
        });
      }
      return;
    }
    // Asking for permission may just have been answered.
    await _checkDeclined();
    if (mounted) setState(() => _saving = false);
  }

  /// Lets the user choose a time of day. Null if they choose none.
  Future<int?> _pickMinute(int initial) async {
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: initial ~/ 60, minute: initial % 60),
      // The 24-hour clock, as everywhere else in the app.
      builder: (context, picker) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: picker!,
      ),
    );
    return picked == null ? null : picked.hour * 60 + picked.minute;
  }

  // Water.

  void _changeWater(WaterReminder next) {
    setState(() => _hoursError = null);
    _apply(() => _service.saveWater(next));
  }

  Future<void> _pickWaterTime(
    WaterReminder water, {
    required bool start,
  }) async {
    final picked = await _pickMinute(start ? water.fromMinute : water.toMinute);
    if (picked == null || !mounted) return;
    final next = start
        ? water.copyWith(fromMinute: picked)
        : water.copyWith(toMinute: picked);
    final error = Validation.reminderHours(next.fromMinute, next.toMinute);
    if (error != null) {
      setState(() => _hoursError = error);
      return;
    }
    _changeWater(next);
  }

  Widget _waterSection(WaterReminder water) {
    final off = _saving;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text(Strings.waterRemindersLabel),
          value: water.enabled,
          onChanged: off
              ? null
              : (value) => _changeWater(water.copyWith(enabled: value)),
        ),
        const SizedBox(height: 8),
        EntryChoiceField(
          label: Strings.reminderEveryLabel,
          choices: {
            for (final minutes in waterReminderIntervals)
              '$minutes': Strings.reminderInterval(minutes),
          },
          selected: '${water.intervalMin}',
          // Tapping the interval already chosen leaves it chosen.
          onSelected: off
              ? null
              : (value, nowSelected) {
                  if (nowSelected) {
                    _changeWater(water.copyWith(intervalMin: int.parse(value)));
                  }
                },
        ),
        const SizedBox(height: 16),
        EntryPickerField(
          label: Strings.reminderStartLabel,
          value: Strings.clockTime(water.fromMinute),
          icon: Icons.schedule,
          onTap: off ? null : () => _pickWaterTime(water, start: true),
        ),
        const SizedBox(height: 16),
        EntryPickerField(
          label: Strings.reminderEndLabel,
          value: Strings.clockTime(water.toMinute),
          icon: Icons.schedule,
          errorText: _hoursError,
          onTap: off ? null : () => _pickWaterTime(water, start: false),
        ),
      ],
    );
  }

  // Meals.

  void _changeMeal(MealReminder next) {
    // At least one time while the reminder is on; none is fine while it is off.
    final error = next.enabled || next.times.isNotEmpty
        ? Validation.mealReminderTimes(next.times)
        : null;
    if (error != null) {
      setState(() => _timesError = error);
      return;
    }
    setState(() => _timesError = null);
    _apply(() => _service.saveMeal(next));
  }

  Future<void> _addMealTime(MealReminder meal) async {
    final picked = await _pickMinute(
      meal.times.isEmpty ? 12 * 60 : meal.times.last,
    );
    if (picked == null || !mounted) return;
    _changeMeal(meal.copyWith(times: [...meal.times, picked]..sort()));
  }

  Widget _mealSection(MealReminder meal) {
    final off = _saving;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text(Strings.mealRemindersLabel),
          value: meal.enabled,
          onChanged: off
              ? null
              : (value) => _changeMeal(meal.copyWith(enabled: value)),
        ),
        const SizedBox(height: 8),
        Text(
          Strings.mealTimesLabel,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        if (meal.times.isEmpty)
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 8),
            child: Text(Strings.noReminderTimes),
          ),
        for (final minute in meal.times)
          ListTile(
            contentPadding: EdgeInsets.zero,
            leading: const Icon(Icons.schedule),
            title: Text(Strings.clockTime(minute)),
            trailing: IconButton(
              icon: const Icon(Icons.close),
              tooltip: Strings.removeReminderTime(Strings.clockTime(minute)),
              onPressed: off
                  ? null
                  : () => _changeMeal(
                      meal.copyWith(
                        times: [
                          for (final time in meal.times)
                            if (time != minute) time,
                        ],
                      ),
                    ),
            ),
          ),
        if (_timesError != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            // Read out by VoiceOver as soon as it appears.
            child: Semantics(
              liveRegion: true,
              child: Text(
                _timesError!,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          ),
        const SizedBox(height: 8),
        Align(
          alignment: Alignment.centerLeft,
          child: OutlinedButton.icon(
            onPressed: off ? null : () => _addMealTime(meal),
            icon: const Icon(Icons.add),
            label: const Text(Strings.addReminderTime),
          ),
        ),
      ],
    );
  }

  // The daily check.

  void _changeDailyCheck(int? minuteOfDay) =>
      _apply(() => _service.saveDailyCheckTime(minuteOfDay));

  /// Turning it on opens the time picker; leaving that without a time leaves
  /// the reminder off.
  Future<void> _turnDailyCheckOn() async {
    final picked = await _pickMinute(9 * 60);
    if (picked == null || !mounted) return;
    _changeDailyCheck(picked);
  }

  Future<void> _pickDailyCheckTime(int current) async {
    final picked = await _pickMinute(current);
    if (picked == null || !mounted) return;
    _changeDailyCheck(picked);
  }

  Widget _dailyCheckSection(int? minute) {
    final off = _saving;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: const Text(Strings.dailyCheckRemindersLabel),
          value: minute != null,
          onChanged: off
              ? null
              : (value) =>
                    value ? _turnDailyCheckOn() : _changeDailyCheck(null),
        ),
        if (minute != null) ...[
          const SizedBox(height: 8),
          EntryPickerField(
            label: Strings.dailyCheckReminderTimeLabel,
            value: Strings.clockTime(minute),
            icon: Icons.schedule,
            onTap: off ? null : () => _pickDailyCheckTime(minute),
          ),
        ],
        const SizedBox(height: 8),
        const Text(Strings.dailyCheckReminderHelp),
      ],
    );
  }

  Widget _declinedNotice() => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: Semantics(
      liveRegion: true,
      child: Card(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                Strings.notificationsOff,
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 8),
              const Text(Strings.notificationsOffHelp),
            ],
          ),
        ),
      ),
    ),
  );

  Widget _body(Reminders reminders) => SafeArea(
    child: SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Text(Strings.remindersHelp),
          if (!_service.isAvailable) ...[
            const SizedBox(height: 16),
            const Text(Strings.remindersUnavailable),
          ] else ...[
            if (_declined) _declinedNotice(),
            const SizedBox(height: 16),
            _waterSection(reminders.water),
            const Divider(height: 40),
            _mealSection(reminders.meal),
            const Divider(height: 40),
            StreamBuilder<int?>(
              stream: _dailyCheckTime,
              builder: (context, snapshot) => _dailyCheckSection(snapshot.data),
            ),
            if (_saveFailed)
              Padding(
                padding: const EdgeInsets.only(top: 16),
                // Read out by VoiceOver as soon as it appears.
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    Strings.saveFailed,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
          ],
        ],
      ),
    ),
  );

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.remindersTitle)),
      body: StreamBuilder<Reminders>(
        stream: _reminders,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text(Strings.openDataFailed));
          }
          final reminders = snapshot.data;
          // Nothing yet: the first result takes only a moment.
          if (reminders == null) return const SizedBox.shrink();
          return _body(reminders);
        },
      ),
    );
  }
}
