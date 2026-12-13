import 'package:flutter/material.dart';

import '../../strings.dart';

/// The top of the dashboard: which day is shown, and the ways to reach another
/// one (FR-04).
///
/// A day is a date without a time, held as midnight UTC, so that adding a day
/// is never thrown off by daylight saving.
class DateHeader extends StatelessWidget {
  const DateHeader({
    super.key,
    required this.day,
    required this.today,
    required this.onDaySelected,
  });

  /// The first and last day that can be chosen.
  static final firstDay = DateTime.utc(2000);
  static final lastDay = DateTime.utc(2100, 12, 31);

  /// The day shown.
  final DateTime day;

  /// The device's current date, asked for at the moment it is needed.
  final DateTime Function() today;

  final ValueChanged<DateTime> onDaySelected;

  DateTime _daysAway(int days) =>
      DateTime.utc(day.year, day.month, day.day + days);

  Future<void> _pickDate(BuildContext context) async {
    // The picker works with local dates.
    DateTime local(DateTime date) => DateTime(date.year, date.month, date.day);
    final picked = await showDatePicker(
      context: context,
      initialDate: local(day),
      firstDate: local(firstDay),
      lastDate: local(lastDay),
      currentDate: local(today()),
    );
    if (picked != null) {
      onDaySelected(DateTime.utc(picked.year, picked.month, picked.day));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.chevron_left),
            tooltip: Strings.previousDay,
            onPressed: day.isAfter(firstDay)
                ? () => onDaySelected(_daysAway(-1))
                : null,
          ),
          Expanded(
            child: Tooltip(
              message: Strings.chooseDate,
              child: TextButton.icon(
                icon: const Icon(Icons.calendar_today_outlined),
                label: Text(Strings.day(day), textAlign: TextAlign.center),
                onPressed: () => _pickDate(context),
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.chevron_right),
            tooltip: Strings.nextDay,
            onPressed: day.isBefore(lastDay)
                ? () => onDaySelected(_daysAway(1))
                : null,
          ),
          TextButton(
            onPressed: () => onDaySelected(today()),
            child: const Text(Strings.goToToday),
          ),
        ],
      ),
    );
  }
}
