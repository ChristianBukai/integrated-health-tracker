import 'package:flutter/material.dart';

import '../../platform/healthkit_adapter.dart';
import '../../strings.dart';

/// A temporary screen to find out whether the sideloaded app can read glucose
/// from Apple Health (SPIKE-01, DESIGN §10.5). Step 16 removes it.
///
/// Nothing it reads is stored: the readings are only shown on screen.
class HealthKitProbeScreen extends StatefulWidget {
  const HealthKitProbeScreen({super.key, this.adapter, this.now = DateTime.now});

  /// Tests pass their own adapter; the app uses the real one.
  final HealthKitAdapter? adapter;

  /// The current time, fixed in tests.
  final DateTime Function() now;

  @override
  State<HealthKitProbeScreen> createState() => _HealthKitProbeScreenState();
}

class _HealthKitProbeScreenState extends State<HealthKitProbeScreen> {
  late final HealthKitAdapter _adapter = widget.adapter ?? HealthKitAdapter();

  bool _busy = false;

  /// The result of the last button press, as lines of text.
  List<String> _messages = const [];

  /// The readings listed after "Last 24 h".
  List<GlucoseSample> _samples = const [];

  /// Runs one button's action and shows what came out of it.
  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _messages = const [];
      _samples = const [];
    });
    try {
      await action();
    } catch (error) {
      // The technical detail is shown so that it can be copied into the
      // spike notes.
      _messages = [Strings.probeFailed, '$error'];
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _requestAccess() async {
    final finished = await _adapter.requestReadAccess();
    _messages = [
      finished ? Strings.probeRequestFinished : Strings.probeRequestFailed,
    ];
  }

  Future<void> _readLast24Hours() async {
    final end = widget.now();
    final samples = await _adapter.readGlucose(
      end.subtract(const Duration(hours: 24)),
      end,
    );
    _samples = samples;
    _messages = [
      Strings.probeReadingCount(samples.length),
      if (samples.isEmpty) Strings.probeNoReadings,
    ];
  }

  /// Counts and times a 90-day read. The readings themselves are not shown.
  Future<void> _read90Days() async {
    final end = widget.now();
    final stopwatch = Stopwatch()..start();
    final samples = await _adapter.readGlucose(
      end.subtract(const Duration(days: 90)),
      end,
    );
    stopwatch.stop();
    final seconds = (stopwatch.elapsedMilliseconds / 1000).toStringAsFixed(1);
    _messages = [
      Strings.probeReadingCount(samples.length),
      Strings.probeSeconds(seconds),
      if (samples.isEmpty) Strings.probeNoReadings,
    ];
  }

  @override
  Widget build(BuildContext context) {
    final enabled = _adapter.isAvailable && !_busy;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.probeTitle)),
      body: ListView.builder(
        padding: const EdgeInsets.all(16),
        // The first item holds the buttons and messages; then one per reading.
        itemCount: _samples.length + 1,
        itemBuilder: (context, index) {
          if (index > 0) return _ReadingTile(_samples[index - 1]);
          return Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!_adapter.isAvailable) const Text(Strings.probeUnavailable),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  FilledButton(
                    onPressed: enabled ? () => _run(_requestAccess) : null,
                    child: const Text(Strings.probeRequestAccess),
                  ),
                  FilledButton.tonal(
                    onPressed: enabled ? () => _run(_readLast24Hours) : null,
                    child: const Text(Strings.probeLast24Hours),
                  ),
                  FilledButton.tonal(
                    onPressed: enabled ? () => _run(_read90Days) : null,
                    child: const Text(Strings.probeRead90Days),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (_busy) const Center(child: CircularProgressIndicator()),
              for (final message in _messages) SelectableText(message),
            ],
          );
        },
      ),
    );
  }
}

class _ReadingTile extends StatelessWidget {
  const _ReadingTile(this.sample);

  final GlucoseSample sample;

  /// For example `2026-03-09 08:05`, in the phone's time zone.
  static String _dateAndTime(DateTime time) {
    final local = time.toLocal();
    String two(int part) => part.toString().padLeft(2, '0');
    return '${local.year}-${two(local.month)}-${two(local.day)} '
        '${two(local.hour)}:${two(local.minute)}';
  }

  @override
  Widget build(BuildContext context) {
    return ListTile(
      contentPadding: EdgeInsets.zero,
      title: Text(
        Strings.probeReading(
          _dateAndTime(sample.time),
          sample.mgPerDl.round(),
        ),
      ),
      subtitle: Text(
        Strings.probeReadingDetails(sample.sourceName, sample.uuid),
      ),
    );
  }
}
