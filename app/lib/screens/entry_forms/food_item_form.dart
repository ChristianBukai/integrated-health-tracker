import 'package:flutter/material.dart';

import '../../models/nutrient_totals.dart';
import '../../services/validation.dart';
import '../../strings.dart';
import 'entry_form_fields.dart';

/// The one food that a simple meal is stored as (SPEC §6.3), from what its
/// form holds.
///
/// [stored] is the food the form was filled with, if any: its quantity and unit
/// are kept. Without one it is 1 serving. The food takes the meal's [name]. But
/// if the record had a name of its own, [storedName], and that is left as it
/// was, the food keeps its own name too, so that saving loses nothing.
FoodItem simpleMealFood({
  required String name,
  required Map<Nutrient, double> nutrients,
  FoodItem? stored,
  String? storedName,
}) {
  final typed = name.trim();
  return FoodItem(
    name: stored != null && typed == storedName ? stored.name : typed,
    quantity: stored?.quantity ?? 1,
    quantityUnit: stored?.quantityUnit ?? Strings.servingUnit,
    nutrients: nutrients,
  );
}

String _numberText(double? number) =>
    number == null ? '' : Strings.plainNumber(number);

/// What the nutrient fields of one food hold: on the food item form, on the
/// simple meal form and on the saved meal form. Every field may be left empty,
/// and none is ever filled with a value the user did not type or save.
class NutrientInputs {
  /// The fields start with the values of [stored], and otherwise empty.
  NutrientInputs([Map<Nutrient, double> stored = const {}]) {
    fill(stored);
  }

  final _controllers = {
    for (final nutrient in Nutrient.values) nutrient: TextEditingController(),
  };
  var _stored = const <Nutrient, double>{};
  final _errors = <Nutrient, String>{};

  /// The calorie check's message, shown next to the calories.
  String? _calorieError;

  /// Whether the micronutrients are shown. They are from the start when the
  /// food has one of them.
  bool showMore = false;

  /// Replaces what is in the fields with [stored].
  void fill(Map<Nutrient, double> stored) {
    _stored = Map.of(stored);
    for (final MapEntry(key: nutrient, value: controller)
        in _controllers.entries) {
      controller.text = _numberText(stored[nutrient]);
    }
    _errors.clear();
    _calorieError = null;
    showMore = stored.keys.any(Nutrient.micronutrients.contains);
  }

  /// Whether nothing is typed in any field.
  bool get isEmpty =>
      _controllers.values.every((controller) => controller.text.trim().isEmpty);

  /// The values in the fields. A field left as it was filled keeps the stored
  /// value to the last digit, although it may be shown with fewer.
  Map<Nutrient, double> get values => {
    for (final MapEntry(key: nutrient, value: controller)
        in _controllers.entries)
      nutrient: ?(controller.text == _numberText(_stored[nutrient])
          ? _stored[nutrient]
          : Validation.parseNumber(controller.text)),
  };

  /// Whether every value is accepted: first the limit of each field, then the
  /// calorie check. Keeps the messages for the fields to show.
  bool check() {
    _errors.clear();
    for (final MapEntry(key: nutrient, value: controller)
        in _controllers.entries) {
      final error = Validation.nutrient(nutrient, controller.text);
      if (error != null) _errors[nutrient] = error;
    }
    _calorieError = Validation.calorieCheckNutrients.any(_errors.containsKey)
        ? null
        : Validation.calorieCheck(values);
    // A message must not stay hidden.
    if (_errors.keys.any(Nutrient.micronutrients.contains)) showMore = true;
    return _errors.isEmpty && _calorieError == null;
  }

  String? _errorOf(Nutrient nutrient) =>
      _errors[nutrient] ?? (nutrient == Nutrient.kcal ? _calorieError : null);

  /// Takes away the messages about a field the user is typing in.
  void _changed(Nutrient nutrient) {
    _errors.remove(nutrient);
    if (Validation.calorieCheckNutrients.contains(nutrient)) {
      _calorieError = null;
    }
  }

  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
  }
}

/// The nutrient fields: energy and the macronutrients, and the 14
/// micronutrients under "More nutrients".
///
/// With [micronutrientsOnly] there are only the 14 micronutrients, under "More
/// nutrients", and [note] is shown above them when they are open (the form of a
/// saved supplement, DESIGN §6.8).
class NutrientFields extends StatelessWidget {
  const NutrientFields({
    super.key,
    required this.inputs,
    required this.onChanged,
    this.micronutrientsOnly = false,
    this.note,
  });

  final NutrientInputs inputs;

