/// ALL user-visible text of the app, in English (DESIGN §16, review R-07).
///
/// Screens never write their own text; they use these constants. The safety
/// test `test/safety/forbidden_terms_test.dart` reads this file and checks
/// every string in it (DESIGN §17.5).
abstract final class Strings {
  static const appTitle = 'Integrated Health Tracker';

  // Bottom navigation bar and screen titles.
  static const tabToday = 'Today';
  static const tabSummaries = 'Summaries';
  static const tabSettings = 'Settings';

  // Placeholder screens, replaced by later build steps.
  static const todayPlaceholder = 'Your daily timeline will appear here.';
  static const summariesPlaceholder =
      'Weekly and monthly summaries will appear here.';
  static const settingsPlaceholder = 'Your settings will appear here.';
}
