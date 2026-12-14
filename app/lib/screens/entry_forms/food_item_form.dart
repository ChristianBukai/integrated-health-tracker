import 'package:flutter/material.dart';

import '../../models/nutrient_totals.dart';
import '../../services/validation.dart';
import '../../strings.dart';
import 'entry_form_fields.dart';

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
  late final _nutrients = {
    for (final nutrient in Nutrient.values)
      nutrient: TextEditingController(
        text: _numberText(widget.item?.nutrients[nutrient]),
      ),
  };

  String? _nameError;
  String? _quantityError;
  String? _unitError;
  final _nutrientErrors = <Nutrient, String>{};

  /// Whether the micronutrients are shown. They are from the start when the
  /// item has one of them.
  late bool _showMore =
      widget.item?.nutrients.keys.any(Nutrient.micronutrients.contains) ??
      false;

  static String _numberText(double? number) =>
      number == null ? '' : Strings.plainNumber(number);

  @override
  void dispose() {
    _name.dispose();
    _quantity.dispose();
    _unit.dispose();
    for (final controller in _nutrients.values) {
      controller.dispose();
    }
    super.dispose();
  }

  /// Closes with the item, if every field is accepted.
  void _done() {
    final nameError = Validation.requiredName(_name.text);
    final quantityError = Validation.foodQuantity(_quantity.text);
    final unitError = Validation.requiredUnit(_unit.text);
    setState(() {
      _nameError = nameError;
      _quantityError = quantityError;
      _unitError = unitError;
      _nutrientErrors.clear();
      for (final MapEntry(key: nutrient, value: controller)
          in _nutrients.entries) {
        final error = Validation.nutrient(nutrient, controller.text);
        if (error != null) _nutrientErrors[nutrient] = error;
      }
      // A message must not stay hidden.
      if (_nutrientErrors.keys.any(Nutrient.micronutrients.contains)) {
        _showMore = true;
      }
    });
    if (nameError != null ||
        quantityError != null ||
        unitError != null ||
        _nutrientErrors.isNotEmpty) {
      return;
    }
    Navigator.of(context).pop(
      FoodItem(
        name: _name.text.trim(),
        quantity: Validation.parseNumber(_quantity.text)!,
        quantityUnit: _unit.text.trim(),
        nutrients: {
          for (final MapEntry(key: nutrient, value: controller)
              in _nutrients.entries)
            nutrient: ?Validation.parseNumber(controller.text),
        },
      ),
    );
  }

  Widget _nutrientField(Nutrient nutrient) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: EntryTextField(
      controller: _nutrients[nutrient]!,
      label: Strings.nutrientFieldLabel(nutrient),
      keyboardType: const TextInputType.numberWithOptions(decimal: true),
      errorText: _nutrientErrors[nutrient],
      onChanged: () {
        if (_nutrientErrors.containsKey(nutrient)) {
          setState(() => _nutrientErrors.remove(nutrient));
        }
      },
    ),
  );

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
              Text(
                Strings.nutrientsHeading,
                style: Theme.of(context).textTheme.titleSmall,
              ),
              for (final nutrient in Nutrient.energyAndMacros)
                _nutrientField(nutrient),
              const SizedBox(height: 8),
              // Read by VoiceOver as one button that is open or closed.
              MergeSemantics(
                child: Semantics(
                  button: true,
                  expanded: _showMore,
                  child: ListTile(
                    contentPadding: EdgeInsets.zero,
                    title: const Text(Strings.moreNutrients),
                    trailing: Icon(
                      _showMore ? Icons.expand_less : Icons.expand_more,
                    ),
                    onTap: () => setState(() => _showMore = !_showMore),
                  ),
                ),
              ),
              if (_showMore)
                for (final nutrient in Nutrient.micronutrients)
                  _nutrientField(nutrient),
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
