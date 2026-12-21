import 'package:flutter/material.dart';

import 'app_colors.dart';
import 'screens/app_shell.dart';
import 'screens/database_gate.dart';
import 'screens/onboarding/welcome_screen.dart';
import 'services_scope.dart';
import 'strings.dart';

/// The root of the app: theme and first screen.
class HealthTrackerApp extends StatelessWidget {
  const HealthTrackerApp({super.key, required this.openServices});

  /// Opens the database and builds the services (see [DatabaseGate]).
  final Future<AppServices> Function() openServices;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: Strings.appTitle,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: appSeedColor),
      ),
      // The gate sits above the navigator, so that every screen, including
      // those opened later, can reach the services.
      builder: (context, navigator) =>
          DatabaseGate(openServices: openServices, child: navigator!),
      // The welcome screen comes first, until it has been acknowledged.
      home: const WelcomeGate(child: AppShell()),
    );
  }
}
