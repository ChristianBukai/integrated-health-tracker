import 'package:flutter/material.dart';

import '../../models/nutrient_totals.dart';
import '../../services/nutrition_calculator.dart';
import '../../services/record_time.dart';
import '../../strings.dart';
import 'overview_panel.dart';

/// One day's nutrition against the user's targets: for each nutrient what was
/// consumed and, where there is a target, the target and what remains of it or
/// by how much it is exceeded (FR-32).
///
/// Energy and the macronutrients are always listed. A micronutrient is listed
/// if the day has a value for it or the user set a target for it.
class NutritionReviewScreen extends StatelessWidget {
  const NutritionReviewScreen({super.key, required this.day});

  /// The day shown, as midnight UTC.
  final DateTime day;

  static bool _listed(Nutrient nutrient, DayFigures figures) =>
      Nutrient.energyAndMacros.contains(nutrient) ||
      figures.totals[nutrient]!.amount != null ||
      figures.targets.nutrition[nutrient] != null;

  static Widget _nutrient(Nutrient nutrient, DayFigures figures) {
    final total = figures.totals[nutrient]!;
    final consumed = total.amount;
    final target = figures.targets.nutrition[nutrient];
    // Without a recorded value there is nothing to take from the target.
    final progress = consumed == null
        ? null
        : Strings.progressLine(
            nutrient,
            NutritionCalculator.progress(consumed, target),
          );
    // Read by VoiceOver as one item.
    return MergeSemantics(
      key: ValueKey(nutrient),
      child: ListTile(
        title: Text(Strings.nutrientNames[nutrient]!),
        subtitle: Text(
          Strings.lines([
            Strings.consumedLine(nutrient, total),
            if (target != null) Strings.targetLine(nutrient, target),
            ?progress,
          ]),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.nutritionReviewTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Text(
                  Strings.day(day),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
              DayFiguresBuilder(
                localDate: localDateOf(day),
                builder: (context, figures) => Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final nutrient in Nutrient.values)
                      if (_listed(nutrient, figures))
                        _nutrient(nutrient, figures),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
