import 'package:flutter/material.dart';

import '../../data/repositories/repository_support.dart';
import '../../data/repositories/saved_meal_repository.dart';
import '../../models/nutrient_totals.dart';
import '../../services/nutrition_calculator.dart';
import '../../services/validation.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../entry_forms/entry_form_fields.dart';
import '../entry_forms/food_item_form.dart';
import '../entry_forms/form_save.dart';
import '../entry_forms/meal_form.dart';

/// Settings → Saved meals: every saved meal, to rename, edit or delete (FR-30,
/// AC-11.5). Meals already logged are not touched by any of it.
class SavedMealsScreen extends StatefulWidget {
  const SavedMealsScreen({super.key});

  @override
  State<SavedMealsScreen> createState() => _SavedMealsScreenState();
}

class _SavedMealsScreenState extends State<SavedMealsScreen> {
  bool _deleteFailed = false;

  void _edit(SavedMealWithItems savedMeal) {
    Navigator.of(context).push(
      MaterialPageRoute<String>(
        builder: (context) => SavedMealForm(savedMeal: savedMeal),
      ),
    );
  }

  /// Deletes the saved meal, but only after "Delete" in the dialog.
  Future<void> _delete(SavedMealWithItems savedMeal) async {
    final savedMeals = ServicesScope.of(context).savedMeal;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        // Scrolls if large text does not fit.
        scrollable: true,
        title: const Text(Strings.deleteSavedMealTitle),
        content: const Text(Strings.deleteSavedMealMessage),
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
      await savedMeals.delete(savedMeal.meal.id);
    } on SaveFailed {
      if (mounted) setState(() => _deleteFailed = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.savedMealsTitle)),
      body: SafeArea(
        child: Column(
          children: [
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
              child: SavedMealList(
                onTap: _edit,
                trailing: (savedMeal) => IconButton(
                  tooltip: Strings.deleteSavedMeal,
                  icon: const Icon(Icons.delete_outline),
                  onPressed: () => _delete(savedMeal),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "Use saved meal" on the meal form: closes with the saved meal tapped, or
/// with nothing if the user goes back.
class SavedMealPicker extends StatelessWidget {
  const SavedMealPicker({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.chooseSavedMealTitle)),
      body: SafeArea(
        child: SavedMealList(
          onTap: (savedMeal) => Navigator.of(context).pop(savedMeal),
        ),
      ),
    );
  }
}

/// Every saved meal by name, each with how many foods it has and its energy.
class SavedMealList extends StatefulWidget {
  const SavedMealList({super.key, required this.onTap, this.trailing});

  final ValueChanged<SavedMealWithItems> onTap;

  /// A button at the end of each line.
  final Widget Function(SavedMealWithItems savedMeal)? trailing;

  @override
  State<SavedMealList> createState() => _SavedMealListState();
}

class _SavedMealListState extends State<SavedMealList> {
  /// Kept, so that a redraw does not query again.
  Stream<List<SavedMealWithItems>>? _savedMeals;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _savedMeals ??= ServicesScope.of(context).savedMeal.watchAll();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<SavedMealWithItems>>(
      stream: _savedMeals,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text(Strings.openDataFailed));
        }
        final savedMeals = snapshot.data;
        // Nothing yet: the first result takes only a moment.
        if (savedMeals == null) return const SizedBox.shrink();
        if (savedMeals.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(Strings.noSavedMeals, textAlign: TextAlign.center),
            ),
          );
        }
        return ListView.builder(
          itemCount: savedMeals.length,
          itemBuilder: (context, index) {
            final savedMeal = savedMeals[index];
            final foods = savedMeal.foods;
            return ListTile(
              key: ValueKey(savedMeal.meal.id),
              title: Text(savedMeal.meal.name),
              subtitle: Text(
                Strings.details([
                  Strings.foodCount(foods.length),
                  Strings.mealEnergy(
                    NutritionCalculator.total(foods, Nutrient.kcal),
                  ),
                ]),
              ),
              onTap: () => widget.onTap(savedMeal),
              trailing: widget.trailing?.call(savedMeal),
            );
          },
        );
      },
    );
  }
}

