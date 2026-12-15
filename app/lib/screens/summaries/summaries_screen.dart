import 'package:flutter/material.dart';

import '../../models/nutrient_totals.dart';
import '../../models/summary.dart';
import '../../services/units_formatter.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../dashboard/date_header.dart';

/// The Summaries tab: the records of a week or a month added up (FR-44 –
/// FR-46).
///
/// It shows counts, sums and averages only. An average counts only the days
/// that have data for it and says how many those are.
class SummariesScreen extends StatefulWidget {
  const SummariesScreen({super.key});

  @override
  State<SummariesScreen> createState() => _SummariesScreenState();
}

class _SummariesScreenState extends State<SummariesScreen> {
  late AppServices _services;

  var _kind = SummaryKind.week;

  /// A day inside the period shown, as midnight UTC (see `DateHeader`).
  DateTime? _day;

  /// Kept, so that a redraw does not query again.
  late Stream<PeriodSummary> _summary;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _services = ServicesScope.of(context);
    if (_day == null) _show(_kind, _today());
  }

  DateTime _today() {
    final now = _services.clock.localNow();
    return DateTime.utc(now.year, now.month, now.day);
  }

  void _show(SummaryKind kind, DateTime day) {
    _kind = kind;
    _day = day;
    _summary = _services.summaries.watch(kind, day);
  }

  @override
  Widget build(BuildContext context) {
    final period = SummaryPeriod.containing(_kind, _day!);
    final isWeek = _kind == SummaryKind.week;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.tabSummaries)),
      body: SafeArea(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: SegmentedButton<SummaryKind>(
                segments: const [
                  ButtonSegment(
                    value: SummaryKind.week,
                    label: Text(Strings.summaryWeek),
                  ),
                  ButtonSegment(
                    value: SummaryKind.month,
                    label: Text(Strings.summaryMonth),
                  ),
                ],
                selected: {_kind},
                showSelectedIcon: false,
                onSelectionChanged: (selection) =>
                    setState(() => _show(selection.single, _day!)),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
              child: Row(
                children: [
                  IconButton(
                    icon: const Icon(Icons.chevron_left),
                    tooltip: isWeek
                        ? Strings.previousWeek
                        : Strings.previousMonth,
                    onPressed: period.firstDay.isAfter(DateHeader.firstDay)
                        ? () => setState(
                            () => _show(_kind, period.previous.firstDay),
                          )
                        : null,
                  ),
                  Expanded(
                    child: Text(
                      isWeek
                          ? Strings.weekRange(period.firstDay, period.lastDay)
                          : Strings.monthName(period.firstDay),
                      textAlign: TextAlign.center,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.chevron_right),
                    tooltip: isWeek ? Strings.nextWeek : Strings.nextMonth,
                    onPressed: period.lastDay.isBefore(DateHeader.lastDay)
                        ? () =>
                              setState(() => _show(_kind, period.next.firstDay))
                        : null,
                  ),
                  TextButton(
                    onPressed: () => setState(() => _show(_kind, _today())),
                    child: Text(isWeek ? Strings.thisWeek : Strings.thisMonth),
                  ),
                ],
              ),
            ),
            const Divider(height: 1),
            Expanded(
              child: StreamBuilder<PeriodSummary>(
                // Another period starts empty, never with the previous one's
                // figures.
                key: ValueKey(period),
                stream: _summary,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text(Strings.openDataFailed));
                  }
                  final summary = snapshot.data;
                  // Nothing yet: the first result takes only a moment.
                  if (summary == null) return const SizedBox.shrink();
                  return _SummaryFigures(summary: summary);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The figures of one period, or the message that there are none.
class _SummaryFigures extends StatelessWidget {
  const _SummaryFigures({required this.summary});

  final PeriodSummary summary;

  /// One figure: its title, its value and, for an average, what it covers.
  /// Read by VoiceOver as one item.
  Widget _figure(String title, String value, [String? coverage]) =>
      MergeSemantics(
        child: ListTile(
          title: Text(title),
          subtitle: Text(Strings.lines([value, ?coverage])),
        ),
      );

  String _coverage(PeriodAverage average) =>
      Strings.averageCoverage(average.daysWithData, average.periodDays);

  @override
  Widget build(BuildContext context) {
    if (!summary.hasData) {
      return const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(Strings.noRecordsInPeriod, textAlign: TextAlign.center),
        ),
      );
    }
    final units = UnitsScope.of(context);
    final water = summary.water;
    final sleep = summary.sleepMinutes;
    final firstWeight = summary.firstWeight;
    final lastWeight = summary.lastWeight;
    final glucose = summary.glucose;
    // A few items only, so a column that scrolls is enough.
    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final nutrient in Nutrient.energyAndMacros)
            _figure(
              Strings.averageDailyNutrient(nutrient),
              summary.nutrition[nutrient] == null
                  ? Strings.notRecorded
                  : Strings.nutrientAmount(
                      nutrient,
                      summary.nutrition[nutrient]!.value,
                    ),
              summary.nutrition[nutrient] == null
                  ? null
                  : _coverage(summary.nutrition[nutrient]!),
            ),
          _figure(
            Strings.averageDailyWater,
            water == null
                ? Strings.notRecorded
                : UnitsFormatter.waterAverage(water.value, units.water),
            water == null ? null : _coverage(water),
          ),
          _figure(
            Strings.exerciseSummaryTitle,
            Strings.exerciseTotals(
              summary.exerciseSessions,
              summary.exerciseMinutes,
            ),
          ),
          _figure(
            Strings.averageSleepTitle,
            sleep == null
                ? Strings.notRecorded
                : Strings.duration(sleep.value.round()),
            sleep == null ? null : _coverage(sleep),
          ),
          _figure(
            Strings.weightSummaryTitle,
            firstWeight == null || lastWeight == null
                ? Strings.notRecorded
                : Strings.firstAndLastWeight(
                    UnitsFormatter.weight(firstWeight.weightKg, units.weight),
                    UnitsFormatter.weight(lastWeight.weightKg, units.weight),
                  ),
          ),
          _figure(
            Strings.supplementSummaryTitle,
            Strings.supplementRecords(summary.supplementRecords),
          ),
          // Only with imported readings. Numbers in the chosen unit and
          // nothing else: no rating of them (AC-23.3).
          if (glucose != null)
            _figure(
              Strings.glucoseSummaryTitle,
              Strings.lines([
                Strings.glucoseReadingCount(glucose.readingCount),
                Strings.glucoseAverage(
                  UnitsFormatter.glucose(glucose.mean, units.glucose),
                ),
                Strings.glucoseLowest(
                  UnitsFormatter.glucose(glucose.minimum, units.glucose),
                ),
                Strings.glucoseHighest(
                  UnitsFormatter.glucose(glucose.maximum, units.glucose),
                ),
                Strings.glucoseDaysWithReadings(
                  glucose.daysWithReadings,
                  glucose.periodDays,
                ),
              ]),
            ),
        ],
      ),
    );
  }
}
