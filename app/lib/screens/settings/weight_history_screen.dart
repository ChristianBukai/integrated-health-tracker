import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../services/record_time.dart';
import '../../services/units_formatter.dart';
import '../../services_scope.dart';
import '../../strings.dart';

/// Settings → Weight history: every recorded weight, newest first (FR-40,
/// AC-18.4). It only lists what was recorded.
class WeightHistoryScreen extends StatefulWidget {
  const WeightHistoryScreen({super.key});

  @override
  State<WeightHistoryScreen> createState() => _WeightHistoryScreenState();
}

class _WeightHistoryScreenState extends State<WeightHistoryScreen> {
  /// Kept, so that a redraw does not query again.
  Stream<List<WeightMeasurement>>? _weights;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _weights ??= ServicesScope.of(context).weight.watchAll();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.weightHistoryTitle)),
      body: StreamBuilder<List<WeightMeasurement>>(
        stream: _weights,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text(Strings.openDataFailed));
          }
          final weights = snapshot.data;
          // Nothing yet: the first result takes only a moment.
          if (weights == null) return const SizedBox.shrink();
          if (weights.isEmpty) {
            return const Center(child: Text(Strings.noWeights));
          }
          final unit = UnitsScope.of(context).weight;
          return ListView.builder(
            itemCount: weights.length,
            itemBuilder: (context, index) {
              final measurement = weights[index];
              // Read by VoiceOver as one item.
              return MergeSemantics(
                key: ValueKey(measurement.id),
                child: ListTile(
                  title: Text(
                    UnitsFormatter.weight(measurement.weightKg, unit),
                  ),
                  subtitle: Text(
                    Strings.dayAndTime(
                      wallTimeOf(
                        measurement.occurredAtUtc,
                        measurement.utcOffsetMin,
                      ),
                    ),
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }
}
