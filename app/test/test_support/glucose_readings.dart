import 'package:integrated_health_tracker/data/database.dart';

/// An invented stored glucose reading (synthetic data only), taken at
/// [momentUtc] in a time zone [utcOffsetMin] ahead of UTC.
GlucoseReading fakeReading(
  DateTime momentUtc,
  double mgPerDl, {
  int utcOffsetMin = 60,
}) {
  final wall = momentUtc.add(Duration(minutes: utcOffsetMin));
  return GlucoseReading(
    id: 'synthetic-${momentUtc.millisecondsSinceEpoch}',
    healthkitUuid: 'synthetic-${momentUtc.millisecondsSinceEpoch}',
    occurredAtUtc: momentUtc.millisecondsSinceEpoch,
    utcOffsetMin: utcOffsetMin,
    timeZone: 'Europe/Bratislava',
    localDate: wall.toIso8601String().substring(0, 10),
    valueMgDl: mgPerDl,
    sourceName: 'Dexcom G6',
    source: 'apple_health',
    importedAtUtc: momentUtc.millisecondsSinceEpoch,
  );
}