/// Changes a saved meal (FR-30). One with a single food shows its name and
/// nutrition values, like a simple meal (SPEC §6.3); one with more shows its
/// name and the list of foods. Nothing is stored until Save.
class SavedMealForm extends StatefulWidget {
  const SavedMealForm({super.key, required this.savedMeal});

  final SavedMealWithItems savedMeal;

  @override
  State<SavedMealForm> createState() => _SavedMealFormState();
}

class _SavedMealFormState extends State<SavedMealForm>
    with FormSave<SavedMealForm> {
  late final _name = TextEditingController(text: widget.savedMeal.meal.name);
  late final List<FoodItem> _foods = widget.savedMeal.foods;

  /// Whether the form shows the list of foods. It stays as it was opened.
  late final bool _isList = widget.savedMeal.items.length != 1;

  /// The nutrition values, where the saved meal has one food.
  late final _nutrients = NutrientInputs(
    _isList ? const {} : widget.savedMeal.foods.single.nutrients,
  );

  String? _nameError;
  String? _itemsError;

  @override
  void dispose() {
    _name.dispose();
    _nutrients.dispose();
    super.dispose();
  }

  /// Opens the food item form, for a new item or for the one at [index].
  Future<void> _openItem([int? index]) async {
    final item = await openFoodItemForm(
      context,
      index == null ? null : _foods[index],
    );
    if (item == null || !mounted) return;
    setState(() {
      if (index == null) {
        _foods.add(item);
      } else {
        _foods[index] = item;
      }
      _itemsError = null;
    });
  }

  void _save() {
    final nameError = Validation.requiredName(_name.text);
    String? itemsError;
    var valuesOk = true;
    setState(() {
      _nameError = nameError;
      if (_isList) {
        itemsError =
            Validation.mealItemCount(_foods.length) ??
            Validation.foodCalories(_foods);
      } else {
        valuesOk = _nutrients.check();
      }
      _itemsError = itemsError;
    });
    if (nameError != null || itemsError != null || !valuesOk) return;
    final savedMeals = ServicesScope.of(context).savedMeal;
    final id = widget.savedMeal.meal.id;
    final name = _name.text;
    final items = _isList
        ? List.of(_foods)
        : [
            simpleMealFood(
              name: name,
              nutrients: _nutrients.values,
              stored: _foods.single,
              storedName: widget.savedMeal.meal.name,
            ),
          ];
    saveAndClose(() async {
      final saved = await savedMeals.update(id, name: name, items: items);
      return saved.meal.id;
    });
  }

  @override
  Widget build(BuildContext context) {
    return stayWhileSaving(
      Scaffold(
        appBar: AppBar(title: const Text(Strings.savedMealTitle)),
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
                  label: Strings.savedMealNameLabel,
                  textCapitalization: TextCapitalization.sentences,
                  errorText: _nameError,
                  onChanged: () {
                    if (_nameError != null) setState(() => _nameError = null);
                  },
                ),
                const SizedBox(height: 24),
                if (!_isList)
                  NutrientFields(
                    inputs: _nutrients,
                    onChanged: () => setState(() {}),
                  )
                else ...[
                  FoodListField(
                    foods: _foods,
                    errorText: _itemsError,
                    enabled: !saving,
                    onAdd: _openItem,
                    onOpen: _openItem,
                    onRemove: (index) => setState(() => _foods.removeAt(index)),
                  ),
                  if (_foods.isNotEmpty) ...[
                    const SizedBox(height: 24),
                    Text(
                      Strings.totalTitle,
                      style: Theme.of(context).textTheme.titleSmall,
                    ),
                    MealTotalsList(_foods),
                  ],
                ],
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
