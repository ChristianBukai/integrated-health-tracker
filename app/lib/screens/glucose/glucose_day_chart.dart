import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../services/glucose_chart_data.dart';
import '../../services/record_time.dart';
import '../../services/units_formatter.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../entry_detail/entry_detail_screen.dart';

/// Builds with the glucose readings of one day or of several, oldest first, and
/// again after every change to them.
class ReadingsBuilder extends StatefulWidget {
  const ReadingsBuilder({
    super.key,
    required this.firstDate,
    required this.lastDate,
    required this.builder,
  });

  /// The first and the last day, both included, as `local_date` texts
  /// (`YYYY-MM-DD`).
  final String firstDate;
  final String lastDate;

  final Widget Function(BuildContext context, List<GlucoseReading> readings)
  builder;

  @override
  State<ReadingsBuilder> createState() => _ReadingsBuilderState();
}

class _ReadingsBuilderState extends State<ReadingsBuilder> {
  /// Kept, so that a redraw does not query again.
  Stream<List<GlucoseReading>>? _readings;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _readings ??= _watch();
  }

  @override
  void didUpdateWidget(ReadingsBuilder oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.firstDate != oldWidget.firstDate ||
        widget.lastDate != oldWidget.lastDate) {
      _readings = _watch();
    }
  }

  Stream<List<GlucoseReading>> _watch() =>
      ServicesScope.of(context).glucose
          .watchInRange(widget.firstDate, widget.lastDate);

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<GlucoseReading>>(
      // Another day or period starts empty, never with the previous one's
      // readings.
      key: ValueKey((widget.firstDate, widget.lastDate)),
      stream: _readings,
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Center(child: Text(Strings.openDataFailed));
        }
        final readings = snapshot.data;
        // Nothing yet: the first result takes only a moment.
        if (readings == null) return const SizedBox.shrink();
        return widget.builder(context, readings);
      },
    );
  }
}

/// A glucose graph's title with its unit, and where the values come from: in
/// words and with an icon, so that it does not rest on colour (AC-01.8). Read
/// by VoiceOver as one.
class GlucoseGraphHeading extends StatelessWidget {
  const GlucoseGraphHeading({super.key, required this.unit});

