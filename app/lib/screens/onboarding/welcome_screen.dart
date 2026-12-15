import 'package:flutter/material.dart';

import '../../data/repositories/repository_support.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../glucose/connect_screen.dart';

/// Which screen the user is on, before the app itself.
enum _Stage { loading, failed, welcome, offer, app }

/// Shows the welcome screen until the user has tapped "I understand"
/// (AC-29.1), then the optional Apple Health offer, then the app [child].
///
/// Once the statement is acknowledged it is stored, and the welcome screen is
/// never shown again (AC-29.2).
class WelcomeGate extends StatefulWidget {
  const WelcomeGate({super.key, required this.child});

  /// The app: the tabs.
  final Widget child;

  @override
  State<WelcomeGate> createState() => _WelcomeGateState();
}

class _WelcomeGateState extends State<WelcomeGate> {
  _Stage _stage = _Stage.loading;
  bool _started = false;

  /// True while the acknowledgement is being stored.
  bool _saving = false;

  /// Shown under the button when the acknowledgement could not be stored.
  String? _problem;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_started) {
      _started = true;
      _load();
    }
  }

  Future<void> _load() async {
    setState(() => _stage = _Stage.loading);
    final _Stage next;
    try {
      final settings = await ServicesScope.of(context).settings.get();
      next = settings.disclaimerAccepted ? _Stage.app : _Stage.welcome;
    } catch (_) {
      if (mounted) setState(() => _stage = _Stage.failed);
      return;
    }
    if (mounted) setState(() => _stage = next);
  }

  Future<void> _accept() async {
    // A second tap before the button is redrawn must not store twice.
    if (_saving) return;
    final services = ServicesScope.of(context);
    setState(() {
      _saving = true;
      _problem = null;
    });
    try {
      await services.settings.update(disclaimerAccepted: true);
    } on SaveFailed {
      if (!mounted) return;
      // The user stays here: the statement counts as acknowledged only once
      // it is stored.
      setState(() {
        _saving = false;
        _problem = Strings.saveFailed;
      });
      return;
    }
    if (!mounted) return;
    setState(() {
      _saving = false;
      // The offer is for iOS. Where Apple Health does not exist there is
      // nothing to offer.
      _stage = services.glucoseSync.isAvailable ? _Stage.offer : _Stage.app;
    });
  }

  void _finishOffer() => setState(() => _stage = _Stage.app);

  @override
  Widget build(BuildContext context) {
    switch (_stage) {
      case _Stage.app:
        return widget.child;
      case _Stage.offer:
        return ConnectScreen(onFinished: _finishOffer);
      case _Stage.welcome:
        return WelcomeScreen(
          onUnderstand: _saving ? null : _accept,
          problem: _problem,
        );
      case _Stage.failed:
        return Scaffold(
          body: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    Strings.openDataFailed,
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _load,
                    child: const Text(Strings.tryAgain),
                  ),
                ],
              ),
            ),
          ),
        );
      case _Stage.loading:
        return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
  }
}

/// The first screen on a new install: what the app is and is not, and the
/// button that lets the user in (FR-56).
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.onUnderstand, this.problem});

  /// What "I understand" does. Null while it is already being done.
  final VoidCallback? onUnderstand;

  /// Why the last tap did not work, if it did not.
  final String? problem;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final problem = this.problem;
    return Scaffold(
      body: SafeArea(
        // Scrolls, because with large text it does not all fit.
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Semantics(
                header: true,
                child: Text(
                  Strings.welcomeTitle,
                  style: theme.textTheme.headlineMedium,
                ),
              ),
              const SizedBox(height: 16),
              const Text(Strings.disclaimerText),
              const SizedBox(height: 24),
              if (problem != null) ...[
                // Read out by VoiceOver as soon as it appears.
                Semantics(
                  liveRegion: true,
                  child: Text(
                    problem,
                    style: TextStyle(color: theme.colorScheme.error),
                  ),
                ),
                const SizedBox(height: 16),
              ],
              FilledButton(
                onPressed: onUnderstand,
                child: const Text(Strings.understand),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
