import 'package:flutter/material.dart';

import '../../models/summary.dart';
import '../../strings.dart';
import '../dashboard/date_header.dart';

/// Which week or month is shown, and the ways to reach another one. Used by
/// the Summaries tab and by the week and month glucose graphs.
class PeriodHeader extends StatelessWidget {
  const PeriodHeader({
    super.key,
    required this.period,
    required this.today,
    required this.onDaySelected,
  });

  /// The period shown.
  final SummaryPeriod period;

  /// The device's current date, asked for at the moment it is needed.
  final DateTime Function() today;

  /// Called with a day inside the period to show.
  final ValueChanged<DateTime> onDaySelected;

  @override
  Widget build(BuildContext context) {
    final isWeek = period.kind == SummaryKind.week;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            tooltip: isWeek ? Strings.previousWeek : Strings.previousMonth,
            onPressed: period.firstDay.isAfter(DateHeader.firstDay)
                ? () => onDaySelected(period.previous.firstDay)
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
                ? () => onDaySelected(period.next.firstDay)
                : null,
          ),
          // Large text wraps onto two lines here instead of pushing the row
          // off the screen.
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 120),
            child: TextButton(
              onPressed: () => onDaySelected(today()),
              child: Text(
                isWeek ? Strings.thisWeek : Strings.thisMonth,
                textAlign: TextAlign.center,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
