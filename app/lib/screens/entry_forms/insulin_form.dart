import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../services/validation.dart';
import '../../strings.dart';
import 'entry_form_fields.dart';
import 'form_save.dart';

/// Records an insulin event (FR-34). With [InsulinForm.edit] it changes a saved
/// one instead (FR-53).
///
/// A new event's fields start empty. The app never suggests, works out,
/// fills in or comments on an amount (FR-35, AC-14.4).
///
/// Closes with the `local_date` of the saved event, or with nothing if the
/// user leaves without saving.
class InsulinForm extends StatefulWidget {
  /// A new event, on the [day] the dashboard was showing.
  const InsulinForm({super.key, required DateTime this.day}) : event = null;

  /// Changes the saved [event].
  const InsulinForm.edit({super.key, required InsulinEvent this.event})
    : day = null;

  /// The day of a new event, as midnight UTC (see `DateHeader`).
  final DateTime? day;

  /// The event being changed.
  final InsulinEvent? event;

  @override
  State<InsulinForm> createState() => _InsulinFormState();
}

class _InsulinFormState extends State<InsulinForm>
    with FormSave<InsulinForm>, EntryFormFields<InsulinForm> {
  final _units = TextEditingController();
  final _insulinType = TextEditingController();

  String? _unitsError;
  String? _insulinTypeError;

  @override
  void fillFields() {
    final event = widget.event;
    if (event == null) {
      startNewRecord(widget.day!);
      return;
    }
    startSavedRecord(
      occurredAtUtc: event.occurredAtUtc,
      utcOffsetMin: event.utcOffsetMin,
      notes: event.notes,
    );
    _units.text = Strings.plainNumber(event.units);
    _insulinType.text = event.insulinType ?? '';
  }

  @override
  void dispose() {
    _units.dispose();
    _insulinType.dispose();
    super.dispose();
  }

  void _save() {
    final unitsError = Validation.insulinUnits(_units.text);
    final insulinTypeError = Validation.optionalName(_insulinType.text);
    setState(() {
      _unitsError = unitsError;
      _insulinTypeError = insulinTypeError;
    });
    // Checked even if a field above is wrong, so that all messages show.
    final entered = enteredTime;
    final timeAndNotesOk = checkTimeAndNotes(entered);
    if (!timeAndNotesOk || unitsError != null || insulinTypeError != null) {
      return;
    }
    final event = widget.event;
    final units = Validation.parseNumber(_units.text)!;
    final insulinType = _insulinType.text;
    final notes = notesController.text;
    saveAndClose(() async {
      final insulin = services.insulin;
      final saved = event == null
          ? await insulin.save(
              enteredTime: entered,
              units: units,
              insulinType: insulinType,
              notes: notes,
            )
          : await insulin.update(
              event.id,
              enteredTime: entered,
              units: units,
              insulinType: insulinType,
              notes: notes,
            );
      return saved.localDate;
    });
  }

  @override
  Widget build(BuildContext context) {
    return entryForm(
      title: Strings.typeInsulin,
      onSave: _save,
      fields: [
        EntryTextField(
          controller: _units,
          label: Strings.amountLabel,
          suffixText: Strings.unitUnits,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: _unitsError,
          onChanged: () {
            if (_unitsError != null) setState(() => _unitsError = null);
          },
        ),
        const SizedBox(height: 16),
        EntryTextField(
          controller: _insulinType,
          label: Strings.insulinTypeLabel,
          textCapitalization: TextCapitalization.sentences,
          errorText: _insulinTypeError,
          onChanged: () {
            if (_insulinTypeError != null) {
              setState(() => _insulinTypeError = null);
            }
          },
        ),
      ],
    );
  }
}
