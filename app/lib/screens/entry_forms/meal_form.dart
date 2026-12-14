import 'package:flutter/material.dart';

import '../../data/repositories/meal_repository.dart';
import '../../data/repositories/saved_meal_repository.dart';
import '../../models/nutrient_totals.dart';
import '../../services/nutrition_calculator.dart';
import '../../services/validation.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../settings/saved_meals_screen.dart';
import 'entry_form_fields.dart';
import 'food_item_form.dart';
import 'form_save.dart';

/// Records a meal (FR-24). With [MealForm.edit] it changes a saved one instead
/// (FR-53).
///
/// A new meal, and one with a single food item, is a simple meal (SPEC §6.3):
/// its name and its nutrition values are typed on this form, and it is stored
/// as one food item. A meal with two or more items shows the list of its foods
/// instead, where items can be added, changed and removed.
///
/// A new meal can be filled from a saved meal and a number of servings
/// (FR-29). Either form can also be saved as a saved meal (FR-28).
///
/// The meal is not stored until Save, which saves it and all its items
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
  final _servings = TextEditingController();

  /// Nothing is chosen for the user.
  String? _mealType;

  /// Whether the form shows a list of foods, not the values of a simple meal.
  /// It is decided by what the form is filled with, and does not change while
  /// foods are added or removed.
  bool _isList = false;

  /// The list's food items. Those from a saved meal are kept as they were saved
  /// there, and are multiplied by the servings when shown and saved.
  final _foods = <({FoodItem item, bool fromSavedMeal})>[];

  /// The nutrition values of a simple meal. With a saved meal, one serving.
  final _nutrients = NutrientInputs();

  /// The food a simple meal was filled with: its quantity and unit are kept.
  FoodItem? _storedFood;

  /// Whether [_storedFood] is from a saved meal, to multiply by the servings.
  bool _storedFoodFromSavedMeal = false;

  /// The name the record being edited has of its own, if any.
  String? _storedName;

  /// The name that was taken over from a saved meal.
  String? _nameFromSavedMeal;

  String? _nameError;
  String? _itemsError;
  String? _servingsError;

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
    final foods = [for (final row in entry.items) FoodItem.fromRow(row)];
    if (foods.length == 1) {
      final food = _storedFood = foods.single;
      _storedName = entry.meal.name;
      _name.text = entry.meal.name ?? food.name;
      _nutrients.fill(food.nutrients);
    } else {
      _isList = true;
      _name.text = entry.meal.name ?? '';
      _foods.addAll([
        for (final food in foods) (item: food, fromSavedMeal: false),
      ]);
    }
  }

  @override
  void dispose() {
    _name.dispose();
    _servings.dispose();
    _nutrients.dispose();
    super.dispose();
  }

  bool get _usesSavedMeal => _isList
      ? _foods.any((food) => food.fromSavedMeal)
      : _storedFoodFromSavedMeal;

  /// Only an earlier meal with a list of foods may be without a name.
  bool get _nameRequired => widget.meal == null || !_isList;

  /// The one food of a simple meal, for one serving.
  FoodItem get _simpleFood => simpleMealFood(
    name: _name.text,
    nutrients: _nutrients.values,
    stored: _storedFood,
    storedName: _storedName,
  );

  /// The food items as they would be saved, and as the list shows them. While
  /// the servings are not a usable number, they are as for one serving, and
  /// Save says what is wrong.
  List<FoodItem> get _shownFoods {
    final servings = Validation.servings(_servings.text) == null
        ? Validation.parseNumber(_servings.text)!
        : 1.0;
    FoodItem scaled(FoodItem food) =>
        NutritionCalculator.scale([food], servings).single;
    if (!_isList) {
      return [_usesSavedMeal ? scaled(_simpleFood) : _simpleFood];
    }
    return [
      for (final food in _foods)
        food.fromSavedMeal ? scaled(food.item) : food.item,
    ];
  }

  /// What the food item form shows of [food]. It drops the last binary digits
  /// that multiplying can leave, so that a food that was only looked at
  /// compares equal.
  static String _asTyped(FoodItem food) => [
    food.name,
    Strings.plainNumber(food.quantity),
    food.quantityUnit,
    for (final nutrient in Nutrient.values)
      if (food.nutrients[nutrient] case final amount?)
        '${nutrient.name} ${Strings.plainNumber(amount)}',
  ].join('\n');

  /// Opens the food item form, for a new item or for the one at [index].
  Future<void> _openItem([int? index]) async {
    final shown = index == null ? null : _shownFoods[index];
    final item = await openFoodItemForm(context, shown);
    if (item == null || !mounted) return;
    setState(() {
      // What the user typed is saved as typed: it is no longer multiplied.
      if (index == null) {
        _foods.add((item: item, fromSavedMeal: false));
      } else if (_asTyped(item) != _asTyped(shown!)) {
        _foods[index] = (item: item, fromSavedMeal: false);
      }
      _itemsError = null;
      _servingsError = null;
    });
  }

  /// Copies the items of a saved meal into this meal (FR-29). Nothing links
  /// the meal to the saved one afterwards.
  Future<void> _useSavedMeal() async {
    final picked = await Navigator.of(context).push(
      MaterialPageRoute<SavedMealWithItems>(
        builder: (context) => const SavedMealPicker(),
      ),
    );
    if (picked == null || !mounted) return;
    setState(() {
      final foods = picked.foods;
      if (foods.length == 1) {
        _storedFood = foods.single;
        _storedFoodFromSavedMeal = true;
        _nutrients.fill(foods.single.nutrients);
      } else {
        _isList = true;
        _foods.addAll([
          for (final item in foods) (item: item, fromSavedMeal: true),
        ]);
      }
      _servings.text = '1';
      // A name the user typed stays.
      if (_name.text.trim().isEmpty || _name.text == _nameFromSavedMeal) {
        _name.text = _nameFromSavedMeal = picked.meal.name;
        _nameError = null;
      }
      _itemsError = null;
      _servingsError = null;
    });
  }

  void _removeItem(int index) => setState(() {
    _foods.removeAt(index);
    _servingsError = null;
    // A new meal with no food left is a simple meal again.
    if (widget.meal == null && _foods.isEmpty) {
      _isList = false;
      _itemsError = null;
      _servings.clear();
    }
  });

  /// Whether the name is accepted. Shows the message if not.
  bool _checkName({required bool required}) {
    final error = required
        ? Validation.requiredName(_name.text)
        : Validation.optionalName(_name.text);
    setState(() => _nameError = error);
    return error == null;
  }

  /// A message about [food], with its name where the form has a list of foods.
  String _about(FoodItem food, String message) =>
      _isList ? Strings.foodProblem(food.name, message) : message;

  /// The food items to save, or null after showing what is wrong with them.
  List<FoodItem>? _checkedFoods() {
    final foods = _shownFoods;
    var valuesOk = true;
    String? itemsError;
    setState(() {
      // The calorie check is of one serving, before the servings are applied.
      if (_isList) {
        itemsError =
            Validation.mealItemCount(_foods.length) ??
            Validation.foodCalories([for (final food in _foods) food.item]);
      } else {
        valuesOk = _nutrients.check();
      }
    });
    String? servingsError;
    if (_usesSavedMeal) {
      servingsError = Validation.servings(_servings.text);
      // Multiplying can take a value over the limit of a food item.
      for (final food in foods) {
        if (servingsError != null || !valuesOk) break;
        final message = Validation.foodValues(food);
        if (message != null) servingsError = _about(food, message);
      }
    }
    setState(() {
      _servingsError = servingsError;
      _itemsError = itemsError;
    });
    final ok = valuesOk && servingsError == null && itemsError == null;
    return ok ? foods : null;
  }

  /// Asks for a name and saves the food items as they would be saved in the
  /// meal (AC-11.1). The meal itself is not saved by this.
  Future<void> _saveAsSavedMeal() async {
    // A simple meal's food takes the meal's name, so it is needed here too.
    final nameOk = _isList || _checkName(required: true);
    final foods = _checkedFoods();
    if (!nameOk || foods == null) return;
    // What is multiplied becomes one serving of the new saved meal, so it has
    // to pass the calorie check as well.
    if (_usesSavedMeal) {
      for (final food in foods) {
        final message = Validation.calorieCheck(food.nutrients);
        if (message != null) {
          setState(() => _servingsError = _about(food, message));
          return;
        }
      }
    }
    await showDialog<String>(
      context: context,
      builder: (context) =>
          _SaveAsSavedMealDialog(name: _name.text, foods: foods),
    );
  }

  void _save() {
    final nameOk = _checkName(required: _nameRequired);
    // Checked even if a field above is wrong, so that all messages show.
    final items = _checkedFoods();
    final entered = enteredTime;
    final timeAndNotesOk = checkTimeAndNotes(entered);
    if (!timeAndNotesOk || !nameOk || items == null) return;
    final entry = widget.meal;
    final mealType = _mealType;
    final name = _name.text;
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

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final foods = _shownFoods;
    final saveAsSavedMeal = TextButton.icon(
      onPressed: saving ? null : _saveAsSavedMeal,
      icon: const Icon(Icons.bookmark_add_outlined),
      label: const Text(Strings.saveAsSavedMeal),
    );
    return entryForm(
      title: Strings.typeMeal,
      onSave: _save,
      fields: [
        // Only for a new meal that has no food yet. It is off once a value is
        // typed, so that nothing typed in is ever replaced or multiplied.
        if (widget.meal == null && !_isList && _storedFood == null) ...[
          OutlinedButton.icon(
            onPressed: saving || !_nutrients.isEmpty ? null : _useSavedMeal,
            icon: const Icon(Icons.bookmark_outline),
            label: const Text(Strings.useSavedMeal),
          ),
          const SizedBox(height: 16),
        ],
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
          label: _nameRequired
              ? Strings.mealNameLabel
              : Strings.mealNameOptionalLabel,
          textCapitalization: TextCapitalization.sentences,
          errorText: _nameError,
          onChanged: () {
            if (_nameError != null) setState(() => _nameError = null);
          },
        ),
        const SizedBox(height: 24),
        if (_usesSavedMeal) ...[
          EntryTextField(
            controller: _servings,
            label: Strings.servingsLabel,
            helperText: _isList
                ? Strings.servingsHelp
                : Strings.servingsHelpSimple,
            keyboardType: const TextInputType.numberWithOptions(decimal: true),
            errorText: _servingsError,
            // The foods and totals follow what is typed.
            onChanged: () => setState(() => _servingsError = null),
          ),
          const SizedBox(height: 16),
        ],
        if (!_isList) ...[
          NutrientFields(
            inputs: _nutrients,
            onChanged: () => setState(() => _servingsError = null),
          ),
          const SizedBox(height: 16),
          saveAsSavedMeal,
        ] else ...[
          FoodListField(
            foods: foods,
            errorText: _itemsError,
            enabled: !saving,
            onAdd: _openItem,
            onOpen: _openItem,
            onRemove: _removeItem,
          ),
          if (foods.isNotEmpty) ...[
            const SizedBox(height: 24),
            Text(Strings.totalTitle, style: theme.textTheme.titleSmall),
            MealTotalsList(foods),
            const SizedBox(height: 16),
            saveAsSavedMeal,
          ],
        ],
      ],
    );
  }
}

