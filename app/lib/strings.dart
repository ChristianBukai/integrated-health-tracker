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

  // Temporary HealthKit test screen (DESIGN §18 step 2, removed in step 16).
  static const probeTitle = 'HealthKit test';
  static const probeSubtitle = 'Temporary check of the Apple Health connection';
  static const probeRequestAccess = 'Request access';
  static const probeLast24Hours = 'Last 24 h';
  static const probeRead90Days = 'Read 90 days';
  static const probeUnavailable =
      'Apple Health is not available on this device.';
  static const probeRequestFinished =
      'The access request is finished. iOS does not tell apps whether reading '
      'was allowed.';
  static const probeRequestFailed = 'The access request did not finish.';
  static const probeNoReadings =
      'No readings came back. There may be none, or reading may not be '
      'allowed.';
  static const probeFailed = 'Something went wrong.';
  static String probeReadingCount(int count) => 'Readings: $count';
  static String probeSeconds(String seconds) => 'Seconds: $seconds';
  static String probeReading(String time, int mgPerDl) =>
      '$time, $mgPerDl mg/dL';
  static String probeReadingDetails(String sourceName, String uuid) =>
      'Source: $sourceName\nID: $uuid';
}
