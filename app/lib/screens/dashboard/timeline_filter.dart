import 'package:flutter/material.dart';

import '../../models/timeline_item.dart';
import '../../strings.dart';
import '../entry_forms/add_entry_chooser.dart';

/// The floating button that opens the type filter (FR-10). While a type is
/// hidden it reads "Filter on" (AC-04.3): the indicator is words and an icon,
/// not colour alone.
class FilterButton extends StatelessWidget {
  const FilterButton({
    super.key,
    required this.active,
    required this.onPressed,
  });

  /// Whether at least one type is hidden.
  final bool active;

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) => active
      ? FilledButton.tonalIcon(
          onPressed: onPressed,
          icon: const Icon(Icons.filter_alt),
          label: const Text(Strings.filterOn),
        )
      : IconButton.filledTonal(
          tooltip: Strings.filter,
          onPressed: onPressed,
          icon: const Icon(Icons.filter_list),
        );
}

/// Stands where the timeline would, when the filter hides all of a day's
/// records: the day is not empty.
class AllHidden extends StatelessWidget {
  const AllHidden({super.key, required this.onShowAll});

  final VoidCallback onShowAll;

  @override
  Widget build(BuildContext context) => Padding(
    // Room to scroll the button out from under the floating buttons.
    padding: const EdgeInsets.fromLTRB(16, 16, 16, 144),
    child: Column(
      children: [
        const Text(Strings.allHidden, textAlign: TextAlign.center),
        const SizedBox(height: 16),
        OutlinedButton(
          onPressed: onShowAll,
          child: const Text(Strings.showAll),
        ),
      ],
    ),
  );
}

/// Opens the list of record types with a switch each. [hidden] are the types
/// hidden now; [onChanged] gets the new set after every change.
Future<void> showTimelineFilter(
  BuildContext context, {
  required Set<TimelineItemType> hidden,
  required ValueChanged<Set<TimelineItemType>> onChanged,
}) => showModalBottomSheet<void>(
  context: context,
  showDragHandle: true,
  // As tall as the list needs, like the add-entry chooser.
  isScrollControlled: true,
  useSafeArea: true,
  builder: (context) =>
      TimelineFilterSheet(hidden: hidden, onChanged: onChanged),
);

/// The content of the filter: a switch per record type, on while the type is
/// shown.
class TimelineFilterSheet extends StatefulWidget {
  const TimelineFilterSheet({
    super.key,
    required this.hidden,
    required this.onChanged,
  });

  final Set<TimelineItemType> hidden;
  final ValueChanged<Set<TimelineItemType>> onChanged;

  @override
  State<TimelineFilterSheet> createState() => _TimelineFilterSheetState();
}

class _TimelineFilterSheetState extends State<TimelineFilterSheet> {
  late Set<TimelineItemType> _hidden = widget.hidden;

  void _change(Set<TimelineItemType> hidden) {
    setState(() => _hidden = hidden);
    widget.onChanged(hidden);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      // Scrolls if the list is taller than the sheet.
      child: ListView(
        shrinkWrap: true,
        children: [
          ListTile(
            title: Text(
              Strings.filterTitle,
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          for (final type in TimelineItemType.values) _switch(type),
          Padding(
            padding: const EdgeInsets.all(8),
            child: TextButton(
              onPressed: _hidden.isEmpty ? null : () => _change(const {}),
              child: const Text(Strings.showAll),
            ),
          ),
        ],
      ),
    );
  }

  Widget _switch(TimelineItemType type) {
    final (icon, label) = recordTypeLook(type);
    return SwitchListTile(
      secondary: Icon(icon),
      title: Text(label),
      value: !_hidden.contains(type),
      onChanged: (shown) =>
          _change(shown ? _hidden.difference({type}) : _hidden.union({type})),
    );
  }
}
