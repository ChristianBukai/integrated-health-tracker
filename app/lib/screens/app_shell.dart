import 'package:flutter/material.dart';

import '../services_scope.dart';
import '../strings.dart';
import 'dashboard/dashboard_screen.dart';
import 'glucose/glucose_screen.dart';
import 'settings/settings_screen.dart';

/// The frame around the main screens: a bottom navigation bar with the tabs
/// Today, Glucose, Summaries and Settings (DESIGN §5).
///
/// It also fetches new glucose readings when the app is opened and when it
/// returns to the foreground (FR-16).
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedTab = 0;

  late AppServices _services;
  late final AppLifecycleListener _lifecycle;
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    // "Show" comes only after the app was out of sight, not after something
    // merely covered part of it, such as the iOS permission sheet.
    _lifecycle = AppLifecycleListener(onShow: _refreshGlucose);
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _services = ServicesScope.of(context);
    if (!_opened) {
      _opened = true;
      _refreshGlucose();
    }
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  /// Fetches new readings, but only once the user has tried to connect: before
  /// that, Apple Health is left alone (AC-05.3). It never asks for permission.
  Future<void> _refreshGlucose() async {
    final glucose = _services.glucoseSync;
    // While iOS is being asked, the connect screen does the import itself.
    if (!glucose.isAvailable || glucose.isAskingForAccess) return;
    try {
      final settings = await _services.settings.get();
      if (settings.healthConnectAttempted) await glucose.refresh();
    } catch (_) {
      // Nothing to show here: the status keeps a failed update, and the
      // Glucose tab says so.
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps every tab alive, so switching tabs does not lose
      // what a screen was showing.
      body: IndexedStack(
        index: _selectedTab,
        children: const [
          DashboardScreen(),
          GlucoseScreen(),
          _PlaceholderScreen(
            title: Strings.tabSummaries,
            message: Strings.summariesPlaceholder,
          ),
          SettingsScreen(),
        ],
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTab,
        onDestinationSelected: (index) => setState(() => _selectedTab = index),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.today_outlined),
            selectedIcon: Icon(Icons.today),
            label: Strings.tabToday,
          ),
          NavigationDestination(
            icon: Icon(Icons.show_chart),
            label: Strings.tabGlucose,
          ),
          NavigationDestination(
            icon: Icon(Icons.bar_chart_outlined),
            selectedIcon: Icon(Icons.bar_chart),
            label: Strings.tabSummaries,
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: Strings.tabSettings,
          ),
        ],
      ),
    );
  }
}

/// Stands in for the Summaries screen until its build step
/// (DESIGN §18 step 18).
class _PlaceholderScreen extends StatelessWidget {
  const _PlaceholderScreen({required this.title, required this.message});

  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
