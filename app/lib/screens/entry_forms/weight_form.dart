import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../services/validation.dart';
import '../../strings.dart';
import 'entry_form_fields.dart';
import 'form_save.dart';

/// Records a body weight in kg (FR-40). With [WeightForm.edit] it changes a
/// saved one instead (FR-53).
///
/// Closes with the `local_date` of the saved weight, or with nothing if the
/// user leaves without saving.
class WeightForm extends StatefulWidget {
  /// A new weight, on the [day] the dashboard was showing.
  const WeightForm({super.key, required DateTime this.day})
    : measurement = null;

  /// Changes the saved [measurement].
  const WeightForm.edit({
    super.key,
    required WeightMeasurement this.measurement,
  }) : day = null;

  /// The day of a new weight, as midnight UTC (see `DateHeader`).
  final DateTime? day;

  /// The weight being changed.
  final WeightMeasurement? measurement;

  @override
  State<WeightForm> createState() => _WeightFormState();
}

class _WeightFormState extends State<WeightForm>
    with FormSave<WeightForm>, EntryFormFields<WeightForm> {
  final _weight = TextEditingController();

  String? _weightError;

  @override
  void fillFields() {
    final measurement = widget.measurement;
    if (measurement == null) {
      startNewRecord(widget.day!);
      return;
    }
    startSavedRecord(
      occurredAtUtc: measurement.occurredAtUtc,
      utcOffsetMin: measurement.utcOffsetMin,
      notes: measurement.notes,
    );
    _weight.text = Strings.plainNumber(measurement.weightKg);
  }

  @override
  void dispose() {
    _weight.dispose();
    super.dispose();
  }

  void _save() {
    final weightError = Validation.weight(_weight.text);
    setState(() => _weightError = weightError);
    // Checked even if the weight is wrong, so that all messages show.
    final entered = enteredTime;
    final timeAndNotesOk = checkTimeAndNotes(entered);
    if (!timeAndNotesOk || weightError != null) return;
    final measurement = widget.measurement;
    final weightKg = Validation.parseNumber(_weight.text)!;
    final notes = notesController.text;
    saveAndClose(() async {
      final weight = services.weight;
      final saved = measurement == null
          ? await weight.save(
              enteredTime: entered,
              weightKg: weightKg,
              notes: notes,
            )
          : await weight.update(
              measurement.id,
              enteredTime: entered,
              weightKg: weightKg,
              notes: notes,
            );
      return saved.localDate;
    });
  }

  @override
  Widget build(BuildContext context) {
    return entryForm(
      title: Strings.typeWeight,
      onSave: _save,
      fields: [
        EntryTextField(
          controller: _weight,
          label: Strings.weightLabel,
          suffixText: Strings.unitKg,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: _weightError,
          onChanged: () {
            if (_weightError != null) setState(() => _weightError = null);
          },
        ),
      ],
    );
  }
}
