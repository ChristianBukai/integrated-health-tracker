import 'package:flutter/material.dart';

import '../../data/repositories/meal_repository.dart';
import '../../models/nutrient_totals.dart';
import '../../services/nutrition_calculator.dart';
import '../../services/validation.dart';
import '../../strings.dart';
import 'entry_form_fields.dart';
import 'food_item_form.dart';
import 'form_save.dart';

/// Records a meal and its food items (FR-24). With [MealForm.edit] it changes
/// a saved one instead (FR-53): items can be added, changed and removed.
///
/// Nothing is stored until Save, which saves the meal and all its items
/// together.
///
/// Closes with the `local_date` of the saved meal, or with nothing if the user
/// leaves without saving.
class MealForm extends StatefulWidget {
  /// A new meal, on the [day] the dashboard was showing.
  const MealForm({super.key, required DateTime this.day}) : meal = null;

  /// Changes the saved [meal].
  const MealForm.edit({super.key, required MealWithItems this.meal})
    : day = null;

  /// The day of a new meal, as midnight UTC (see `DateHeader`).
  final DateTime? day;

  /// The meal being changed.
  final MealWithItems? meal;

  @override
  State<MealForm> createState() => _MealFormState();
}

class _MealFormState extends State<MealForm>
    with FormSave<MealForm>, EntryFormFields<MealForm> {
  final _name = TextEditingController();

  /// Nothing is chosen for the user.
  String? _mealType;

  final _items = <FoodItem>[];

  String? _nameError;
  String? _itemsError;

  @override
  void fillFields() {
    final entry = widget.meal;
    if (entry == null) {
      startNewRecord(widget.day!);
      return;
    }
    startSavedRecord(
      occurredAtUtc: entry.meal.occurredAtUtc,
      utcOffsetMin: entry.meal.utcOffsetMin,
      notes: entry.meal.notes,
    );
    _mealType = entry.meal.mealType;
    _name.text = entry.meal.name ?? '';
    _items.addAll([for (final row in entry.items) FoodItem.fromRow(row)]);
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  /// Opens the food item form, for a new item or for the one at [index].
  Future<void> _openItem([int? index]) async {
    final item = await Navigator.of(context).push(
      MaterialPageRoute<FoodItem>(
        builder: (context) =>
            FoodItemForm(item: index == null ? null : _items[index]),
      ),
    );
    if (item == null || !mounted) return;
    setState(() {
      if (index == null) {
        _items.add(item);
      } else {
        _items[index] = item;
      }
      _itemsError = null;
    });
  }

  void _save() {
    final nameError = Validation.optionalName(_name.text);
    final itemsError = Validation.mealItemCount(_items.length);
    setState(() {
      _nameError = nameError;
      _itemsError = itemsError;
    });
    // Checked even if a field above is wrong, so that all messages show.
    final entered = enteredTime;
    final timeAndNotesOk = checkTimeAndNotes(entered);
    if (!timeAndNotesOk || nameError != null || itemsError != null) return;
    final entry = widget.meal;
    final mealType = _mealType;
    final name = _name.text;
    final items = List.of(_items);
    final notes = notesController.text;
    saveAndClose(() async {
      final meals = services.meal;
      final saved = entry == null
          ? await meals.save(
              enteredTime: entered,
              items: items,
              mealType: mealType,
              name: name,
              notes: notes,
            )
          : await meals.update(
              entry.meal.id,
              enteredTime: entered,
              items: items,
              mealType: mealType,
              name: name,
              notes: notes,
            );
      return saved.meal.localDate;
    });
  }

  Widget _itemTile(int index) {
    final item = _items[index];
    final kcal = item.nutrients[Nutrient.kcal];
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(item.name),
      subtitle: Text(
        Strings.details([
          Strings.quantity(item.quantity, item.quantityUnit),
          if (kcal != null) Strings.nutrientAmount(Nutrient.kcal, kcal),
        ]),
      ),
      onTap: saving ? null : () => _openItem(index),
      trailing: IconButton(
        tooltip: Strings.removeFoodItem,
        icon: const Icon(Icons.remove_circle_outline),
        onPressed: saving ? null : () => setState(() => _items.removeAt(index)),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return entryForm(
      title: Strings.typeMeal,
      onSave: _save,
      fields: [
        EntryChoiceField(
          label: Strings.mealTypeLabel,
          choices: Strings.mealTypes,
          selected: _mealType,
          // Optional: tapping the chosen one again takes it away.
          onSelected: saving
              ? null
              : (value, selected) =>
                    setState(() => _mealType = selected ? value : null),
        ),
        const SizedBox(height: 16),
        EntryTextField(
          controller: _name,
          label: Strings.mealNameLabel,
          textCapitalization: TextCapitalization.sentences,
          errorText: _nameError,
          onChanged: () {
            if (_nameError != null) setState(() => _nameError = null);
          },
        ),
        const SizedBox(height: 24),
        Text(Strings.foodItemsTitle, style: theme.textTheme.titleSmall),
        for (var index = 0; index < _items.length; index++) _itemTile(index),
        const SizedBox(height: 8),
        if (_itemsError case final error?)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            // Read out by VoiceOver as soon as it appears.
            child: Semantics(
              liveRegion: true,
              child: Text(
                error,
                style: TextStyle(color: theme.colorScheme.error),
              ),
            ),
          ),
        OutlinedButton.icon(
          onPressed: saving ? null : _openItem,
          icon: const Icon(Icons.add),
          label: const Text(Strings.addFoodItem),
        ),
        if (_items.isNotEmpty) ...[
          const SizedBox(height: 24),
          Text(Strings.totalTitle, style: theme.textTheme.titleSmall),
          MealTotalsList(_items),
        ],
      ],
    );
  }
}

/// The totals of a meal: energy and the macronutrients, and every
/// micronutrient that at least one item has (FR-27).
class MealTotalsList extends StatelessWidget {
  const MealTotalsList(this.items, {super.key});

  final List<FoodItem> items;

  @override
  Widget build(BuildContext context) {
    final totals = NutritionCalculator.totals(items);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (final nutrient in Nutrient.values)
          if (Nutrient.energyAndMacros.contains(nutrient) ||
              totals[nutrient]!.amount != null)
            // Read by VoiceOver as one.
            MergeSemantics(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                // The value moves to its own line if large text needs it.
                child: Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  spacing: 16,
                  children: [
                    Text(Strings.nutrientNames[nutrient]!),
                    Text(Strings.nutrientTotal(nutrient, totals[nutrient]!)),
                  ],
                ),
              ),
            ),
      ],
    );
  }
}
