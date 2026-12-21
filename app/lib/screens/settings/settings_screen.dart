import 'package:flutter/material.dart';

import '../../strings.dart';
import 'about_screen.dart';
import 'health_settings_screen.dart';
import 'reminders_screen.dart';
import 'saved_meals_screen.dart';
import 'saved_supplements_screen.dart';
import 'targets_screen.dart';
import 'units_screen.dart';
import 'weight_history_screen.dart';

/// The Settings tab. Later build steps add its entries.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.tabSettings)),
      // Scrolls, because with large text the entries do not all fit.
      body: CustomScrollView(
        slivers: [
          SliverList.list(
            children: [
              ListTile(
                leading: const Icon(Icons.flag_outlined),
                title: const Text(Strings.targetsTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const TargetsScreen(),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.straighten),
                title: const Text(Strings.unitsTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const UnitsScreen(),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.notifications_outlined),
                title: const Text(Strings.remindersTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const RemindersScreen(),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.monitor_heart_outlined),
                title: const Text(Strings.appleHealthTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const HealthSettingsScreen(),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.bookmark_outline),
                title: const Text(Strings.savedMealsTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const SavedMealsScreen(),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.medication_outlined),
                title: const Text(Strings.savedSupplementsTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const SavedSupplementsScreen(),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.monitor_weight_outlined),
                title: const Text(Strings.weightHistoryTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const WeightHistoryScreen(),
                  ),
                ),
              ),
              ListTile(
                leading: const Icon(Icons.info_outline),
                title: const Text(Strings.aboutTitle),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (context) => const AboutScreen(),
                  ),
                ),
              ),
            ],
          ),
          const SliverFillRemaining(
            hasScrollBody: false,
            child: Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  Strings.settingsPlaceholder,
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
