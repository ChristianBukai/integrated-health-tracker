import 'package:intl/intl.dart';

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

  // Opening the database (SPEC §10.2).
  static const openDataFailed = "Couldn't open your data.";
  static const tryAgain = 'Try again';

  // Dashboard: the date header and the timeline.
  static const goToToday = 'Today';
  static const previousDay = 'Previous day';
  static const nextDay = 'Next day';
  static const chooseDate = 'Choose a date';
  static const nothingLogged = 'Nothing logged';

  /// A day, for example "Tue, 10 Mar 2026".
  static String day(DateTime day) =>
      DateFormat('EEE, d MMM yyyy', 'en_US').format(day);

  /// A time of day on the 24-hour clock, for example "08:05".
  static String timeOfDay(DateTime time) =>
      DateFormat('HH:mm', 'en_US').format(time);

  // Timeline items.
  static const typeWater = 'Water';
  static String waterAmount(int ml) =>
      '${NumberFormat.decimalPattern('en_US').format(ml)} ml';

  // Placeholder screens, replaced by later build steps.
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
