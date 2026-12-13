import 'package:flutter/material.dart';

import '../../models/timeline_item.dart';
import '../../strings.dart';

/// One line of the timeline: the record type, the local time and the key
/// information of SPEC §6.1.
class TimelineItemTile extends StatelessWidget {
  const TimelineItemTile(this.item, {super.key});

  final TimelineItem item;

  @override
  Widget build(BuildContext context) {
    // The type is named in words as well, not only shown as an icon.
    final (icon, type, details) = switch (item) {
      WaterItem(:final entry) => (
        Icons.water_drop_outlined,
        Strings.typeWater,
        Strings.waterAmount(entry.amountMl),
      ),
    };
    // Read by VoiceOver as one item.
    return MergeSemantics(
      child: ListTile(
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
