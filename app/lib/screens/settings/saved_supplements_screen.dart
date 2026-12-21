import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../data/repositories/repository_support.dart';
import '../../models/nutrient_totals.dart';
import '../../services/validation.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../entry_forms/entry_form_fields.dart';
import '../entry_forms/food_item_form.dart';
import '../entry_forms/form_save.dart';

/// Settings → Saved supplements: every saved supplement, to add, edit or delete
/// (FR-43, AC-21.1). Supplements already logged are not touched by any of it
/// (AC-21.3).
class SavedSupplementsScreen extends StatefulWidget {
  const SavedSupplementsScreen({super.key});

  @override
  State<SavedSupplementsScreen> createState() => _SavedSupplementsScreenState();
}

class _SavedSupplementsScreenState extends State<SavedSupplementsScreen> {
  bool _deleteFailed = false;

  void _open([SavedSupplement? savedSupplement]) {
    Navigator.of(context).push(
      MaterialPageRoute<String>(
        builder: (context) =>
            SavedSupplementForm(savedSupplement: savedSupplement),
      ),
    );
  }

  /// Deletes the saved supplement, but only after "Delete" in the dialog.
  Future<void> _delete(SavedSupplement savedSupplement) async {
    final repository = ServicesScope.of(context).savedSupplement;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        // Scrolls if large text does not fit.
        scrollable: true,
        title: const Text(Strings.deleteSavedSupplementTitle),
        content: const Text(Strings.deleteSavedSupplementMessage),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: const Text(Strings.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: const Text(Strings.delete),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;
    setState(() => _deleteFailed = false);
    try {
      await repository.delete(savedSupplement.id);
    } on SaveFailed {
      if (mounted) setState(() => _deleteFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.savedSupplementsTitle)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  const Text(Strings.savedSupplementsHelp),
                  const SizedBox(height: 12),
                  OutlinedButton.icon(
                    onPressed: _open,
                    icon: const Icon(Icons.add),
                    label: const Text(Strings.addSavedSupplement),
                  ),
                ],
              ),
            ),
            if (_deleteFailed)
              Padding(
                padding: const EdgeInsets.all(16),
                // Read out by VoiceOver as soon as it appears.
                child: Semantics(
                  liveRegion: true,
                  child: Text(
                    Strings.deleteFailed,
                    style: TextStyle(
                      color: Theme.of(context).colorScheme.error,
                    ),
                  ),
                ),
              ),
            Expanded(
              child: SavedSupplementList(
                onTap: _open,
                trailing: (savedSupplement) => IconButton(
                  tooltip: Strings.deleteSavedSupplement,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(savedSupplement),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Use saved supplement" on the supplement form: closes with the saved
/// supplement tapped, or with nothing if the user goes back.
class SavedSupplementPicker extends StatelessWidget {
  const SavedSupplementPicker({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.chooseSavedSupplementTitle)),
      body: SafeArea(
        child: SavedSupplementList(
          onTap: (savedSupplement) =>
              Navigator.of(context).pop(savedSupplement),
        ),
      ),
    );
  }
}

/// Every saved supplement by name, each with its usual amount and unit.
class SavedSupplementList extends StatefulWidget {
  const SavedSupplementList({super.key, required this.onTap, this.trailing});

  final ValueChanged<SavedSupplement> onTap;

  /// A button at the end of each line.
  final Widget Function(SavedSupplement savedSupplement)? trailing;

  @override
  State<SavedSupplementList> createState() => _SavedSupplementListState();
}

class _SavedSupplementListState extends State<SavedSupplementList> {
  /// Kept, so that a redraw does not query again.
  Stream<List<SavedSupplement>>? _savedSupplements;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _savedSupplements ??= ServicesScope.of(context).savedSupplement.watchAll();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SavedSupplement>>(
      stream: _savedSupplements,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text(Strings.openDataFailed));
        }
        final savedSupplements = snapshot.data;
        // Nothing yet: the first result takes only a moment.
        if (savedSupplements == null) return const SizedBox.shrink();
        if (savedSupplements.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                Strings.noSavedSupplements,
                textAlign: TextAlign.center,
              ),
            ),
          );
        }
        return ListView.builder(
          itemCount: savedSupplements.length,
          itemBuilder: (context, index) {
            final savedSupplement = savedSupplements[index];
            final amount = Strings.supplementAmount(
              savedSupplement.defaultAmount,
              savedSupplement.defaultUnit,
            );
            return ListTile(
              key: ValueKey(savedSupplement.id),
              title: Text(savedSupplement.name),
              subtitle: amount == null ? null : Text(amount),
              onTap: () => widget.onTap(savedSupplement),
              trailing: widget.trailing?.call(savedSupplement),
            );
          },
        );
      },
    );
  }
}

/// Adds a saved supplement, or changes [savedSupplement] (FR-43). Nothing is
/// stored until Save.
///
/// The 14 micronutrients are the content of one piece, as printed on the label
/// (AC-21.7). The switch "Daily check" puts the supplement on today's dashboard
/// with a tick box (AC-21.10).
class SavedSupplementForm extends StatefulWidget {
  const SavedSupplementForm({super.key, this.savedSupplement});

