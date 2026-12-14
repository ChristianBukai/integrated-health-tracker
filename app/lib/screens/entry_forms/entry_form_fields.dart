import 'package:flutter/material.dart';

import '../../services/record_time.dart';
import '../../services/validation.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../dashboard/date_header.dart';
import 'form_save.dart';

/// What every entry form has: the date and time, the notes, their rules
/// (SPEC §9.1, §10.1) and the layout around the form's own fields.
mixin EntryFormFields<T extends StatefulWidget> on State<T>, FormSave<T> {
  late AppServices services;

  final notesController = TextEditingController();

  /// The date and time in the form, as a wall time.
  DateTime? _entered;

  /// The time of the record being edited, as it was saved.
  DateTime? _savedTime;

  /// Whether a new record's form was opened for today.
  bool _openedForToday = false;

  /// Whether the user picked another date or a time.
  bool _timeChosen = false;

  /// Whether the user set or confirmed the time (needed on other days).
  bool _timeConfirmed = false;

  String? _timeError;
  String? _notesError;

  /// Called once, when [services] are there: the form sets up its fields, with
  /// [startNewRecord] or [startSavedRecord].
  void fillFields();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    services = ServicesScope.of(context);
    if (_entered == null) fillFields();
  }

  @override
  void dispose() {
    notesController.dispose();
    super.dispose();
  }

  /// The date is [day], the dashboard's day, and the time is the time now
  /// (AC-03.2). With [wholeMinute] the seconds are left off, for a form whose
  /// time is compared with other times.
  void startNewRecord(DateTime day, {bool wholeMinute = false}) {
    final now = services.clock.localNow();
    _openedForToday = localDateOf(day) == localDateOf(now);
    _entered = DateTime.utc(
      day.year,
      day.month,
      day.day,
      now.hour,
      now.minute,
      wholeMinute ? 0 : now.second,
      wholeMinute ? 0 : now.millisecond,
    );
  }

  /// The date, time and notes of a saved record, as they were saved.
  void startSavedRecord({
    required int occurredAtUtc,
    required int utcOffsetMin,
    required String? notes,
  }) {
    _entered = _savedTime = wallTimeOf(occurredAtUtc, utcOffsetMin);
    // The user gave this time before, so it needs no confirming.
    _timeConfirmed = true;
    notesController.text = notes ?? '';
  }

  /// The date and time shown in the form.
  DateTime get enteredTime => _entered!;

  /// The time of a record saved without the Save button. Unless the user chose
  /// a day or time, it means "just now", not the moment the form was opened.
  DateTime get timeOfQuickEntry =>
      _openedForToday && !_timeChosen ? services.clock.localNow() : _entered!;

  /// Whether [entered] and the notes are accepted. Shows the message next to
  /// whichever is not.
  bool checkTimeAndNotes(DateTime entered) {
    // A saved time that is left as it was is not stored again, so it is not
    // checked again either. After travelling to another time zone it could
    // look like a time in the future.
    final saved = _savedTime;
    final timeError = saved != null && isSameMinute(entered, saved)
        ? null
        : Validation.eventTime(
            entered,
            confirmed: _timeConfirmed,
            clock: services.clock,
          );
    final notesError = Validation.notes(notesController.text);
    setState(() {
      _timeError = timeError;
      _notesError = notesError;
    });
    return timeError == null && notesError == null;
  }

  /// Shows [message] under the time, unless one is there already.
  void addTimeError(String message) => setState(() => _timeError ??= message);

  /// Takes the message under the time away, when the user changes something it
  /// was about.
  void clearTimeError() => setState(() => _timeError = null);

  /// Lets the user choose a date, starting at [shown]. Null if they choose
  /// none.
  Future<DateTime?> pickDay(DateTime shown) {
    // The picker works with local dates.
    DateTime local(DateTime date) => DateTime(date.year, date.month, date.day);
    return showDatePicker(
      context: context,
      // It must be one of the days that can be chosen.
      initialDate: local(
        shown.isBefore(DateHeader.firstDay) ? DateHeader.firstDay : shown,
      ),
      firstDate: local(DateHeader.firstDay),
      lastDate: local(DateHeader.lastDay),
      currentDate: local(services.clock.localNow()),
    );
  }

  /// Lets the user choose a time of day, starting at [shown]. Null if they
  /// choose none.
  Future<TimeOfDay?> pickTimeOfDay(DateTime shown) => showTimePicker(
    context: context,
    initialTime: TimeOfDay.fromDateTime(shown),
    // The 24-hour clock, as everywhere else in the app.
    builder: (context, picker) => MediaQuery(
      data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
      child: picker!,
    ),
  );

  Future<void> _pickDate() async {
    final entered = _entered!;
    final picked = await pickDay(entered);
    if (picked == null || !mounted) return;
    if (localDateOf(picked) == localDateOf(entered)) return;
    setState(() {
      _entered = DateTime.utc(
        picked.year,
        picked.month,
        picked.day,
        entered.hour,
        entered.minute,
      );
      _timeChosen = true;
      _timeError = null;
    });
  }

  Future<void> _pickTime() async {
    final entered = _entered!;
    final picked = await pickTimeOfDay(entered);
    if (picked == null || !mounted) return;
    // "OK" confirms the time, whether or not it was changed.
    setState(() {
      _entered = DateTime.utc(
        entered.year,
        entered.month,
        entered.day,
        picked.hour,
        picked.minute,
      );
      _timeChosen = true;
      _timeConfirmed = true;
      _timeError = null;
    });
  }

  /// The whole form: date and time, the form's own [fields], the notes and
  /// Save. Fields that belong above the date are [fieldsBeforeTime].
  Widget entryForm({
    required String title,
    required List<Widget> fields,
    required VoidCallback onSave,
    String dateLabel = Strings.dateLabel,
    String timeLabel = Strings.timeLabel,
    List<Widget> fieldsBeforeTime = const [],
  }) {
    final entered = _entered!;
    return stayWhileSaving(
      Scaffold(
        appBar: AppBar(title: Text(title)),
        body: SafeArea(
          child: SingleChildScrollView(
            // The iPhone's number pad has no key to close it. Dragging does,
            // even when everything fits on the screen.
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                ...fieldsBeforeTime,
                EntryPickerField(
                  label: dateLabel,
                  value: Strings.day(entered),
                  icon: Icons.calendar_today_outlined,
                  onTap: saving ? null : _pickDate,
                ),
                const SizedBox(height: 16),
                EntryPickerField(
                  label: timeLabel,
                  value: Strings.timeOfDay(entered),
                  icon: Icons.schedule,
                  errorText: _timeError,
                  onTap: saving ? null : _pickTime,
                ),
                const SizedBox(height: 24),
                ...fields,
                const SizedBox(height: 16),
                EntryTextField(
                  controller: notesController,
                  label: Strings.notesLabel,
                  errorText: _notesError,
                  onChanged: () {
                    if (_notesError != null) {
                      setState(() => _notesError = null);
                    }
                  },
                  textCapitalization: TextCapitalization.sentences,
                  // Grows with the text.
                  minLines: 2,
                  maxLines: 6,
                ),
                const SizedBox(height: 16),
                saveFailedMessage(context),
                FilledButton(
                  onPressed: saving ? null : onSave,
                  child: const Text(Strings.save),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A field the user types in, with its message underneath.
class EntryTextField extends StatelessWidget {
  const EntryTextField({
    super.key,
    required this.controller,
    required this.label,
    required this.errorText,
    required this.onChanged,
    this.suffixText,
    this.helperText,
    this.keyboardType,
    this.textCapitalization = TextCapitalization.none,
    this.minLines,
    this.maxLines = 1,
  });

  final TextEditingController controller;
  final String label;
  final String? errorText;

  /// Lets the form take its message away once the user types.
  final VoidCallback onChanged;

  /// The unit, after the typed value.
  final String? suffixText;

  /// An explanation under the field. A message takes its place.
  final String? helperText;
  final TextInputType? keyboardType;
  final TextCapitalization textCapitalization;
  final int? minLines;
  final int maxLines;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      textCapitalization: textCapitalization,
      minLines: minLines,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label,
        alignLabelWithHint: maxLines > 1,
        suffixText: suffixText,
        helperText: helperText,
        helperMaxLines: 4,
        errorText: errorText,
        // Room for the longest message at large text sizes.
        errorMaxLines: 10,
        border: const OutlineInputBorder(),
      ),
      onChanged: (_) => onChanged(),
    );
  }
}

/// A field that is filled by tapping it and choosing, not by typing.
class EntryPickerField extends StatelessWidget {
  const EntryPickerField({
    super.key,
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.errorText,
  });

  final String label;

  /// Null while nothing is chosen.
  final String? value;
  final IconData icon;
  final VoidCallback? onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    // Read by VoiceOver as one button.
    return MergeSemantics(
      child: Semantics(
        button: true,
        child: InkWell(
          onTap: onTap,
          child: InputDecorator(
            isEmpty: value == null,
            decoration: InputDecoration(
              labelText: label,
              errorText: errorText,
              errorMaxLines: 3,
              suffixIcon: Icon(icon),
              border: const OutlineInputBorder(),
            ),
            child: Text(value ?? ''),
          ),
        ),
      ),
    );
  }
}

/// One of a few choices, each shown as a button.
class EntryChoiceField extends StatelessWidget {
  const EntryChoiceField({
    super.key,
    required this.label,
    required this.choices,
    required this.selected,
    required this.onSelected,
    this.errorText,
  });

  final String label;

  /// The stored value of each choice, and the name shown for it.
  final Map<String, String> choices;

  /// The stored value of the choice made, or null.
  final String? selected;

  /// Null while the choices are off.
  final void Function(String value, bool selected)? onSelected;

  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final onSelected = this.onSelected;
    return InputDecorator(
      decoration: InputDecoration(
        labelText: label,
        errorText: errorText,
        errorMaxLines: 3,
        border: const OutlineInputBorder(),
      ),
      child: Wrap(
        spacing: 8,
        runSpacing: 4,
        children: [
          for (final MapEntry(key: value, value: name) in choices.entries)
            ChoiceChip(
              label: Text(name),
              selected: value == selected,
              onSelected: onSelected == null
                  ? null
                  : (nowSelected) => onSelected(value, nowSelected),
            ),
        ],
      ),
    );
  }
}
