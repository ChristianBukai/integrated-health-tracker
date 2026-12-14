import 'package:integrated_health_tracker/platform/healthkit_adapter.dart';

/// An invented glucose reading (synthetic data only).
GlucoseSample fakeSample(
  String uuid,
  DateTime time, {
  double mgPerDl = 100,
  String sourceName = 'Dexcom G6',
}) => GlucoseSample(
  uuid: uuid,
  mgPerDl: mgPerDl,
  time: time,
  sourceName: sourceName,
);

/// Stands in for Apple Health: hands out the readings of [samples] that lie in
/// the range asked for, and records every range.
class FakeHealthKitAdapter implements HealthKitAdapter {
  FakeHealthKitAdapter({List<GlucoseSample>? samples, this.isAvailable = true})
    : samples = samples ?? [];

  /// What is in "Apple Health". Add to it between updates.
  final List<GlucoseSample> samples;

  @override
  final bool isAvailable;

  /// The ranges read, in order.
  final List<({DateTime start, DateTime end})> reads = [];

  /// How often access was asked for, and how much had been read by then.
  int accessRequests = 0;
  int readsAtLastRequest = 0;

  /// What a request for access answers: false stands for one that did not
  /// finish.
  bool requestFinishes = true;

  /// Thrown by a request for access, as the plug-in can.
  Object? requestError;

  /// Waited for in a request for access, to leave the iOS sheet open.
  Future<void>? holdRequest;

  /// Set to a number to make that read and all later ones fail, counting from
  /// the first read of all. Null lets every read succeed.
  int? failFromRead;

  /// Waited for in each read, to hold an update open.
  Future<void>? hold;

  @override
  Future<bool> requestReadAccess() async {
    accessRequests++;
    readsAtLastRequest = reads.length;
    await holdRequest;
    if (requestError case final error?) throw error;
    return isAvailable && requestFinishes;
  }

  @override
  Future<List<GlucoseSample>> readGlucose(DateTime start, DateTime end) async {
    reads.add((start: start, end: end));
    await hold;
    final failFrom = failFromRead;
    if (failFrom != null && reads.length >= failFrom) {
      throw Exception('synthetic Apple Health failure');
    }
    return [
      for (final sample in samples)
        if (!sample.time.isBefore(start) && !sample.time.isAfter(end)) sample,
    ];
  }
}
