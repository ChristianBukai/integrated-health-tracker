import 'package:flutter/material.dart';

import '../../models/nutrient_totals.dart';
import '../../services/record_time.dart';
import '../../services/targets_service.dart';
import '../../services/units_formatter.dart';
import '../../services/validation.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../entry_forms/entry_form_fields.dart';
import '../entry_forms/form_save.dart';

/// Settings → Targets: the daily nutrition and water targets (FR-31, FR-38).
///
/// A field shows the target the user set and is otherwise empty: the app never
/// suggests, calculates or fills in a value (AC-12.5).
///
/// Save stores only the fields that were changed, from today on. Emptying a
/// field and saving removes that target.
class TargetsScreen extends StatefulWidget {
  const TargetsScreen({super.key});

  @override
  State<TargetsScreen> createState() => _TargetsScreenState();
}

class _TargetsScreenState extends State<TargetsScreen>
    with FormSave<TargetsScreen> {
  final _water = TextEditingController();
  final _nutrients = {
    for (final nutrient in Nutrient.values) nutrient: TextEditingController(),
  };

  /// What the fields were filled with, to see which ones were changed.
  final _shown = <TextEditingController, String>{};

  String? _waterError;
  final _nutrientErrors = <Nutrient, String>{};

  /// The calorie check's message, shown next to the calories.
  String? _calorieError;

  /// Whether the micronutrients are shown. They are from the start when one of
  /// them has a target.
  bool _showMore = false;

  bool _loadStarted = false;
  bool _loaded = false;
  bool _loadFailed = false;

  /// The unit the water target is shown and typed in.
  late WaterUnit _waterUnit;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_loadStarted) return;
    _loadStarted = true;
    _waterUnit = UnitsScope.of(context).water;
    _load();
  }

  @override
  void dispose() {
    _water.dispose();
    for (final controller in _nutrients.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Fills the fields with the targets in effect today. They are read once, so
  /// that nothing typed is ever written over.
  Future<void> _load() async {
    final services = ServicesScope.of(context);
    final DailyTargets targets;
    try {
      targets = await services.targets.getOn(
        localDateOf(services.clock.localNow()),
      );
    } catch (_) {
      if (mounted) setState(() => _loadFailed = true);
      return;
    }
    if (!mounted) return;
    setState(() {
      final waterMl = targets.waterMl;
      _fill(
        _water,
        waterMl == null
            ? ''
            : UnitsFormatter.waterFieldText(waterMl, _waterUnit),
      );
      for (final MapEntry(key: nutrient, value: controller)
          in _nutrients.entries) {
        final target = targets.nutrition[nutrient];
        _fill(controller, target == null ? '' : Strings.plainNumber(target));
      }
      _showMore = targets.nutrition.keys.any(Nutrient.micronutrients.contains);
      _loaded = true;
    });
  }

  void _fill(TextEditingController controller, String text) {
    controller.text = text;
    _shown[controller] = text;
  }

  bool _changed(TextEditingController controller) =>
      controller.text.trim() != _shown[controller];

  void _save() {
    // An unchanged target is not stored again, so it is not checked: 1 ml
    // reads as "0" fl oz.
    final waterError = _changed(_water)
        ? Validation.waterTarget(_water.text, unit: _waterUnit)
        : null;
    setState(() {
      _waterError = waterError;
      _nutrientErrors.clear();
      for (final MapEntry(key: nutrient, value: controller)
          in _nutrients.entries) {
        final error = Validation.target(controller.text);
        if (error != null) _nutrientErrors[nutrient] = error;
      }
      // The calorie check is of every value shown, changed or not.
      _calorieError =
          Validation.calorieCheckNutrients.any(_nutrientErrors.containsKey)
          ? null
          : Validation.calorieCheck({
              for (final nutrient in Validation.calorieCheckNutrients)
                nutrient: ?Validation.parseNumber(_nutrients[nutrient]!.text),
            });
      // A message must not stay hidden.
      if (_nutrientErrors.keys.any(Nutrient.micronutrients.contains)) {
        _showMore = true;
      }
    });
    if (waterError != null ||
        _nutrientErrors.isNotEmpty ||
        _calorieError != null) {
      return;
    }

    final services = ServicesScope.of(context);
    final nutrition = {
      for (final MapEntry(key: nutrient, value: controller)
          in _nutrients.entries)
        if (_changed(controller))
          nutrient: Validation.parseNumber(controller.text),
    };
    final typedWater = Validation.parseNumber(_water.text);
    final water = _changed(_water)
        ? (
            dailyAmountMl: typedWater == null
                ? null
                : UnitsFormatter.waterToMl(typedWater, _waterUnit).round(),
          )
        : null;
    final today = localDateOf(services.clock.localNow());
    saveAndClose(() async {
      await services.targets.setTargets(
        nutrition: nutrition,
        water: water,
        effectiveFrom: today,
      );
      return today;
    });
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
    required String? errorText,
    required VoidCallback onChanged,
  }) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: EntryTextField(
      controller: controller,
      label: label,
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      errorText: errorText,
      onChanged: onChanged,
    ),
  );

  Widget _nutrientField(Nutrient nutrient) => _field(
    controller: _nutrients[nutrient]!,
    label: Strings.nutrientFieldLabel(nutrient),
    errorText:
        _nutrientErrors[nutrient] ??
        (nutrient == Nutrient.kcal ? _calorieError : null),
    onChanged: () {
      setState(() {
        _nutrientErrors.remove(nutrient);
        if (Validation.calorieCheckNutrients.contains(nutrient)) {
          _calorieError = null;
        }
      });
    },
  );

  Widget _form(BuildContext context) => SingleChildScrollView(
    // The iPhone's number pad has no key to close it. Dragging does.
    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
    physics: const AlwaysScrollableScrollPhysics(),
    padding: const EdgeInsets.all(16),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Text(Strings.targetsHelp),
        for (final nutrient in Nutrient.energyAndMacros)
          _nutrientField(nutrient),
        _field(
          controller: _water,
          label: Strings.waterTargetLabel(_waterUnit.label),
          errorText: _waterError,
          onChanged: () {
            if (_waterError != null) setState(() => _waterError = null);
          },
        ),
        const SizedBox(height: 8),
        // Read by VoiceOver as one button that is open or closed.
        MergeSemantics(
          child: Semantics(
            button: true,
            expanded: _showMore,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(Strings.moreNutrients),
              trailing: Icon(_showMore ? Icons.expand_less : Icons.expand_more),
              onTap: () => setState(() => _showMore = !_showMore),
            ),
          ),
        ),
        if (_showMore)
          for (final nutrient in Nutrient.micronutrients)
            _nutrientField(nutrient),
        const SizedBox(height: 24),
        saveFailedMessage(context),
        FilledButton(
          onPressed: saving ? null : _save,
          child: const Text(Strings.save),
        ),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    return stayWhileSaving(
      Scaffold(
        appBar: AppBar(title: const Text(Strings.targetsTitle)),
        body: SafeArea(
          child: _loadFailed
              ? const Center(child: Text(Strings.openDataFailed))
              // Nothing yet: reading takes only a moment.
              : _loaded
              ? _form(context)
              : const SizedBox.shrink(),
        ),
      ),
    );
  }
}