  final GlucoseUnit unit;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return MergeSemantics(
      child: Wrap(
        alignment: WrapAlignment.spaceBetween,
        crossAxisAlignment: WrapCrossAlignment.center,
        spacing: 12,
        children: [
          Text(
            Strings.glucoseGraphTitle(unit.label),
            style: theme.textTheme.titleSmall,
          ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(
                Icons.monitor_heart_outlined,
                size: 16,
                color: theme.colorScheme.tertiary,
              ),
              const SizedBox(width: 4),
              Flexible(
                child: Text(
                  Strings.importedFromAppleHealth,
                  style: theme.textTheme.labelMedium,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// The room left of a glucose graph for the values, at the current text size.
double glucoseValueAxisWidth(BuildContext context) =>
    MediaQuery.textScalerOf(context).scale(GlucoseDayChart.valueAxisWidth);

/// The values written left of a glucose graph, already in the chosen [unit]:
/// whole numbers in mg/dL, one decimal in mmol/L (AC-08.4). Only every
/// [labelEvery]th step from the bottom is written, where each would not fit.
/// [width] is the room for them, if not [glucoseValueAxisWidth].
AxisTitles glucoseValueTitles(
  BuildContext context,
  GlucoseAxis axis,
  GlucoseUnit unit, {
  int labelEvery = 1,
  double? width,
}) {
  final labels = Theme.of(context).textTheme.bodySmall;
  return AxisTitles(
    sideTitles: SideTitles(
      showTitles: true,
      reservedSize: width ?? glucoseValueAxisWidth(context),
      interval: axis.interval,
      getTitlesWidget: (value, meta) =>
          ((value - axis.min) / axis.interval).round() % labelEvery != 0
          ? const SizedBox.shrink()
          : SideTitleWidget(
              meta: meta,
              child: Text(
                value.toStringAsFixed(unit == GlucoseUnit.mgDl ? 0 : 1),
                style: labels,
              ),
            ),
    ),
  );
}

/// One day's glucose from midnight to midnight, marked as imported (FR-19,
/// FR-20). Tapping it shows one reading's value and time, and that line opens
/// the reading.
///
/// It draws the readings and nothing else: no bands, no colours by value, no
/// trend and no prediction (AC-08.5).
class GlucoseDayChart extends StatefulWidget {
  const GlucoseDayChart({super.key, required this.readings});

  /// One day's readings, oldest first, at least one.
  final List<GlucoseReading> readings;

  /// The room left of the graph for the values and below it for the times, at
  /// the normal text size.
  static const valueAxisWidth = 44.0;
  static const timeAxisHeight = 24.0;

  static const graphHeight = 200.0;

  @override
  State<GlucoseDayChart> createState() => _GlucoseDayChartState();
}

class _GlucoseDayChartState extends State<GlucoseDayChart> {
  /// The reading tapped last, if any.
  String? _selectedId;

  void _onTouch(
    FlTouchEvent event,
    LineTouchResponse? response,
    List<List<GlucosePoint>> segments,
  ) {
    // Not on touch-down: starting to scroll the screen must not select.
    if (event is! FlTapUpEvent &&
        event is! FlPanStartEvent &&
        event is! FlPanUpdateEvent &&
        event is! FlLongPressStart &&
        event is! FlLongPressMoveUpdate) {
      return;
    }
    final spots = response?.lineBarSpots;
    // The nearest comes first.
    final touched = spots == null || spots.isEmpty ? null : spots.first;
    // A tap away from every reading puts the selection away; a finger sliding
    // over a gap keeps it.
    if (touched == null && event is! FlTapUpEvent) return;
    setState(() {
      _selectedId = touched == null
          ? null
          : segments[touched.barIndex][touched.spotIndex].reading.id;
    });
  }

  void _open(GlucoseReading reading) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (context) => GlucoseReadingDetailScreen(reading: reading),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final unit = UnitsScope.of(context).glucose;
    final theme = Theme.of(context);
    final segments = glucoseSegments(widget.readings, unit);
    final selected = widget.readings
        .where((reading) => reading.id == _selectedId)
        .firstOrNull;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlucoseGraphHeading(unit: unit),
        const SizedBox(height: 8),
        Semantics(
          label: Strings.glucoseGraphDescription(widget.readings.length),
          child: ExcludeSemantics(
            child: SizedBox(
              height: GlucoseDayChart.graphHeight,
              child: _graph(context, segments, unit, selected),
            ),
          ),
        ),
        if (selected == null)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 8),
            child: Text(Strings.tapGraph, style: theme.textTheme.bodySmall),
          )
        else
          _selection(selected, unit),
      ],
    );
  }

  /// The tapped reading's value, unit and time (AC-08.2), read out by
  /// VoiceOver when it changes.
  Widget _selection(GlucoseReading reading, GlucoseUnit unit) => Semantics(
    liveRegion: true,
    child: MergeSemantics(
      child: ListTile(
        contentPadding: EdgeInsets.zero,
        title: Text(UnitsFormatter.glucose(reading.valueMgDl, unit)),
        subtitle: Text(
          Strings.timeOfDay(
            wallTimeOf(reading.occurredAtUtc, reading.utcOffsetMin),
          ),
        ),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => _open(reading),
      ),
    ),
  );

  Widget _graph(
    BuildContext context,
    List<List<GlucosePoint>> segments,
    GlucoseUnit unit,
    GlucoseReading? selected,
  ) {
    final color = Theme.of(context).colorScheme.tertiary;
    final textScaler = MediaQuery.textScalerOf(context);
    final labels = Theme.of(context).textTheme.bodySmall;
    final axis = glucoseAxis([
      for (final segment in segments)
        for (final point in segment) point.value,
    ], unit);
    // Fewer times along the bottom when large text would make them collide.
    final hours = textScaler.scale(10) > 15 ? 12 : 6;

    return LineChart(
      duration: Duration.zero,
      LineChartData(
        minX: 0,
        maxX: minutesPerDay.toDouble(),
        minY: axis.min,
        maxY: axis.max,
        lineBarsData: [
          for (final segment in segments)
            LineChartBarData(
              spots: [
                for (final point in segment)
                  FlSpot(point.minuteOfDay, point.value),
              ],
              color: color,
              barWidth: 2,
              // A lone reading has no line, so it gets a dot.
              dotData: FlDotData(show: segment.length == 1),
              showingIndicators: [
                for (final (index, point) in segment.indexed)
                  if (point.reading.id == selected?.id) index,
              ],
            ),
        ],
        lineTouchData: LineTouchData(
          // The reading is shown below the graph, not in a bubble.
          handleBuiltInTouches: false,
          touchCallback: (event, response) =>
              _onTouch(event, response, segments),
        ),
        gridData: FlGridData(
          verticalInterval: hours * 60,
          horizontalInterval: axis.interval,
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: glucoseValueTitles(context, axis, unit),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: textScaler.scale(GlucoseDayChart.timeAxisHeight),
              interval: hours * 60,
              getTitlesWidget: (value, meta) => SideTitleWidget(
                meta: meta,
                // Keeps the first and last time inside the graph.
                fitInside: SideTitleFitInsideData.fromTitleMeta(meta),
                child: Text(Strings.hourOfDay(value ~/ 60), style: labels),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