/// Asks for the name of a new saved meal and saves it. Closes only after it is
/// stored, or with nothing if the user cancels.
class _SaveAsSavedMealDialog extends StatefulWidget {
  const _SaveAsSavedMealDialog({required this.name, required this.foods});

  /// The meal's name, offered as the saved meal's name.
  final String name;

  final List<FoodItem> foods;

  @override
  State<_SaveAsSavedMealDialog> createState() => _SaveAsSavedMealDialogState();
}

class _SaveAsSavedMealDialogState extends State<_SaveAsSavedMealDialog>
    with FormSave<_SaveAsSavedMealDialog> {
  late final _name = TextEditingController(text: widget.name.trim());

  String? _nameError;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  void _save() {
    final nameError = Validation.requiredName(_name.text);
    setState(() => _nameError = nameError);
    if (nameError != null) return;
    final savedMeals = ServicesScope.of(context).savedMeal;
    final name = _name.text;
    saveAndClose(() async {
      final saved = await savedMeals.save(name: name, items: widget.foods);
      return saved.meal.id;
    }, confirmation: Strings.savedMealCreated);
  }

  @override
  Widget build(BuildContext context) {
    return stayWhileSaving(
      AlertDialog(
        // Scrolls if large text does not fit.
        scrollable: true,
        title: const Text(Strings.saveAsSavedMeal),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            EntryTextField(
              controller: _name,
              label: Strings.savedMealNameLabel,
              textCapitalization: TextCapitalization.sentences,
              errorText: _nameError,
              onChanged: () {
                if (_nameError != null) setState(() => _nameError = null);
              },
            ),
            const SizedBox(height: 8),
            saveFailedMessage(context),
          ],
        ),
        actions: [
          TextButton(
            onPressed: saving ? null : () => Navigator.of(context).pop(),
            child: const Text(Strings.cancel),
          ),
          TextButton(
            onPressed: saving ? null : _save,
            child: const Text(Strings.save),
          ),
        ],
      ),
    );
  }
}

