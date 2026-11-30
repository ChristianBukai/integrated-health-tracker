import 'package:flutter/material.dart';

import '../strings.dart';
import 'settings/settings_screen.dart';

/// The frame around the main screens: a bottom navigation bar with the tabs
/// Today, Summaries and Settings (DESIGN §5).
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _selectedTab = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      // IndexedStack keeps every tab alive, so switching tabs does not lose
      // what a screen was showing.
      body: IndexedStack(
        index: _selectedTab,
        children: const [
          _PlaceholderScreen(
            title: Strings.tabToday,
            message: Strings.todayPlaceholder,
          ),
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

/// Stands in for the Today and Summaries screens until their build steps
/// (DESIGN §18 steps 4 and 18).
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
