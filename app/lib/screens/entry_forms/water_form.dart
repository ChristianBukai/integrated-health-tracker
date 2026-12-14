import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../services/units_formatter.dart';
import '../../services/validation.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import 'entry_form_fields.dart';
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

  /// The day of a new entry, as midnight UTC (see `DateHeader`).
  final DateTime? day;

  /// The entry being changed.
  final WaterIntake? entry;

  @override
  State<WaterForm> createState() => _WaterFormState();
}

class _WaterFormState extends State<WaterForm>
    with FormSave<WaterForm>, EntryFormFields<WaterForm> {
  final _amount = TextEditingController();

  String? _amountError;

  /// The unit the form was opened in. The amount is typed and read in it.
  late WaterUnit _unit;

  /// What the amount field was filled with, for a saved entry.
  String? _filledAmount;

  @override
  void fillFields() {
    _unit = UnitsScope.of(context).water;
    final entry = widget.entry;
    if (entry == null) {
      startNewRecord(widget.day!);
      return;
    }
    startSavedRecord(
      occurredAtUtc: entry.occurredAtUtc,
      utcOffsetMin: entry.utcOffsetMin,
      notes: entry.notes,
    );
    _amount.text = _filledAmount = UnitsFormatter.waterFieldText(
      entry.amountMl,
      _unit,
    );
  }

  @override
  void dispose() {
    _amount.dispose();
    super.dispose();
  }

  /// A quick amount is saved at once, without the Save button (AC-16.1).
  void _quickAdd(int amountMl) {
    final entered = timeOfQuickEntry;
    setState(() => _amountError = null);
    _save(entered, amountMl);
  }

  void _saveTypedAmount() {
    final entry = widget.entry;
    // An amount that is left as it was keeps its stored value: converting the
    // rounded figure back could change it.
    final unchanged = entry != null && _amount.text.trim() == _filledAmount;
    final error = unchanged
        ? null
        : Validation.waterAmount(_amount.text, unit: _unit);
    setState(() => _amountError = error);
    final int? amountMl;
    if (unchanged) {
      amountMl = entry.amountMl;
    } else if (error == null) {
      final typed = Validation.parseNumber(_amount.text)!;
      amountMl = UnitsFormatter.waterToMl(typed, _unit).round();
    } else {
      amountMl = null;
    }
    // Checked even if the amount is wrong, so that both messages show.
    _save(enteredTime, amountMl);
  }

  /// Saves [amountMl] at [entered], unless the time or the notes are refused
  /// or there is no valid amount.
  void _save(DateTime entered, int? amountMl) {
    if (!checkTimeAndNotes(entered) || amountMl == null) return;
    final entry = widget.entry;
    final notes = notesController.text;
    saveAndClose(() async {
      final water = services.water;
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
    return entryForm(
      title: Strings.typeWater,
      onSave: _saveTypedAmount,
      fields: [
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
                  child: Text(UnitsFormatter.water(amountMl, _unit)),
                ),
            ],
          ),
          const SizedBox(height: 24),
        ],
        EntryTextField(
          controller: _amount,
          label: widget.entry == null
              ? Strings.waterOtherAmount
              : Strings.amountLabel,
          suffixText: _unit.label,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: _amountError,
          onChanged: () {
            if (_amountError != null) setState(() => _amountError = null);
          },
        ),
      ],
    );
  }
}
