import 'package:flutter/material.dart';

import '../../models/timeline_item.dart';
import '../../services/record_time.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import 'date_header.dart';
import 'timeline_list.dart';

/// The Today tab: one day's records on a timeline, starting with today (FR-01).
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late AppServices _services;

  /// The day shown, as midnight UTC (see [DateHeader]).
  DateTime? _day;

  /// That day's items. Kept, so that a redraw does not query again.
  late Stream<List<TimelineItem>> _items;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _services = ServicesScope.of(context);
    if (_day == null) _show(_today());
  }

  DateTime _today() {
    final now = _services.clock.localNow();
    return DateTime.utc(now.year, now.month, now.day);
  }

  void _show(DateTime day) {
    if (day == _day) return;
    _day = day;
    _items = _services.timeline.watchDay(localDateOf(day));
  }

  @override
  Widget build(BuildContext context) {
    final day = _day!;
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            DateHeader(
              day: day,
              today: _today,
              onDaySelected: (day) => setState(() => _show(day)),
            ),
            const Divider(height: 1),
            Expanded(
              child: StreamBuilder<List<TimelineItem>>(
                // A new day starts empty, never with the previous day's items.
                key: ValueKey(day),
                stream: _items,
                builder: (context, snapshot) {
                  if (snapshot.hasError) {
                    return const Center(child: Text(Strings.openDataFailed));
                  }
                  final items = snapshot.data;
                  // Nothing yet: the first result takes only a moment.
                  if (items == null) return const SizedBox.shrink();
                  return TimelineList(items: items);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
