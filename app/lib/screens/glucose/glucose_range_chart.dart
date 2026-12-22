import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../models/summary.dart';
import '../../services/glucose_chart_data.dart';
import '../../services/record_time.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import 'glucose_day_chart.dart';

/// The glucose of a week or a month, marked as imported (FR-21). A day without
/// readings stays empty, and tapping a day opens it.
///
/// It draws one averaged point per hour and nothing else: no bands, no colours
/// by value, no trend and no prediction (AC-08.5).
class GlucoseRangeChart extends StatelessWidget {
  const GlucoseRangeChart({
    super.key,
    required this.period,
    required this.readings,
    required this.onOpenDay,
  });

  final SummaryPeriod period;

  /// The period's readings, oldest first, at least one.
  final List<GlucoseReading> readings;

  /// Called with the tapped day, as midnight UTC.
  final ValueChanged<DateTime> onOpenDay;

  static const graphHeight = 220.0;

  /// The room below the graph for the days, at the normal text size: two lines.
  static const dayAxisHeight = 40.0;

  static const _hoursPerDay = Duration.hoursPerDay;

  DateTime _day(int index) => DateTime.utc(
    period.firstDay.year,
    period.firstDay.month,
    period.firstDay.day + index,
  );

  @override
  Widget build(BuildContext context) {
    final unit = UnitsScope.of(context).glucose;
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlucoseGraphHeading(unit: unit),
        const SizedBox(height: 8),
        SizedBox(
          height: graphHeight,
          child: Stack(
            children: [
              // The days on top say what VoiceOver needs to know.
              Positioned.fill(child: ExcludeSemantics(child: _graph(context))),
              // One strip per day over the plot area: tapping it opens the
              // day, whether or not it has readings (AC-09.3).
              Positioned.fill(
                left: glucoseValueAxisWidth(context),
                child: _days(),
              ),
            ],
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Text(Strings.rangeGraphNote, style: theme.textTheme.bodySmall),
        ),
      ],
    );
  }

  Widget _days() {
    final counts = <String, int>{};
    for (final reading in readings) {
      counts[reading.localDate] = (counts[reading.localDate] ?? 0) + 1;
    }
    return Row(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        for (var index = 0; index < period.dayCount; index++)
          Expanded(
            child: Semantics(
              button: true,
              label: Strings.glucoseGraphDay(
                _day(index),
                counts[localDateOf(_day(index))] ?? 0,
              ),
              child: GestureDetector(
                key: ValueKey(_day(index)),
                behavior: HitTestBehavior.opaque,
                onTap: () => onOpenDay(_day(index)),
              ),
            ),
          ),
      ],
    );
  }

  Widget _graph(BuildContext context) {
    final unit = UnitsScope.of(context).glucose;
    final theme = Theme.of(context);
    final color = theme.colorScheme.tertiary;
    final textScaler = MediaQuery.textScalerOf(context);
    final segments = glucoseHourlySegments(
      readings,
      unit,
      firstDay: period.firstDay,
    );
    final axis = glucoseAxis([
      for (final segment in segments)
        for (final point in segment) point.value,
    ], unit);
    final isWeek = period.kind == SummaryKind.week;
    // With large text a week has room for the day numbers only.
    final weekdays = isWeek && textScaler.scale(10) <= 13;
    final dividers = theme.colorScheme.outlineVariant;

    return LineChart(
      duration: Duration.zero,
      LineChartData(
        minX: 0,
        maxX: (period.dayCount * _hoursPerDay).toDouble(),
        minY: axis.min,
        maxY: axis.max,
        // The days are written under their middle: every day of a week, every
        // seventh of a month.
        baselineX: _hoursPerDay / 2,
        lineBarsData: [
          for (final segment in segments)
            LineChartBarData(
              spots: [
                for (final point in segment)
                  FlSpot(point.hour + 0.5, point.value),
              ],
              color: color,
              barWidth: 1.5,
              // A lone point has no line, so it gets a dot.
              dotData: FlDotData(show: segment.length == 1),
            ),
        ],
        lineTouchData: const LineTouchData(enabled: false),
        // Lines between the days, so that an empty one can be seen.
        extraLinesData: ExtraLinesData(
          verticalLines: [
            for (var index = 1; index < period.dayCount; index++)
              VerticalLine(
                x: (index * _hoursPerDay).toDouble(),
                color: dividers,
                strokeWidth: 0.5,
              ),
          ],
        ),
        gridData: FlGridData(
          drawVerticalLine: false,
          horizontalInterval: axis.interval,
        ),
        titlesData: FlTitlesData(
          topTitles: const AxisTitles(),
          rightTitles: const AxisTitles(),
          leftTitles: glucoseValueTitles(context, axis, unit),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: textScaler.scale(dayAxisHeight),
              interval: (isWeek ? 1 : 7) * _hoursPerDay.toDouble(),
              minIncluded: false,
              maxIncluded: false,
              getTitlesWidget: (value, meta) {
                final day = _day(value ~/ _hoursPerDay);
                return SideTitleWidget(
                  meta: meta,
                  child: Text(
                    weekdays ? Strings.weekdayAndNumber(day) : '${day.day}',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall,
                  ),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
