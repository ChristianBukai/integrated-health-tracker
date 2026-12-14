import 'package:flutter/material.dart';

import '../services/units_formatter.dart';
import '../services_scope.dart';
import '../strings.dart';

/// Shows the app only once the database is open (DESIGN §13).
///
/// If it cannot be opened, the user sees an error with "Try again" and nothing
/// else happens: there is no way from here to delete or recreate the data
/// (AC-25.6).
class DatabaseGate extends StatefulWidget {
  const DatabaseGate({
    super.key,
    required this.openServices,
    required this.child,
  });

  /// Opens the database and builds the services. Called again by "Try again".
  final Future<AppServices> Function() openServices;

  /// The app. It gets the services through a [ServicesScope].
  final Widget child;

  @override
  State<DatabaseGate> createState() => _DatabaseGateState();
}

class _DatabaseGateState extends State<DatabaseGate> {
  AppServices? _services;
  bool _failed = false;

  /// The units as they were when the database was opened, and every change
  /// since. Read before the app is shown, so that no screen starts in the
  /// wrong unit.
  late Units _openedWith;
  late Stream<Units> _units;

  @override
  void initState() {
    super.initState();
    _open();
  }

  Future<void> _open() async {
    try {
      final services = await widget.openServices();
      final units = Units.fromSettings(await services.settings.get());
      if (!mounted) return;
      setState(() {
        _services = services;
        _openedWith = units;
        _units = services.settings.watch().map(Units.fromSettings);
      });
    } catch (_) {
      if (mounted) setState(() => _failed = true);
    }
  }

  void _tryAgain() {
    setState(() => _failed = false);
    _open();
  }

  @override
  Widget build(BuildContext context) {
    final services = _services;
    if (services != null) {
      return ServicesScope(
        services: services,
        child: StreamBuilder<Units>(
          stream: _units,
          initialData: _openedWith,
          builder: (context, snapshot) => UnitsScope(
            units: snapshot.data ?? _openedWith,
            child: widget.child,
          ),
        ),
      );
    }
    return Scaffold(
      body: Center(
        child: _failed
            ? Padding(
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
                      onPressed: _tryAgain,
                      child: const Text(Strings.tryAgain),
                    ),
                  ],
                ),
              )
            : const CircularProgressIndicator(),
      ),
    );
  }
}
