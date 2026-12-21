import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../models/nutrient_totals.dart';
import '../../services/validation.dart';
import '../../strings.dart';
import '../settings/saved_supplements_screen.dart';
import 'entry_form_fields.dart';
import 'form_save.dart';

/// Records a supplement or vitamin (FR-42). With [SupplementForm.edit] it
/// changes a saved one instead (FR-53).
///
/// A new record's fields start empty. The app never suggests or fills in a
/// supplement, an amount or a unit (AC-20.3). Only the user's own choice of a
/// saved supplement ("Use saved supplement", FR-43) fills them in, together with
/// the micronutrients of one piece that the saved supplement holds (DESIGN
/// §6.8). Those belong to that product: changing the name or the unit removes
/// them (AC-21.9), and the form lists the ones that will be counted.
///
/// Closes with the `local_date` of the saved record, or with nothing if the
/// user leaves without saving.
class SupplementForm extends StatefulWidget {
  /// A new record, on the [day] the dashboard was showing.
  const SupplementForm({super.key, required DateTime this.day}) : intake = null;

  /// Changes the saved [intake].
  const SupplementForm.edit({super.key, required SupplementIntake this.intake})
    : day = null;

  /// The day of a new record, as midnight UTC (see `DateHeader`).
  final DateTime? day;

  /// The record being changed.
  final SupplementIntake? intake;

  @override
  State<SupplementForm> createState() => _SupplementFormState();
}

class _SupplementFormState extends State<SupplementForm>
    with FormSave<SupplementForm>, EntryFormFields<SupplementForm> {
  final _name = TextEditingController();
  final _amount = TextEditingController();
  final _unit = TextEditingController();

  String? _nameError;
  String? _amountError;
  String? _unitError;

  /// The micronutrients of one piece that will be saved with the record, and
  /// the name and unit (trimmed) of the product they belong to.
  var _nutrients = const <Nutrient, double>{};
  var _nutrientsName = '';
  var _nutrientsUnit = '';

  @override
  void fillFields() {
    final intake = widget.intake;
    if (intake == null) {
      startNewRecord(widget.day!);
      return;
    }
    startSavedRecord(
      occurredAtUtc: intake.occurredAtUtc,
      utcOffsetMin: intake.utcOffsetMin,
      notes: intake.notes,
    );
    _name.text = intake.name;
    final amount = intake.amount;
    _amount.text = amount == null ? '' : Strings.plainNumber(amount);
    _unit.text = intake.amountUnit ?? '';
    _keepNutrients(PieceNutrients.ofIntake(intake), intake.name, _unit.text);
  }

  /// Holds [nutrients] for the product with this name and unit.
  void _keepNutrients(
    Map<Nutrient, double> nutrients,
    String name,
    String? unit,
  ) {
    _nutrients = nutrients;
    _nutrientsName = name.trim();
    _nutrientsUnit = (unit ?? '').trim();
  }

  /// Removes the micronutrients once the name or the unit is not that of the
  /// product they came from. Changing the amount keeps them (AC-21.9).
  void _dropForeignNutrients() {
    if (_nutrients.isEmpty) return;
    if (_name.text.trim() == _nutrientsName &&
        _unit.text.trim() == _nutrientsUnit) {
      return;
    }
    _nutrients = const {};
    // The amount was only required because of those values.
    if (_amountError == Strings.fieldRequired) _amountError = null;
  }

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _unit.dispose();
    super.dispose();
  }

  /// Copies the name, amount and unit of a saved supplement into the form
  /// (AC-21.2). Nothing links the record to the saved supplement afterwards,
  /// and every field can still be changed.
  Future<void> _useSavedSupplement() async {
    final picked = await Navigator.of(context).push(
      MaterialPageRoute<SavedSupplement>(
        builder: (context) => const SavedSupplementPicker(),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      _name.text = picked.name;
      final amount = picked.defaultAmount;
      _amount.text = amount == null ? '' : Strings.plainNumber(amount);
      _unit.text = picked.defaultUnit ?? '';
      _keepNutrients(
        PieceNutrients.ofSaved(picked),
        picked.name,
        picked.defaultUnit,
      );
      _nameError = null;
      _amountError = null;
      _unitError = null;
    });
  }

  void _save() {
    final nameError = Validation.requiredName(_name.text);
    // The amount is what the micronutrients are multiplied by.
    final amountError = Validation.supplementAmount(
      _amount.text,
      hasNutrients: _nutrients.isNotEmpty,
    );
    final unitError = Validation.optionalUnit(_unit.text);
    setState(() {
      _nameError = nameError;
      _amountError = amountError;
      _unitError = unitError;
    });
    // Checked even if a field above is wrong, so that all messages show.
    final entered = enteredTime;
    final timeAndNotesOk = checkTimeAndNotes(entered);
    if (!timeAndNotesOk ||
        nameError != null ||
        amountError != null ||
        unitError != null) {
      return;
    }
    final intake = widget.intake;
    final name = _name.text;
    // Null if the field is empty.
    final amount = Validation.parseNumber(_amount.text);
    final unit = _unit.text;
    final nutrients = _nutrients;
    final notes = notesController.text;
    saveAndClose(() async {
      final supplement = services.supplement;
      final saved = intake == null
          ? await supplement.save(
              enteredTime: entered,
              name: name,
              amount: amount,
              amountUnit: unit,
              nutrients: nutrients,
              notes: notes,
            )
          : await supplement.update(
              intake.id,
              enteredTime: entered,
              name: name,
              amount: amount,
              amountUnit: unit,
              nutrients: nutrients,
              notes: notes,
            );
      return saved.localDate;
    });
  }

  @override
  Widget build(BuildContext context) {
    return entryForm(
      title: Strings.typeSupplement,
      onSave: _save,
      fields: [
        // Only for a new record: a saved one is changed field by field.
        if (widget.intake == null) ...[
          OutlinedButton.icon(
            onPressed: saving ? null : _useSavedSupplement,
            icon: const Icon(Icons.bookmark_outline),
            label: const Text(Strings.useSavedSupplement),
          ),
          const SizedBox(height: 16),
        ],
        EntryTextField(
          controller: _name,
          label: Strings.supplementNameLabel,
          textCapitalization: TextCapitalization.sentences,
          errorText: _nameError,
          onChanged: () => setState(() {
            _nameError = null;
            _dropForeignNutrients();
          }),
        ),
        const SizedBox(height: 16),
        EntryTextField(
          controller: _amount,
          label: Strings.supplementAmountLabel,
          keyboardType: const TextInputType.numberWithOptions(decimal: true),
          errorText: _amountError,
          onChanged: () {
            if (_amountError != null) setState(() => _amountError = null);
          },
        ),
        const SizedBox(height: 16),
        EntryTextField(
          controller: _unit,
          label: Strings.supplementUnitLabel,
          errorText: _unitError,
          onChanged: () => setState(() {
            _unitError = null;
            _dropForeignNutrients();
          }),
        ),
        if (_nutrients.isNotEmpty) ...[
          const SizedBox(height: 16),
          Semantics(
            header: true,
            child: Text(
              Strings.supplementCountedTitle,
              style: Theme.of(context).textTheme.titleSmall,
            ),
          ),
          const SizedBox(height: 4),
          const Text(Strings.supplementCountedNote),
          const SizedBox(height: 8),
          for (final MapEntry(key: nutrient, value: perPiece)
              in _nutrients.entries)
            Text(Strings.supplementPieceLine(nutrient, perPiece)),
        ],
      ],
    );
  }
}
