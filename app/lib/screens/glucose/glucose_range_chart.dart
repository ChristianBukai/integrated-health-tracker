import 'dart:math' as math;

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../models/summary.dart';
import '../../services/glucose_chart_data.dart';
import '../../services/record_time.dart';
import '../../services/units_formatter.dart';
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

  /// The gap fl_chart leaves between an axis and its labels.
  static const _labelSpace = 8.0;

  /// The least room between two labels.
  static const _labelGap = 4.0;

  DateTime _day(int index) => DateTime.utc(
    period.firstDay.year,
    period.firstDay.month,
    period.firstDay.day + index,
  );

  /// The room [text] takes as an axis label, at the current text size and with
  /// the phone's Bold Text setting, which [Text] follows by itself.
  Size _labelSize(BuildContext context, String text) {
    var style = DefaultTextStyle.of(context).style
        .merge(Theme.of(context).textTheme.bodySmall);
    if (MediaQuery.boldTextOf(context)) {
      style = style.merge(const TextStyle(fontWeight: FontWeight.bold));
    }
    final painter = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final size = painter.size;
    painter.dispose();
    return size;
  }

  /// What is written under a day. With large text a week has room for the day
  /// numbers only.
  String _dayLabel(BuildContext context, DateTime day) =>
      period.kind == SummaryKind.week &&
          MediaQuery.textScalerOf(context).scale(10) <= 13
      ? Strings.weekdayAndNumber(day)
      : '${day.day}';

  @override
  Widget build(BuildContext context) {
    final unit = UnitsScope.of(context).glucose;
    final theme = Theme.of(context);
    // The room the labels need grows with the text size. The graph grows with
    // it, so that the lines keep their room.
    var dayLabel = Size.zero;
    for (var index = 0; index < period.dayCount; index++) {
      final size = _labelSize(context, _dayLabel(context, _day(index)));
      dayLabel = Size(
        math.max(dayLabel.width, size.width),
        math.max(dayLabel.height, size.height),
      );
    }
    final segments = glucoseHourlySegments(
      readings,
      unit,
      firstDay: period.firstDay,
    );
    final axis = glucoseAxis([
      for (final segment in segments)
        for (final point in segment) point.value,
    ], unit);
    // The values get the width the widest of them needs, so that none is
    // broken onto two lines.
    var valueWidth = GlucoseDayChart.valueAxisWidth;
    for (var value = axis.min; value <= axis.max; value += axis.interval) {
      final text = value.toStringAsFixed(unit == GlucoseUnit.mgDl ? 0 : 1);
      valueWidth = math.max(
        valueWidth,
        _labelSize(context, text).width + _labelSpace,
      );
    }
    final valueHeight = _labelSize(context, '0').height;
    // Half a value label reaches below the graph and above it: the days start
    // under it, and the heading stays clear of it.
    final daySpace = math.max(_labelSpace, valueHeight / 2 + _labelGap / 2);
    final top = math.max(0.0, valueHeight / 2 - _labelSpace);
    final dayAxis = math.max(dayAxisHeight, daySpace + dayLabel.height);
    final plotHeight = graphHeight - dayAxisHeight;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        GlucoseGraphHeading(unit: unit),
        const SizedBox(height: 8),
        SizedBox(
          height: top + plotHeight + dayAxis,
          child: Stack(
            children: [
              // The days on top say what VoiceOver needs to know.
              Positioned.fill(
                top: top,
                child: ExcludeSemantics(
                  child: LayoutBuilder(
                    builder: (context, constraints) => _graph(
                      context,
                      segments: segments,
                      axis: axis,
                      valueWidth: valueWidth,
                      plot: Size(constraints.maxWidth - valueWidth, plotHeight),
                      dayLabelWidth: dayLabel.width,
                      daySpace: daySpace,
                      dayAxis: dayAxis,
                      valueHeight: valueHeight,
                    ),
                  ),
                ),
              ),
              // One strip per day over the plot area: tapping it opens the
              // day, whether or not it has readings (AC-09.3).
              Positioned.fill(left: valueWidth, child: _days()),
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

  Widget _graph(
    BuildContext context, {
    required List<List<GlucoseHourPoint>> segments,
    required GlucoseAxis axis,
    required double valueWidth,
    required Size plot,
    required double dayLabelWidth,
    required double daySpace,
    required double dayAxis,
    required double valueHeight,
  }) {
    final unit = UnitsScope.of(context).glucose;
    final theme = Theme.of(context);
    final color = theme.colorScheme.tertiary;
    final isWeek = period.kind == SummaryKind.week;
    // Every day of a week and every seventh of a month is written, or fewer
    // where large text would make them run into each other.
    final dayWidth = plot.width / period.dayCount;
    var dayStep = isWeek ? 1 : 7;
    while (dayStep * dayWidth < dayLabelWidth + _labelGap &&
        dayStep < period.dayCount) {
      dayStep += isWeek ? 1 : 7;
    }
    final stepHeight = plot.height * axis.interval / (axis.max - axis.min);
    final valueEvery = math.max(
      1,
      ((valueHeight + _labelGap) / stepHeight).ceil(),
    );
    final dividers = theme.colorScheme.outlineVariant;

    return LineChart(
      duration: Duration.zero,
      LineChartData(
        minX: 0,
        maxX: (period.dayCount * _hoursPerDay).toDouble(),
        minY: axis.min,
        maxY: axis.max,
        // The days are written under their middle.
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
          leftTitles: glucoseValueTitles(
            context,
            axis,
            unit,
            labelEvery: valueEvery,
            width: valueWidth,
          ),
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: dayAxis,
              interval: dayStep * _hoursPerDay.toDouble(),
              minIncluded: false,
              maxIncluded: false,
              getTitlesWidget: (value, meta) {
                final index = value ~/ _hoursPerDay;
                // A label that would stick out past the edge of the screen is
                // left out. The graph has a little room to its right.
                final end = (index + 0.5) * dayWidth + dayLabelWidth / 2;
                if (end > plot.width + _labelSpace) {
                  return const SizedBox.shrink();
                }
                return SideTitleWidget(
                  meta: meta,
                  space: daySpace,
                  child: Text(
                    _dayLabel(context, _day(index)),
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
