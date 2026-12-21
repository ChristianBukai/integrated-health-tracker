import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../data/repositories/repository_support.dart';
import '../../models/nutrient_totals.dart';
import '../../models/timeline_item.dart';
import '../../services/record_time.dart';
import '../../services/units_formatter.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../entry_forms/exercise_form.dart';
import '../entry_forms/insulin_form.dart';
import '../entry_forms/meal_form.dart';
import '../entry_forms/sleep_form.dart';
import '../entry_forms/supplement_form.dart';
import '../entry_forms/water_form.dart';
import '../entry_forms/weight_form.dart';

/// One imported glucose reading with everything worth showing about it. It is
/// read-only: there is no way from here to change or delete it (FR-22,
/// AC-26.4).
class GlucoseReadingDetailScreen extends StatelessWidget {
  const GlucoseReadingDetailScreen({super.key, required this.reading});

  final GlucoseReading reading;

  @override
  Widget build(BuildContext context) {
    final time = wallTimeOf(reading.occurredAtUtc, reading.utcOffsetMin);
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.glucoseReadingTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              _Field(Strings.dateLabel, Strings.day(time)),
              _Field(Strings.timeLabel, Strings.timeOfDay(time)),
              _Field(
                Strings.glucoseUnitLabel,
                UnitsFormatter.glucose(
                  reading.valueMgDl,
                  UnitsScope.of(context).glucose,
                ),
              ),
              _Field(Strings.sourceName, reading.sourceName),
              const Padding(
                padding: EdgeInsets.all(16),
                child: Text(Strings.importedFromAppleHealth),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// One record with everything stored about it (FR-09). From here it can be
/// changed (FR-53) or, after a confirmation, deleted (FR-54).
class EntryDetailScreen extends StatefulWidget {
  const EntryDetailScreen({super.key, required this.item});

  /// The record as it was when it was tapped. The screen follows later changes.
  final TimelineItem item;

  @override
  State<EntryDetailScreen> createState() => _EntryDetailScreenState();
}

class _EntryDetailScreenState extends State<EntryDetailScreen> {
  late AppServices _services;

  /// The record as stored now. Kept, so that a redraw does not query again.
  Stream<TimelineItem?>? _stored;

  /// The last version of the record there was.
  late TimelineItem _item = widget.item;

  bool _deleting = false;
  bool _deleteFailed = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _services = ServicesScope.of(context);
    _stored ??= _watch(widget.item);
  }

  Stream<TimelineItem?> _watch(TimelineItem item) => switch (item) {
    MealTimelineItem() =>
      _services.meal
          .watchById(item.id)
          .map((meal) => meal == null ? null : MealTimelineItem(meal)),
    InsulinItem() =>
      _services.insulin
          .watchById(item.id)
          .map((event) => event == null ? null : InsulinItem(event)),
    ExerciseItem() =>
      _services.exercise
          .watchById(item.id)
          .map((session) => session == null ? null : ExerciseItem(session)),
    WaterItem() =>
      _services.water
          .watchById(item.id)
          .map((entry) => entry == null ? null : WaterItem(entry)),
    SleepItem() =>
      _services.sleep
          .watchById(item.id)
          .map((record) => record == null ? null : SleepItem(record)),
    WeightItem() =>
      _services.weight
          .watchById(item.id)
          .map(
            (measurement) =>
                measurement == null ? null : WeightItem(measurement),
          ),
    SupplementItem() =>
      _services.supplement
          .watchById(item.id)
          .map((intake) => intake == null ? null : SupplementItem(intake)),
  };

  /// Opens the record's form, filled with its values (FR-53).
  void _edit(TimelineItem item) {
    Navigator.of(context).push(
      MaterialPageRoute<String>(
        builder: (context) => switch (item) {
          MealTimelineItem(:final entry) => MealForm.edit(meal: entry),
          InsulinItem(:final event) => InsulinForm.edit(event: event),
          ExerciseItem(:final session) => ExerciseForm.edit(session: session),
          WaterItem(:final entry) => WaterForm.edit(entry: entry),
          SleepItem(:final record) => SleepForm.edit(record: record),
          WeightItem(:final measurement) => WeightForm.edit(
            measurement: measurement,
          ),
          SupplementItem(:final intake) => SupplementForm.edit(intake: intake),
        },
      ),
    );
  }

  /// Deletes the record, but only after "Delete" in the dialog. Closing the
  /// dialog in any other way keeps it (AC-26.2).
  Future<void> _delete(TimelineItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        // Scrolls if large text does not fit.
        scrollable: true,
        title: const Text(Strings.deleteConfirmTitle),
        content: const Text(Strings.deleteConfirmMessage),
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
    setState(() {
      _deleting = true;
      _deleteFailed = false;
    });
    try {
      await switch (item) {
        MealTimelineItem() => _services.meal.delete(item.id),
        InsulinItem() => _services.insulin.delete(item.id),
        ExerciseItem() => _services.exercise.delete(item.id),
        WaterItem() => _services.water.delete(item.id),
        SleepItem() => _services.sleep.delete(item.id),
        WeightItem() => _services.weight.delete(item.id),
        SupplementItem() => _services.supplement.delete(item.id),
      };
    } on SaveFailed {
      if (mounted) {
        setState(() {
          _deleting = false;
          _deleteFailed = true;
        });
      }
      return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<TimelineItem?>(
      stream: _stored,
      builder: (context, snapshot) {
        // Once the record is gone, the last version stays on screen while the
        // screen closes.
        final item = _item = snapshot.data ?? _item;
        final units = UnitsScope.of(context);
        // A sleep's own date and time are those of its end, and what comes
        // before them is its start.
        final (before, dateLabel) = switch (item) {
          final SleepItem sleep => (
            [
              (Strings.sleepDateLabel, Strings.day(sleep.start)),
              (Strings.sleepTimeLabel, Strings.timeOfDay(sleep.start)),
            ],
            Strings.wakeDateLabel,
          ),
          _ => (const <(String, String)>[], Strings.dateLabel),
        };
        final (title, timeLabel, fields, notes) = switch (item) {
          MealTimelineItem(:final entry) => (
            Strings.typeMeal,
            Strings.timeLabel,
            [
              if (entry.meal.mealType case final mealType?)
                (Strings.mealTypeName, Strings.mealTypes[mealType]!),
              if (entry.meal.name case final name?) (Strings.customName, name),
            ],
            entry.meal.notes,
          ),
          InsulinItem(:final event) => (
            Strings.typeInsulin,
            Strings.timeLabel,
            [
              (Strings.amountLabel, Strings.insulinAmount(event.units)),
              if (event.insulinType case final insulinType?)
                (Strings.insulinTypeName, insulinType),
            ],
            event.notes,
          ),
          ExerciseItem(:final session) => (
            Strings.typeExercise,
            Strings.startTimeLabel,
            [
              (
                Strings.activityTypeLabel,
                Strings.activityTypes[session.activityType]!,
              ),
              if (session.customName case final customName?)
                (Strings.customName, customName),
              (Strings.durationLabel, Strings.duration(session.durationMin)),
              if (session.intensity case final intensity?)
                (Strings.intensityName, Strings.intensities[intensity]!),
            ],
            session.notes,
          ),
          WaterItem(:final entry) => (
            Strings.typeWater,
            Strings.timeLabel,
            [
              (
                Strings.amountLabel,
                UnitsFormatter.water(entry.amountMl, units.water),
              ),
            ],
            entry.notes,
          ),
          final SleepItem sleep => (
            Strings.typeSleep,
            Strings.wakeTimeLabel,
            [(Strings.durationLabel, Strings.duration(sleep.durationMin))],
            sleep.record.notes,
          ),
          WeightItem(:final measurement) => (
            Strings.typeWeight,
            Strings.timeLabel,
            [
              (
                Strings.weightLabel,
                UnitsFormatter.weight(measurement.weightKg, units.weight),
              ),
            ],
            measurement.notes,
          ),
          SupplementItem(:final intake) => (
            Strings.typeSupplement,
            Strings.timeLabel,
            [
              (Strings.supplementNameLabel, intake.name),
              if (Strings.supplementAmount(intake.amount, intake.amountUnit)
                  case final amount?)
                (Strings.amountLabel, amount),
            ],
            intake.notes,
          ),
        };
        // Stays open while deleting, so that it can show a failure.
        return PopScope(
          canPop: !_deleting,
          child: Scaffold(
            appBar: AppBar(title: Text(title)),
            body: SafeArea(
              child: SingleChildScrollView(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (label, value) in before) _Field(label, value),
                    _Field(dateLabel, Strings.day(item.time)),
                    _Field(timeLabel, Strings.timeOfDay(item.time)),
                    for (final (label, value) in fields) _Field(label, value),
                    if (item is MealTimelineItem)
                      ..._foods(item.entry.meal.name, item.foods),
                    if (item is SupplementItem) ..._nutrients(item.intake),
                    if (notes != null) _Field(Strings.notesLabel, notes),
                    Padding(
                      padding: const EdgeInsets.all(16),
                      child: Wrap(
                        spacing: 12,
                        runSpacing: 8,
                        children: [
                          FilledButton.icon(
                            onPressed: _deleting ? null : () => _edit(item),
                            icon: const Icon(Icons.edit_outlined),
                            label: const Text(Strings.edit),
                          ),
                          OutlinedButton.icon(
                            onPressed: _deleting ? null : () => _delete(item),
                            icon: const Icon(Icons.delete_outline),
                            label: const Text(Strings.delete),
                          ),
                        ],
                      ),
                    ),
                    if (_deleteFailed) _failedMessage(context),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }

  /// Whether [foods] is just the one food that a simple meal is stored as: it
  /// is named like the meal, and is 1 serving (SPEC §6.3).
  static bool _isSimpleMeal(String? mealName, List<FoodItem> foods) =>
      switch (foods) {
        [final food] =>
          food.name == mealName &&
              food.quantity == 1 &&
              food.quantityUnit == Strings.servingUnit,
        _ => false,
      };

  /// A meal's food items, each with what was recorded about it, and the
  /// meal's totals (FR-27). A simple meal has the totals alone: its one food
  /// would only repeat the meal.
  List<Widget> _foods(String? mealName, List<FoodItem> foods) => [
    if (!_isSimpleMeal(mealName, foods)) ...[
      const _Heading(Strings.foodItemsTitle),
      for (final food in foods)
        _Field(
          food.name,
          Strings.lines([
            Strings.quantity(food.quantity, food.quantityUnit),
            Strings.details([
              for (final nutrient in Nutrient.values)
                if (food.nutrients[nutrient] case final amount?)
                  Strings.namedNutrient(nutrient, amount),
            ]),
          ]),
        ),
    ],
    const _Heading(Strings.totalTitle),
    Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: MealTotalsList(foods),
    ),
  ];

  /// What a supplement record counts towards the day's micronutrients: its
  /// amount times the value of one piece, for each value it holds (AC-21.8). It
  /// is a copy made when the record was saved, so it never changes with the
  /// saved supplement it came from.
  List<Widget> _nutrients(SupplementIntake intake) {
    final amount = intake.amount;
    final perPiece = PieceNutrients.ofIntake(intake);
    if (amount == null || perPiece.isEmpty) return const [];
    return [
      const _Heading(Strings.supplementNutrientsTitle),
      for (final MapEntry(key: nutrient, value: value) in perPiece.entries)
        _Field(
          Strings.nutrientNames[nutrient]!,
          Strings.supplementNutrientLine(nutrient, amount, value),
        ),
    ];
  }

  /// The record is kept, and the user is told (SPEC §10.2).
  Widget _failedMessage(BuildContext context) => Padding(
    padding: const EdgeInsets.symmetric(horizontal: 16),
    // Read out by VoiceOver as soon as it appears.
    child: Semantics(
      liveRegion: true,
      child: Text(
        Strings.deleteFailed,
        style: TextStyle(color: Theme.of(context).colorScheme.error),
      ),
    ),
  );
}

/// The title of a part of the screen.
class _Heading extends StatelessWidget {
  const _Heading(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
    child: Semantics(
      header: true,
      child: Text(text, style: Theme.of(context).textTheme.titleMedium),
    ),
  );
}

/// A name and its value, read by VoiceOver as one.
class _Field extends StatelessWidget {
  const _Field(this.label, this.value);

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context).textTheme;
    return MergeSemantics(
      child: ListTile(
        title: Text(label, style: theme.labelLarge),
        subtitle: Text(value, style: theme.bodyLarge),
      ),
    );
  }
}
