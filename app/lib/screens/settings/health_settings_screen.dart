import 'package:flutter/material.dart';

import '../../data/database.dart';
import '../../services_scope.dart';
import '../../strings.dart';
import '../glucose/connect_screen.dart';

/// Settings → Apple Health: whether a connection was tried, how to change
/// access, and the way to the connect screen (AC-05.4).
///
/// It cannot say whether reading is allowed: iOS does not tell apps.
class HealthSettingsScreen extends StatefulWidget {
  const HealthSettingsScreen({super.key});

  @override
  State<HealthSettingsScreen> createState() => _HealthSettingsScreenState();
}

class _HealthSettingsScreenState extends State<HealthSettingsScreen> {
  /// Kept, so that a redraw does not query again.
  Stream<AppSettingsRow>? _settings;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _settings ??= ServicesScope.of(context).settings.watch();
  }

  @override
  Widget build(BuildContext context) {
    final available = ServicesScope.of(context).glucoseSync.isAvailable;
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.appleHealthTitle)),
      body: StreamBuilder<AppSettingsRow>(
        stream: _settings,
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(child: Text(Strings.openDataFailed));
          }
          final settings = snapshot.data;
          // Nothing yet: the first result takes only a moment.
          if (settings == null) return const SizedBox.shrink();
          return SafeArea(
            child: SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    settings.healthConnectAttempted
                        ? Strings.connectTried
                        : Strings.connectNotTried,
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                  const SizedBox(height: 12),
                  const Text(Strings.accessNotShown),
                  const SizedBox(height: 12),
                  const Text(Strings.changeAccessHelp),
                  if (!available) ...[
                    const SizedBox(height: 12),
                    const Text(Strings.appleHealthUnavailable),
                  ],
                  const SizedBox(height: 24),
                  FilledButton(
                    onPressed: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(
                        builder: (context) => const ConnectScreen(),
                      ),
                    ),
                    child: const Text(Strings.connect),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }
}
