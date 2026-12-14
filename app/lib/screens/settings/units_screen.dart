import 'package:flutter/material.dart';

import '../../data/repositories/repository_support.dart';
import '../../services/units_formatter.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../entry_forms/entry_form_fields.dart';

/// Settings → Units: the units glucose, weight and water are shown in (FR-55).
///
/// A choice is stored as soon as it is tapped. It changes only how values are
/// shown and typed, never a saved record.
class UnitsScreen extends StatefulWidget {
  const UnitsScreen({super.key});

  @override
  State<UnitsScreen> createState() => _UnitsScreenState();
}

class _UnitsScreenState extends State<UnitsScreen> {
  bool _saveFailed = false;

  Future<void> _store(Future<void> Function() write) async {
    setState(() => _saveFailed = false);
    try {
      await write();
    } on SaveFailed {
      if (mounted) setState(() => _saveFailed = true);
    }
  }

  /// One measure with its units. [choices] maps the stored value of each unit
  /// to its name.
  Widget _choice({
    required String label,
    required Map<String, String> choices,
    required String selected,
    required Future<void> Function(String code) store,
  }) => Padding(
    padding: const EdgeInsets.only(top: 16),
    child: EntryChoiceField(
      label: label,
      choices: choices,
      selected: selected,
      // Tapping the unit already chosen leaves it chosen.
      onSelected: (code, nowSelected) {
        if (nowSelected) _store(() => store(code));
      },
    ),
  );

  @override
  Widget build(BuildContext context) {
    final units = UnitsScope.of(context);
    final settings = ServicesScope.of(context).settings;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.unitsTitle)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Text(Strings.unitsHelp),
              _choice(
                label: Strings.glucoseUnitLabel,
                choices: {
                  for (final unit in GlucoseUnit.values) unit.code: unit.label,
                },
                selected: units.glucose.code,
                store: (code) => settings.update(glucoseUnit: code),
              ),
              _choice(
                label: Strings.typeWeight,
                choices: {
                  for (final unit in WeightUnit.values) unit.code: unit.label,
                },
                selected: units.weight.code,
                store: (code) => settings.update(weightUnit: code),
              ),
              _choice(
                label: Strings.typeWater,
                choices: {
                  for (final unit in WaterUnit.values)
                    unit.code: unit == WaterUnit.flOz
                        ? Strings.unitFlOzUs
                        : unit.label,
                },
                selected: units.water.code,
                store: (code) => settings.update(waterUnit: code),
              ),
              if (_saveFailed)
                Padding(
                  padding: const EdgeInsets.only(top: 16),
                  // Read out by VoiceOver as soon as it appears.
                  child: Semantics(
                    liveRegion: true,
                    child: Text(
                      Strings.saveFailed,
                      style: TextStyle(
                        color: Theme.of(context).colorScheme.error,
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
