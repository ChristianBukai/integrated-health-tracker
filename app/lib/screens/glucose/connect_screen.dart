import 'package:flutter/material.dart';

import '../../data/repositories/repository_support.dart';
import '../../services_scope.dart';
import '../../strings.dart';

/// Explains what the app reads from Apple Health before iOS is asked for it
/// (FR-11, AC-05.1).
///
/// "Continue" records that a connection was tried, shows the iOS permission
/// sheet and runs the first import. "Not now" only closes the screen: iOS is
/// not asked and nothing is stored (AC-05.3).
class ConnectScreen extends StatefulWidget {
  const ConnectScreen({super.key, this.onFinished});

  /// What "Not now" and "Done" do. Without it they close the screen. The
  /// welcome screen shows this screen in place of itself, so there it moves on
  /// to the app instead.
  final VoidCallback? onFinished;

  @override
  State<ConnectScreen> createState() => _ConnectScreenState();
}

class _ConnectScreenState extends State<ConnectScreen> {
  /// True from "Continue" until the import has finished or failed.
  bool _busy = false;

  /// How many readings the finished import added. Null until then.
  int? _imported;

  /// Why the last try stopped, as shown to the user. Null if it did not.
  String? _problem;

  Future<void> _connect() async {
    // A second tap before the buttons are redrawn must not start another try.
    if (_busy) return;
    final services = ServicesScope.of(context);
    setState(() {
      _busy = true;
      _problem = null;
    });

    try {
      await services.settings.update(healthConnectAttempted: true);
    } on SaveFailed {
      return _stop(Strings.saveFailed);
    }

    var finished = false;
    try {
      finished = await services.glucoseSync.requestReadAccess();
    } catch (_) {
      // Shown below, like a request that did not finish.
    }
    if (!finished) return _stop(Strings.accessRequestFailed);

    final int imported;
    try {
      imported = await services.glucoseSync.initialImport();
    } catch (_) {
      // What was saved before the failure is kept (AC-06.7).
      return _stop(Strings.glucoseUpdateFailed);
    }
    if (!mounted) return;
    setState(() {
      _busy = false;
      _imported = imported;
    });
  }

  void _close() {
    final onFinished = widget.onFinished;
    if (onFinished != null) {
      onFinished();
    } else {
      Navigator.of(context).pop();
    }
  }

  void _stop(String problem) {
    if (!mounted) return;
    setState(() {
      _busy = false;
      _problem = problem;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.connectTitle)),
      body: SafeArea(
        // Scrolls, because with large text it does not all fit.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: _imported == null
                ? _explanation(context)
                : _result(_imported!),
          ),
        ),
      ),
    );
  }

  /// What is read and why, with "Continue" and "Not now".
  List<Widget> _explanation(BuildContext context) {
    final available = ServicesScope.of(context).glucoseSync.isAvailable;
    final problem = _problem;
    return [
      const Text(Strings.connectReads),
      const SizedBox(height: 12),
      const Text(Strings.connectWhy),
      const SizedBox(height: 12),
      const Text(Strings.connectReadOnly),
      const SizedBox(height: 12),
      const Text(Strings.connectNext),
      const SizedBox(height: 24),
      if (!available) ...[
        const Text(Strings.appleHealthUnavailable),
        const SizedBox(height: 16),
      ],
      if (_busy) ...[
        const Center(child: CircularProgressIndicator()),
        const SizedBox(height: 8),
        Semantics(
          liveRegion: true,
          child: const Text(Strings.importing, textAlign: TextAlign.center),
        ),
        const SizedBox(height: 16),
      ],
      if (problem != null) ...[
        // Read out by VoiceOver as soon as it appears.
        Semantics(
          liveRegion: true,
          child: Text(
            problem,
            style: TextStyle(color: Theme.of(context).colorScheme.error),
          ),
        ),
        const SizedBox(height: 16),
      ],
      FilledButton(
        onPressed: available && !_busy ? _connect : null,
        child: const Text(Strings.continueConnect),
      ),
      const SizedBox(height: 8),
      TextButton(
        onPressed: _busy ? null : _close,
        child: const Text(Strings.notNow),
      ),
    ];
  }

  /// What the import brought, with "Done". Only a count, never a value.
  List<Widget> _result(int imported) => [
    Semantics(
      liveRegion: true,
      child: Text(
        imported == 0
            ? Strings.noReadingsImported
            : Strings.readingsImported(imported),
      ),
    ),
    if (imported == 0) ...[
      const SizedBox(height: 12),
      const Text(Strings.changeAccessHelp),
    ],
    const SizedBox(height: 24),
    FilledButton(onPressed: _close, child: const Text(Strings.done)),
  ];
}
