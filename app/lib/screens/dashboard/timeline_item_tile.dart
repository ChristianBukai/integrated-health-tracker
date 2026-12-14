import 'package:flutter/material.dart';

import '../../models/nutrient_totals.dart';
import '../../models/timeline_item.dart';
import '../../services/nutrition_calculator.dart';
import '../../services/units_formatter.dart';
import '../../services_scope.dart';
import '../../strings.dart';

/// One line of the timeline: the record type, the local time and the key
/// information of SPEC §6.1.
class TimelineItemTile extends StatelessWidget {
  const TimelineItemTile(this.item, {super.key, this.onTap});

  final TimelineItem item;

  /// Opens the record's detail view.
  final VoidCallback? onTap;

  /// The meal's name, or else its type, its energy and, on a second line, its
  /// macronutrients (SPEC §6.1).
  static String _mealDetails(MealTimelineItem item) {
    final meal = item.entry.meal;
    final totals = NutritionCalculator.totals(item.foods);
    return Strings.lines([
      Strings.details([
        meal.name ?? Strings.mealTypes[meal.mealType],
        Strings.mealEnergy(totals[Nutrient.kcal]!),
      ]),
      Strings.details([
        for (final nutrient in [Nutrient.carbs, Nutrient.protein, Nutrient.fat])
          Strings.mealMacro(nutrient, totals[nutrient]!),
      ]),
    ]);
  }

  @override
  Widget build(BuildContext context) {
    final units = UnitsScope.of(context);
    // The type is named in words as well, not only shown as an icon.
    final (icon, type, details) = switch (item) {
      final MealTimelineItem meal => (
        Icons.restaurant,
        Strings.typeMeal,
        _mealDetails(meal),
      ),
      InsulinItem(:final event) => (
        Icons.vaccines_outlined,
        Strings.typeInsulin,
        Strings.details([
          Strings.insulinAmount(event.units),
          event.insulinType,
        ]),
      ),
      ExerciseItem(:final session) => (
        Icons.fitness_center,
        Strings.typeExercise,
        Strings.details([
          // The user's own name for it, or else its type.
          session.customName ?? Strings.activityTypes[session.activityType],
          Strings.duration(session.durationMin),
        ]),
      ),
      WaterItem(:final entry) => (
        Icons.water_drop_outlined,
        Strings.typeWater,
        UnitsFormatter.water(entry.amountMl, units.water),
      ),
      final SleepItem sleep => (
        Icons.bedtime_outlined,
        Strings.typeSleep,
        Strings.details([
          Strings.sleepTimes(sleep.start, sleep.time),
          Strings.duration(sleep.durationMin),
        ]),
      ),
      WeightItem(:final measurement) => (
        Icons.monitor_weight_outlined,
        Strings.typeWeight,
        UnitsFormatter.weight(measurement.weightKg, units.weight),
      ),
      SupplementItem(:final intake) => (
        Icons.medication_outlined,
        Strings.typeSupplement,
        Strings.details([
          intake.name,
          Strings.supplementAmount(intake.amount, intake.amountUnit),
        ]),
      ),
    };
    // Read by VoiceOver as one item.
    return MergeSemantics(
      child: ListTile(
        onTap: onTap,
        leading: Icon(icon),
        title: Text(type),
        subtitle: Text(details),
        trailing: Text(
          Strings.timeOfDay(item.time),
          style: Theme.of(context).textTheme.titleMedium,
        ),
      ),
    );
  }
}
