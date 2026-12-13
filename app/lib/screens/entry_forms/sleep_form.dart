import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../services/record_time.dart';
import '../../services/validation.dart';
import '../../strings.dart';
import 'entry_form_fields.dart';
import 'form_save.dart';

/// Records a sleep by when it began and ended (FR-39). With [SleepForm.edit] it
/// changes a saved one instead (FR-53).
///
/// The record's own date and time are those of the end: that is the day it
/// belongs to, and what must not be in the future (DESIGN §6.4, SPEC §10.1).
///
/// Closes with the `local_date` of the saved record, or with nothing if the
/// user leaves without saving.
class SleepForm extends StatefulWidget {
  /// A new record that ends on the [day] the dashboard was showing.
  const SleepForm({super.key, required DateTime this.day}) : record = null;

  /// Changes the saved [record].
  const SleepForm.edit({super.key, required SleepRecord this.record})
    : day = null;

  /// The wake-up day of a new record, as midnight UTC (see `DateHeader`).
  final DateTime? day;

  /// The record being changed.
  final SleepRecord? record;

  @override
  State<SleepForm> createState() => _SleepFormState();
}

class _SleepFormState extends State<SleepForm>
    with FormSave<SleepForm>, EntryFormFields<SleepForm> {
  /// The start date, once the user has chosen one (or as it was saved).
  DateTime? _chosenStartDate;

  /// The start time. A new record has none until the user sets it.
  TimeOfDay? _startTime;

  String? _startError;

  @override
  void fillFields() {
    final record = widget.record;
    if (record == null) {
      startNewRecord(widget.day!, wholeMinute: true);
      return;
    }
    startSavedRecord(
      occurredAtUtc: record.endUtc,
      utcOffsetMin: record.endUtcOffsetMin,
      notes: record.notes,
    );
    final start = wallTimeOf(record.occurredAtUtc, record.utcOffsetMin);
    _chosenStartDate = start;
    _startTime = TimeOfDay.fromDateTime(start);
  }

  /// Until the user chooses a start date, it follows from the times: a start
  /// later in the day than the end was on the day before. With no start time
  /// yet, the day before is shown.
  DateTime get _startDate {
    final chosen = _chosenStartDate;
    if (chosen != null) return chosen;
    final end = enteredTime;
    final start = _startTime;
    final sameDay =
        start != null &&
        start.hour * 60 + start.minute <= end.hour * 60 + end.minute;
    return DateTime.utc(end.year, end.month, end.day - (sameDay ? 0 : 1));
  }

  /// When the sleep began, or null while there is no start time.
  DateTime? get _start {
    final time = _startTime;
    if (time == null) return null;
    final date = _startDate;
    return DateTime.utc(
      date.year,
      date.month,
      date.day,
      time.hour,
      time.minute,
    );
  }

  Future<void> _pickStartDate() async {
    final picked = await pickDay(_startDate);
    if (picked == null || !mounted) return;
    // "OK" chooses the date, also if it is the one already shown: it must not
    // move when a time is set afterwards.
    setState(() {
      _chosenStartDate = DateTime.utc(picked.year, picked.month, picked.day);
    });
    clearTimeError();
  }

  Future<void> _pickStartTime() async {
    final picked = await pickTimeOfDay(_start ?? enteredTime);
    if (picked == null || !mounted) return;
    setState(() {
      _startTime = picked;
      _startError = null;
    });
    clearTimeError();
  }

  /// The moment [entered] stands for. A saved time that is left as it was keeps
  /// its saved moment, as the repository does: the phone may be in another time
  /// zone by now.
  int _momentOf(DateTime entered, {int? savedUtc, int? savedOffsetMin}) {
    final unchanged =
        savedUtc != null &&
        isSameMinute(entered, wallTimeOf(savedUtc, savedOffsetMin!));
    return unchanged ? savedUtc : momentOf(entered, services.clock);
  }

  void _save() {
    final start = _start;
    setState(() => _startError = Validation.requiredValue(start));
    // Checked even without a start time, so that all messages show.
    final end = enteredTime;
    final timeAndNotesOk = checkTimeAndNotes(end);
    if (start == null) return;
    final record = widget.record;
    final startUtc = _momentOf(
      start,
      savedUtc: record?.occurredAtUtc,
      savedOffsetMin: record?.utcOffsetMin,
    );
    final endUtc = _momentOf(
      end,
      savedUtc: record?.endUtc,
      savedOffsetMin: record?.endUtcOffsetMin,
    );
    final spanError = Validation.sleepSpan(startUtc, endUtc);
    if (spanError != null) addTimeError(spanError);
    if (!timeAndNotesOk || spanError != null) return;
    final notes = notesController.text;
    saveAndClose(() async {
      final sleep = services.sleep;
      final others = await sleep.overlapping(
        startUtc,
        endUtc,
        exceptId: record?.id,
      );
      final overlapError = Validation.sleepOverlap(startUtc, endUtc, [
        for (final other in others)
          (startUtc: other.occurredAtUtc, endUtc: other.endUtc),
      ]);
      if (overlapError != null) {
        if (mounted) addTimeError(overlapError);
        return null;
      }
      final saved = record == null
          ? await sleep.save(enteredStart: start, enteredEnd: end, notes: notes)
          : await sleep.update(
              record.id,
              enteredStart: start,
              enteredEnd: end,
              notes: notes,
            );
      return saved.localDate;
    });
  }

  @override
  Widget build(BuildContext context) {
    final start = _start;
    return entryForm(
      title: Strings.typeSleep,
      dateLabel: Strings.wakeDateLabel,
      timeLabel: Strings.wakeTimeLabel,
      onSave: _save,
      // The sleep began before it ended, so its fields come first.
      fieldsBeforeTime: [
        EntryPickerField(
          label: Strings.sleepDateLabel,
          value: Strings.day(_startDate),
          icon: Icons.calendar_today_outlined,
          onTap: saving ? null : _pickStartDate,
        ),
        const SizedBox(height: 16),
        EntryPickerField(
          label: Strings.sleepTimeLabel,
          value: start == null ? null : Strings.timeOfDay(start),
          icon: Icons.schedule,
          errorText: _startError,
          onTap: saving ? null : _pickStartTime,
        ),
        const SizedBox(height: 24),
      ],
      fields: const [],
    );
  }
}
