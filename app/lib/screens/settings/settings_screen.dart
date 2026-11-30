import 'package:flutter/material.dart';

import '../../strings.dart';

/// The Settings tab. A placeholder for now; later build steps add its entries.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.tabSettings)),
      body: const Center(
        child: Padding(
          padding: EdgeInsets.all(24),
          child: Text(
            Strings.settingsPlaceholder,
            textAlign: TextAlign.center,
          ),
        ),
      ),
    );
  }
}