  /// The saved supplement being changed, or null for a new one.
  final SavedSupplement? savedSupplement;

  @override
  State<SavedSupplementForm> createState() => _SavedSupplementFormState();
}

class _SavedSupplementFormState extends State<SavedSupplementForm>
    with FormSave<SavedSupplementForm> {
  late final _name = TextEditingController(
    text: widget.savedSupplement?.name ?? '',
  );
  late final _amount = TextEditingController(
    text: switch (widget.savedSupplement?.defaultAmount) {
      final amount? => Strings.plainNumber(amount),
      null => '',
    },
  );
  late final _unit = TextEditingController(
    text: widget.savedSupplement?.defaultUnit ?? '',
  );
  late final _nutrients = NutrientInputs(switch (widget.savedSupplement) {
    final saved? => PieceNutrients.ofSaved(saved),
    null => const {},
  });

  late bool _dailyCheck = widget.savedSupplement?.dailyCheck ?? false;

  String? _nameError;
  String? _amountError;
  String? _unitError;

  @override
  void dispose() {
    _name.dispose();
    _amount.dispose();
    _unit.dispose();
    _nutrients.dispose();
    super.dispose();
  }

  /// Takes away a "required" message once what made the field required is gone:
  /// the micronutrient values for the unit, and the daily check together with
  /// them for the amount.
  void _dropStaleRequiredErrors() {
    if (_nutrients.isEmpty && _unitError == Strings.fieldRequired) {
      _unitError = null;
    }
    if (!(_dailyCheck && !_nutrients.isEmpty) &&
        _amountError == Strings.fieldRequired) {
      _amountError = null;
    }
  }

  void _save() {
    final nameError = Validation.requiredName(_name.text);
    final amountError = Validation.savedSupplementAmount(
      _amount.text,
      dailyCheckWithNutrients: _dailyCheck && !_nutrients.isEmpty,
    );
    final unitError = Validation.savedSupplementUnit(
      _unit.text,
      hasNutrients: !_nutrients.isEmpty,
    );
    var valuesOk = false;
    setState(() {
      _nameError = nameError;
      _amountError = amountError;
      _unitError = unitError;
      valuesOk = _nutrients.check();
    });
    if (nameError != null ||
        amountError != null ||
        unitError != null ||
        !valuesOk) {
      return;
    }
    final repository = ServicesScope.of(context).savedSupplement;
    final id = widget.savedSupplement?.id;
    final name = _name.text;
    // Null if the field is empty.
    final amount = Validation.parseNumber(_amount.text);
    final unit = _unit.text;
    final nutrients = _nutrients.values;
    final dailyCheck = _dailyCheck;
    saveAndClose(() async {
      final saved = id == null
          ? await repository.save(
              name: name,
              amount: amount,
              unit: unit,
              nutrients: nutrients,
              dailyCheck: dailyCheck,
            )
          : await repository.update(
              id,
              name: name,
              amount: amount,
              unit: unit,
              nutrients: nutrients,
              dailyCheck: dailyCheck,
            );
      return saved.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    return stayWhileSaving(
      Scaffold(
        appBar: AppBar(
          title: Text(
            widget.savedSupplement == null
                ? Strings.newSavedSupplementTitle
                : Strings.savedSupplementTitle,
          ),
        ),
        body: SafeArea(
          child: SingleChildScrollView(
            // The iPhone's number pad has no key to close it. Dragging does.
            keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                EntryTextField(
                  controller: _name,
                  label: Strings.savedSupplementNameLabel,
                  textCapitalization: TextCapitalization.sentences,
                  errorText: _nameError,
                  onChanged: () {
                    if (_nameError != null) setState(() => _nameError = null);
                  },
                ),
                const SizedBox(height: 16),
                EntryTextField(
                  controller: _amount,
                  label: Strings.savedSupplementAmountLabel,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  errorText: _amountError,
                  onChanged: () {
                    if (_amountError != null) {
                      setState(() => _amountError = null);
                    }
                  },
                ),
                const SizedBox(height: 16),
                EntryTextField(
                  controller: _unit,
                  label: Strings.savedSupplementUnitLabel,
                  errorText: _unitError,
                  onChanged: () {
                    if (_unitError != null) setState(() => _unitError = null);
                  },
                ),
                const SizedBox(height: 8),
                SwitchListTile(
                  contentPadding: EdgeInsets.zero,
                  title: const Text(Strings.savedSupplementDailyCheckLabel),
                  subtitle: const Text(Strings.savedSupplementDailyCheckNote),
                  value: _dailyCheck,
                  onChanged: saving
                      ? null
                      : (value) => setState(() {
                          _dailyCheck = value;
                          _dropStaleRequiredErrors();
                        }),
                ),
                const SizedBox(height: 8),
                NutrientFields(
                  inputs: _nutrients,
                  micronutrientsOnly: true,
                  note: Strings.savedSupplementNutrientsNote,
                  onChanged: () => setState(_dropStaleRequiredErrors),
                ),
                const SizedBox(height: 16),
                saveFailedMessage(context),
                FilledButton(
                  onPressed: saving ? null : _save,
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
