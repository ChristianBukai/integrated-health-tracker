import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../data/repositories/meal_repository.dart';
import '../../models/nutrient_totals.dart';
import '../../services/nutrition_calculator.dart';
import '../../services/targets_service.dart';
import '../../services/timeline_service.dart';
import '../../services/units_formatter.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../glucose/glucose_screen.dart';

/// What one day's records add up to, with the targets in effect that day.
typedef DayFigures = ({
  Map<Nutrient, NutrientTotal> totals,
  int waterMl,
  DailyTargets targets,
});

/// Builds with one day's figures, and again after every change to its meals,
/// its supplements, its water or the targets (AC-02.5, AC-13.4, AC-13.6).
class DayFiguresBuilder extends StatefulWidget {
  const DayFiguresBuilder({
    super.key,
    required this.localDate,
    required this.builder,
  });

  /// The day, as a `local_date` text (`YYYY-MM-DD`).
  final String localDate;

  final Widget Function(BuildContext context, DayFigures figures) builder;

  @override
  State<DayFiguresBuilder> createState() => _DayFiguresBuilderState();
}

class _DayFiguresBuilderState extends State<DayFiguresBuilder> {
  /// Kept, so that a redraw does not query again.
  Stream<DayFigures>? _figures;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _figures ??= _watch();
  }

  @override
  void didUpdateWidget(DayFiguresBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.localDate != oldWidget.localDate) _figures = _watch();
  }

  Stream<DayFigures> _watch() {
    final services = ServicesScope.of(context);
    final date = widget.localDate;
    return latestOfEach<Object>([
      services.meal.watchByDate(date),
      services.water.watchByDate(date),
      services.targets.watchOn(date),
      services.supplement.watchByDate(date),
    ]).map((latest) {
      final meals = latest[0] as List<MealWithItems>;
      final water = latest[1] as List<WaterIntake>;
      return (
        totals: NutritionCalculator.dailyTotals(
          meals,
          supplements: latest[3] as List<SupplementIntake>,
        ),
        waterMl: water.fold(0, (sum, entry) => sum + entry.amountMl),
        targets: latest[2] as DailyTargets,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<DayFigures>(
      // Another day starts empty, never with the previous day's figures.
      key: ValueKey(widget.localDate),
      stream: _figures,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text(Strings.openDataFailed));
        }
        final figures = snapshot.data;
        // Nothing yet: the first result takes only a moment.
        if (figures == null) return const SizedBox.shrink();
        return widget.builder(context, figures);
      },
    );
  }
}

/// The short overview of a day at the top of the dashboard: energy, the three
/// macronutrients and water, each against its target if the user set one, and
/// how up to date the glucose data is (FR-07). Tapping it opens the nutrition
/// review.
///
/// It shows numbers only: no colour or wording rates them (AC-02.6).
class OverviewPanel extends StatelessWidget {
  const OverviewPanel({
    super.key,
    required this.localDate,
    required this.onTap,
  });

  final String localDate;

  /// Opens the nutrition review.
  final VoidCallback onTap;

  /// One measure: its name on the left and its figures on the right, or on two
  /// lines if large text does not fit on one.
  static Widget _measure(String name, String figures) => Wrap(
    alignment: WrapAlignment.spaceBetween,
    spacing: 12,
    children: [Text(name), Text(figures)],
  );

  @override
  Widget build(BuildContext context) {
    return DayFiguresBuilder(
      localDate: localDate,
      builder: (context, figures) => Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
        // Read by VoiceOver as one button.
        child: MergeSemantics(
          child: Semantics(
            button: true,
            child: Tooltip(
              message: Strings.nutritionReviewTitle,
              child: Card(
                margin: EdgeInsets.zero,
                clipBehavior: Clip.antiAlias,
                child: InkWell(
                  onTap: onTap,
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        Expanded(
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              for (final nutrient in Nutrient.energyAndMacros)
                                _measure(
                                  Strings.nutrientNames[nutrient]!,
                                  Strings.overviewNutrient(
                                    nutrient,
                                    figures.totals[nutrient]!,
                                    figures.targets.nutrition[nutrient],
                                  ),
                                ),
                              _measure(
                                Strings.typeWater,
                                UnitsFormatter.waterProgress(
                                  figures.waterMl,
                                  figures.targets.waterMl,
                                  UnitsScope.of(context).water,
                                ),
                              ),
                              // The same whatever day is shown: it is about
                              // the data as a whole.
                              GlucoseStatusBuilder(
                                builder: (context, status) => Text(
                                  status.newestReadingAtUtc == null
                                      ? Strings.noGlucoseData
                                      : glucoseStatusText(
                                          status,
                                          ServicesScope.of(context).clock,
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(width: 8),
                        const Icon(Icons.chevron_right),
                      ],
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
