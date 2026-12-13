import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../services/record_time.dart';
import '../../services/validation.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../dashboard/date_header.dart';
import 'form_save.dart';

/// Logs water: one tap on a quick amount, or a typed amount and Save (FR-37).
/// With [WaterForm.edit] it changes a saved entry instead (FR-53).
///
/// Closes with the `local_date` of the saved entry, or with nothing if the
/// user leaves without saving.
class WaterForm extends StatefulWidget {
  /// A new entry, on the [day] the dashboard was showing.
  const WaterForm({super.key, required DateTime this.day}) : entry = null;

  /// Changes the saved [entry].
  const WaterForm.edit({super.key, required WaterIntake this.entry})
    : day = null;

  /// The amounts of the quick-add buttons, in ml.
  static const quickAmountsMl = [250, 500];

  /// The day of a new entry, as midnight UTC (see [DateHeader]).
  final DateTime? day;

  /// The entry being changed.
  final WaterIntake? entry;

  @override
  State<WaterForm> createState() => _WaterFormState();
}

class _WaterFormState extends State<WaterForm> with FormSave<WaterForm> {
  final _amount = TextEditingController();
  final _notes = TextEditingController();

  late AppServices _services;

  /// The date and time in the form, as a wall time.
  DateTime? _entered;

  /// Whether a new entry's form was opened for today.
  bool _openedForToday = false;

  /// Whether the user picked another date or a time.
  bool _timeChosen = false;

  /// Whether the user set or confirmed the time (needed on other days).
  bool _timeConfirmed = false;

  String? _timeError;
  String? _amountError;
  String? _notesError;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _services = ServicesScope.of(context);
    if (_entered != null) return;
    final entry = widget.entry;
    if (entry == null) {
      _startNew(widget.day!);
    } else {
      _startEdit(entry);
    }
  }

  /// The date is the dashboard's day, the time is the time now (AC-03.2).
  void _startNew(DateTime day) {
    final now = _services.clock.localNow();
    _openedForToday = localDateOf(day) == localDateOf(now);
    _entered = DateTime.utc(
      day.year,
      day.month,
      day.day,
      now.hour,
      now.minute,
      now.second,
      now.millisecond,
    );
  }

  /// Everything as it was saved.
  void _startEdit(WaterIntake entry) {
    _entered = wallTimeOf(entry.occurredAtUtc, entry.utcOffsetMin);
    // The user gave this time before, so it needs no confirming.
    _timeConfirmed = true;
    // Without a thousands separator: "1,500" would be read as 1.5.
    _amount.text = entry.amountMl.toString();
    _notes.text = entry.notes ?? '';
  }

  @override
  void dispose() {
    _amount.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final entered = _entered!;
    // The picker works with local dates.
    DateTime local(DateTime date) => DateTime(date.year, date.month, date.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: local(entered),
      firstDate: local(DateHeader.firstDay),
      lastDate: local(DateHeader.lastDay),
      currentDate: local(_services.clock.localNow()),
    );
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
    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(entered),
      // The 24-hour clock, as everywhere else in the app.
      builder: (context, picker) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: picker!,
      ),
    );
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

  /// A quick amount is saved at once, without the Save button (AC-16.1).
  void _quickAdd(int amountMl) {
    // Unless the user chose a day or time, it means "just now", not the moment
    // the form was opened.
    final entered = _openedForToday && !_timeChosen
        ? _services.clock.localNow()
        : _entered!;
    setState(() => _amountError = null);
    _save(entered, amountMl);
  }

  void _saveTypedAmount() {
    final error = Validation.waterAmount(_amount.text);
    setState(() => _amountError = error);
    // Checked even if the amount is wrong, so that both messages show.
    _save(
      _entered!,
      error == null ? Validation.parseNumber(_amount.text)!.round() : null,
    );
  }

  /// Saves [amountMl] at [entered], unless the time or the notes are refused
  /// or there is no valid amount.
  void _save(DateTime entered, int? amountMl) {
    final entry = widget.entry;
    // A saved time that is left as it was is not stored again, so it is not
    // checked again either. After travelling to another time zone it could
    // look like a time in the future.
    final keepsTime =
        entry != null &&
        isSameMinute(
          entered,
          wallTimeOf(entry.occurredAtUtc, entry.utcOffsetMin),
        );
    final timeError = keepsTime
        ? null
        : Validation.eventTime(
            entered,
            confirmed: _timeConfirmed,
            clock: _services.clock,
          );
    final notes = _notes.text;
    final notesError = Validation.notes(notes);
    setState(() {
      _timeError = timeError;
      _notesError = notesError;
    });
    if (timeError != null || notesError != null || amountMl == null) return;
    saveAndClose(() async {
      final water = _services.water;
      final saved = entry == null
          ? await water.save(
              enteredTime: entered,
              amountMl: amountMl,
              notes: notes,
            )
          : await water.update(
              entry.id,
              enteredTime: entered,
              amountMl: amountMl,
              notes: notes,
            );
      return saved.localDate;
    });
  }

  @override
  Widget build(BuildContext context) {
    final entered = _entered!;
    return stayWhileSaving(
      Scaffold(
        appBar: AppBar(title: const Text(Strings.typeWater)),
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
                _PickerField(
                  label: Strings.dateLabel,
                  value: Strings.day(entered),
                  icon: Icons.calendar_today_outlined,
                  onTap: saving ? null : _pickDate,
                ),
                const SizedBox(height: 16),
                _PickerField(
                  label: Strings.timeLabel,
                  value: Strings.timeOfDay(entered),
                  icon: Icons.schedule,
                  errorText: _timeError,
                  onTap: saving ? null : _pickTime,
                ),
                const SizedBox(height: 24),
                // Quick amounts add a new entry, so editing has none.
                if (widget.entry == null) ...[
                  Text(
                    Strings.waterQuickAdd,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 12,
                    runSpacing: 8,
                    children: [
                      for (final amountMl in WaterForm.quickAmountsMl)
                        FilledButton.tonal(
                          onPressed: saving ? null : () => _quickAdd(amountMl),
                          child: Text(Strings.waterAmount(amountMl)),
                        ),
                    ],
                  ),
                  const SizedBox(height: 24),
                ],
                TextField(
                  controller: _amount,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  decoration: InputDecoration(
                    labelText: widget.entry == null
                        ? Strings.waterOtherAmount
                        : Strings.amountLabel,
                    suffixText: Strings.unitMl,
                    errorText: _amountError,
                    errorMaxLines: 3,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) {
                    if (_amountError != null) {
                      setState(() => _amountError = null);
                    }
                  },
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _notes,
                  textCapitalization: TextCapitalization.sentences,
                  // Grows with the text.
                  minLines: 2,
                  maxLines: 6,
                  decoration: InputDecoration(
                    labelText: Strings.notesLabel,
                    alignLabelWithHint: true,
                    errorText: _notesError,
                    errorMaxLines: 3,
                    border: const OutlineInputBorder(),
                  ),
                  onChanged: (_) {
                    if (_notesError != null) {
                      setState(() => _notesError = null);
                    }
                  },
                ),
                const SizedBox(height: 16),
                saveFailedMessage(context),
                FilledButton(
                  onPressed: saving ? null : _saveTypedAmount,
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

/// A field that is filled by tapping it and choosing, not by typing.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.errorText,
  });

  final String label;
  final String value;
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
            decoration: InputDecoration(
              labelText: label,
              errorText: errorText,
              errorMaxLines: 3,
              suffixIcon: Icon(icon),
              border: const OutlineInputBorder(),
            ),
            child: Text(value),
          ),
        ),
      ),
    );
  }
}
