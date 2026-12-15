import 'package:flutter/material.dart';

import '../../strings.dart';

/// Settings → About: the same statement as the welcome screen, for as long as
/// the app is used (AC-29.3).
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text(Strings.aboutTitle)),
      body: const SafeArea(
        // Scrolls, because with large text it does not all fit.
        child: SingleChildScrollView(
          padding: EdgeInsets.all(16),
          child: Text(Strings.disclaimerText),
        ),
      ),
    );
  }
}
