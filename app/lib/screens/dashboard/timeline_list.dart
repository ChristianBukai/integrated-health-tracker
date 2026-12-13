import 'package:flutter/material.dart';

import '../../models/timeline_item.dart';
import '../../strings.dart';
import 'timeline_item_tile.dart';

/// A day's items from top to bottom, or "Nothing logged" (FR-06).
class TimelineList extends StatelessWidget {
  const TimelineList({super.key, required this.items});

  /// Already in the order to show.
  final List<TimelineItem> items;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      return const Center(child: Text(Strings.nothingLogged));
    }
    return ListView.builder(
      itemCount: items.length,
      itemBuilder: (context, index) =>
          TimelineItemTile(items[index], key: ValueKey(items[index].id)),
    );
  }
}