/// Opens the food item form, for a new item or to change [item]. Null if the
/// user leaves without adding it.
Future<FoodItem?> openFoodItemForm(BuildContext context, [FoodItem? item]) =>
    Navigator.of(context).push(
      MaterialPageRoute<FoodItem>(
        builder: (context) => FoodItemForm(item: item),
      ),
    );

/// The food items of a meal or a saved meal: each can be changed or removed,
/// and more can be added.
class FoodListField extends StatelessWidget {
  const FoodListField({
    super.key,
    required this.foods,
    required this.errorText,
    required this.enabled,
    required this.onAdd,
    required this.onOpen,
    required this.onRemove,
  });

  final List<FoodItem> foods;

  /// The message about the list as a whole.
  final String? errorText;

  /// False while saving.
  final bool enabled;

  final VoidCallback onAdd;
  final ValueChanged<int> onOpen;
  final ValueChanged<int> onRemove;

  Widget _tile(int index) {
    final item = foods[index];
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
      onTap: enabled ? () => onOpen(index) : null,
      trailing: IconButton(
        tooltip: Strings.removeFoodItem,
        icon: const Icon(Icons.remove_circle_outline),
        onPressed: enabled ? () => onRemove(index) : null,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(Strings.foodItemsTitle, style: theme.textTheme.titleSmall),
        for (var index = 0; index < foods.length; index++) _tile(index),
        const SizedBox(height: 8),
        if (errorText case final error?)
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
          onPressed: enabled ? onAdd : null,
          icon: const Icon(Icons.add),
          label: const Text(Strings.addFoodItem),
        ),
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
