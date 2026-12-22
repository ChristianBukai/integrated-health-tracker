import 'package:flutter/material.dart';

import '../../models/timeline_item.dart';
import '../../strings.dart';

/// Asks which kind of record to add (FR-08). The answer is null if the user
/// closes the chooser without picking one.
Future<TimelineItemType?> showAddEntryChooser(BuildContext context) =>
    showModalBottomSheet<TimelineItemType>(
      context: context,
      showDragHandle: true,
      // As tall as the list needs, so that all types show at once. Without it
      // the sheet stops at half the screen or so.
      isScrollControlled: true,
      useSafeArea: true,
      builder: (context) => const AddEntryChooser(),
    );

/// The icon and the name of a record type, as the lists of types show them.
(IconData, String) recordTypeLook(TimelineItemType type) => switch (type) {
  TimelineItemType.meal => (Icons.restaurant, Strings.typeMeal),
  TimelineItemType.insulin => (Icons.vaccines_outlined, Strings.typeInsulin),
  TimelineItemType.exercise => (Icons.fitness_center, Strings.typeExercise),
  TimelineItemType.water => (Icons.water_drop_outlined, Strings.typeWater),
  TimelineItemType.sleep => (Icons.bedtime_outlined, Strings.typeSleep),
  TimelineItemType.weight => (
    Icons.monitor_weight_outlined,
    Strings.typeWeight,
  ),
  TimelineItemType.supplement => (
    Icons.medication_outlined,
    Strings.typeSupplement,
  ),
};

/// The list of record types, one line each. Every type added to
/// [TimelineItemType] appears here.
class AddEntryChooser extends StatelessWidget {
  const AddEntryChooser({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      // Scrolls if the list is taller than the sheet.
      child: ListView(
        shrinkWrap: true,
        children: [
          for (final type in TimelineItemType.values) _tile(context, type),
        ],
      ),
    );
  }

  Widget _tile(BuildContext context, TimelineItemType type) {
    final (icon, label) = recordTypeLook(type);
    return ListTile(
      leading: Icon(icon),
      title: Text(label),
      onTap: () => Navigator.of(context).pop(type),
    );
  }
}
