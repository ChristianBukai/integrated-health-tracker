import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../services/validation.dart';
import '../../strings.dart';
import 'entry_form_fields.dart';
import 'form_save.dart';

/// Records an exercise session (FR-36). With [ExerciseForm.edit] it changes a
/// saved one instead (FR-53).
///
/// Closes with the `local_date` of the saved session, or with nothing if the
/// user leaves without saving.
class ExerciseForm extends StatefulWidget {
  /// A new session, on the [day] the dashboard was showing.
  const ExerciseForm({super.key, required DateTime this.day}) : session = null;

  /// Changes the saved [session].
  const ExerciseForm.edit({super.key, required ExerciseSession this.session})
    : day = null;

  /// The day of a new session, as midnight UTC (see `DateHeader`).
  final DateTime? day;

  /// The session being changed.
  final ExerciseSession? session;

  @override
  State<ExerciseForm> createState() => _ExerciseFormState();
}

class _ExerciseFormState extends State<ExerciseForm>
    with FormSave<ExerciseForm>, EntryFormFields<ExerciseForm> {
  final _customName = TextEditingController();
  final _duration = TextEditingController();

  /// Nothing is chosen for the user.
  String? _activityType;
  String? _intensity;

  String? _activityTypeError;
  String? _customNameError;
  String? _durationError;

  @override
  void fillFields() {
    final session = widget.session;
    if (session == null) {
      startNewRecord(widget.day!);
      return;
    }
    startSavedRecord(
      occurredAtUtc: session.occurredAtUtc,
      utcOffsetMin: session.utcOffsetMin,
      notes: session.notes,
    );
    _activityType = session.activityType;
    _customName.text = session.customName ?? '';
    _duration.text = session.durationMin.toString();
    _intensity = session.intensity;
  }

  @override
  void dispose() {
    _customName.dispose();
    _duration.dispose();
    super.dispose();
  }

  void _save() {
    final activityTypeError = Validation.requiredValue(_activityType);
    final customNameError = Validation.optionalName(_customName.text);
    final durationError = Validation.exerciseMinutes(_duration.text);
    setState(() {
      _activityTypeError = activityTypeError;
      _customNameError = customNameError;
      _durationError = durationError;
    });
    // Checked even if a field above is wrong, so that all messages show.
    final entered = enteredTime;
    final timeAndNotesOk = checkTimeAndNotes(entered);
    if (!timeAndNotesOk ||
        activityTypeError != null ||
        customNameError != null ||
        durationError != null) {
      return;
    }
    final session = widget.session;
    final activityType = _activityType!;
    final customName = _customName.text;
    final durationMin = Validation.parseNumber(_duration.text)!.toInt();
    final intensity = _intensity;
    final notes = notesController.text;
    saveAndClose(() async {
      final exercise = services.exercise;
      final saved = session == null
          ? await exercise.save(
              enteredTime: entered,
              activityType: activityType,
              durationMin: durationMin,
              customName: customName,
              intensity: intensity,
              notes: notes,
            )
          : await exercise.update(
              session.id,
              enteredTime: entered,
              activityType: activityType,
              durationMin: durationMin,
              customName: customName,
              intensity: intensity,
              notes: notes,
            );
      return saved.localDate;
    });
  }

  @override
  Widget build(BuildContext context) {
    return entryForm(
      title: Strings.typeExercise,
      timeLabel: Strings.startTimeLabel,
      onSave: _save,
      fields: [
        _ChoiceField(
          label: Strings.activityTypeLabel,
          choices: Strings.activityTypes,
          selected: _activityType,
          errorText: _activityTypeError,
          // One is required, so tapping the chosen one keeps it.
          onSelected: saving
              ? null
              : (value, selected) => setState(() {
                  _activityType = value;
                  _activityTypeError = null;
                }),
        ),
        const SizedBox(height: 16),
        EntryTextField(
          controller: _customName,
          label: Strings.customNameLabel,
          textCapitalization: TextCapitalization.sentences,
          errorText: _customNameError,
          onChanged: () {
            if (_customNameError != null) {
              setState(() => _customNameError = null);
            }
          },
        ),
        const SizedBox(height: 16),
        EntryTextField(
          controller: _duration,
          label: Strings.durationLabel,
          suffixText: Strings.unitMinutes,
          keyboardType: TextInputType.number,
          errorText: _durationError,
          onChanged: () {
            if (_durationError != null) setState(() => _durationError = null);
          },
        ),
        const SizedBox(height: 16),
        _ChoiceField(
          label: Strings.intensityLabel,
          choices: Strings.intensities,
          selected: _intensity,
          // Optional: tapping the chosen one again takes it away.
          onSelected: saving
              ? null
              : (value, selected) =>
                    setState(() => _intensity = selected ? value : null),
        ),
      ],
    );
  }
}

/// One of a few choices, each shown as a button.
class _ChoiceField extends StatelessWidget {
  const _ChoiceField({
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