  /// Leaves out energy, the macronutrients and the heading.
  final bool micronutrientsOnly;

  /// A line shown above the micronutrients when they are open.
  final String? note;

  /// The form redraws itself: something was typed, or the micronutrients were
  /// opened or closed.
  final VoidCallback onChanged;

  Widget _field(Nutrient nutrient) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: EntryTextField(
      controller: inputs._controllers[nutrient]!,
      label: Strings.nutrientFieldLabel(nutrient),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      errorText: inputs._errorOf(nutrient),
      onChanged: () {
        inputs._changed(nutrient);
        onChanged();
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final showMore = inputs.showMore;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!micronutrientsOnly) ...[
          Text(
            Strings.nutrientsHeading,
            style: Theme.of(context).textTheme.titleSmall,
          ),
          for (final nutrient in Nutrient.energyAndMacros) _field(nutrient),
          const SizedBox(height: 8),
        ],
        // Read by VoiceOver as one button that is open or closed.
        MergeSemantics(
          child: Semantics(
            button: true,
            expanded: showMore,
            child: ListTile(
              contentPadding: EdgeInsets.zero,
              title: const Text(Strings.moreNutrients),
              trailing: Icon(showMore ? Icons.expand_less : Icons.expand_more),
              onTap: () {
                inputs.showMore = !showMore;
                onChanged();
              },
            ),
          ),
        ),
        if (showMore) ...[
          if (note case final note?) Text(note),
          for (final nutrient in Nutrient.micronutrients) _field(nutrient),
        ],
      ],
    );
  }
}

/// One food of a meal: name, quantity and unit, and the optional nutrients,
/// with the 14 micronutrients under "More nutrients" (FR-25, FR-26).
///
/// It saves nothing. It closes with the [FoodItem], which the meal form saves
/// together with the meal, or with nothing if the user leaves without adding it.
///
/// A new item's fields start empty: the app never suggests or fills in a value.
class FoodItemForm extends StatefulWidget {
  /// With [item], changes that item instead of adding a new one.
  const FoodItemForm({super.key, this.item});

  /// The item being changed.
  final FoodItem? item;

  @override
  State<FoodItemForm> createState() => _FoodItemFormState();
}

class _FoodItemFormState extends State<FoodItemForm> {
  late final _name = TextEditingController(text: widget.item?.name);
  late final _quantity = TextEditingController(
    text: _numberText(widget.item?.quantity),
  );
  late final _unit = TextEditingController(text: widget.item?.quantityUnit);
  late final _nutrients = NutrientInputs(widget.item?.nutrients ?? const {});

  String? _nameError;
  String? _quantityError;
  String? _unitError;

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _unit.dispose();
    _nutrients.dispose();
    super.dispose();
  }

  /// Closes with the item, if every field is accepted.
  void _done() {
    final nameError = Validation.requiredName(_name.text);
    final quantityError = Validation.foodQuantity(_quantity.text);
    final unitError = Validation.requiredUnit(_unit.text);
    var valuesOk = false;
    setState(() {
      _nameError = nameError;
      _quantityError = quantityError;
      _unitError = unitError;
      valuesOk = _nutrients.check();
    });
    if (nameError != null ||
        quantityError != null ||
        unitError != null ||
        !valuesOk) {
      return;
    }
    Navigator.of(context).pop(
      FoodItem(
        name: _name.text.trim(),
        quantity: Validation.parseNumber(_quantity.text)!,
        quantityUnit: _unit.text.trim(),
        nutrients: _nutrients.values,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.foodItemTitle)),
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
                label: Strings.foodNameLabel,
                textCapitalization: TextCapitalization.sentences,
                errorText: _nameError,
                onChanged: () {
                  if (_nameError != null) setState(() => _nameError = null);
                },
              ),
              const SizedBox(height: 16),
              EntryTextField(
                controller: _quantity,
                label: Strings.quantityLabel,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                errorText: _quantityError,
                onChanged: () {
                  if (_quantityError != null) {
                    setState(() => _quantityError = null);
                  }
                },
              ),
              const SizedBox(height: 16),
              EntryTextField(
                controller: _unit,
                label: Strings.quantityUnitLabel,
                errorText: _unitError,
                onChanged: () {
                  if (_unitError != null) setState(() => _unitError = null);
                },
              ),
              const SizedBox(height: 24),
              NutrientFields(
                inputs: _nutrients,
                onChanged: () => setState(() {}),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _done,
                child: Text(
                  widget.item == null ? Strings.addItem : Strings.updateItem,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
