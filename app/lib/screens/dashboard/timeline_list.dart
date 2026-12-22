import 'package:flutter/material.dart';

import '../../models/timeline_item.dart';
import '../../strings.dart';
import 'timeline_item_tile.dart';

/// A day's items from top to bottom, or "Nothing logged" with a button to add
/// an entry (FR-06). It is a sliver: a part of the dashboard's scroll view.
class TimelineList extends StatelessWidget {
  const TimelineList({
    super.key,
    required this.items,
    required this.onAdd,
    required this.onOpen,
  });

  /// Already in the order to show.
  final List<TimelineItem> items;

  /// Opens the add-entry chooser.
  final VoidCallback onAdd;

  /// Opens the detail view of the item tapped.
  final ValueChanged<TimelineItem> onOpen;

  @override
  Widget build(BuildContext context) {
    if (items.isEmpty) {
      // In the middle of the room that is left, or below it if large text does
      // not fit.
      return SliverFillRemaining(
        hasScrollBody: false,
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Text(Strings.nothingLogged),
              const SizedBox(height: 16),
              FilledButton.tonalIcon(
                onPressed: onAdd,
                icon: const Icon(Icons.add),
                label: const Text(Strings.add),
              ),
            ],
          ),
        ),
      );
    }
    return SliverPadding(
      // Room to scroll the last item out from under the floating buttons.
      padding: const EdgeInsets.only(bottom: 144),
      sliver: SliverList.builder(
        itemCount: items.length,
        itemBuilder: (context, index) => TimelineItemTile(
          items[index],
          key: ValueKey(items[index].id),
          onTap: () => onOpen(items[index]),
        ),
      ),
    );
  }
}
