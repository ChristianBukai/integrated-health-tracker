import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';

/// Stands in for the `health` plug-in and records what it was asked to do.
///
/// Only the three read-side methods exist. Calling anything else, such as a
/// method that writes to Apple Health, fails the test.
class FakeHealth extends Fake implements Health {
  FakeHealth({this.points = const [], this.readError});

  final List<HealthDataPoint> points;

  /// Thrown by a read, as the plug-in does when Apple Health reports an error.
  final Object? readError;
  final List<String> calls = [];

  List<HealthDataType>? requestedTypes;
  List<HealthDataAccess>? requestedPermissions;
  List<HealthDataType>? readTypes;
  Map<HealthDataType, HealthDataUnit>? readUnits;
  DateTime? readStart;
  DateTime? readEnd;

  @override
  Future<void> configure() async => calls.add('configure');

  @override
  Future<bool> requestAuthorization(
    List<HealthDataType> types, {
    List<HealthDataAccess>? permissions,
  }) async {
    calls.add('requestAuthorization');
    requestedTypes = types;
    requestedPermissions = permissions;
    return true;
  }

  @override
  Future<List<HealthDataPoint>> getHealthDataFromTypes({
    required List<HealthDataType> types,
    Map<HealthDataType, HealthDataUnit>? preferredUnits,
    required DateTime startTime,
    required DateTime endTime,
    List<RecordingMethod> recordingMethodsToFilter = const [],
    int? limit,
  }) async {
    calls.add('getHealthDataFromTypes');
    readTypes = types;
    readUnits = preferredUnits;
    readStart = startTime;
    readEnd = endTime;
    if (readError case final error?) throw error;
    return points;
  }
}

/// An invented glucose reading (synthetic data only).
HealthDataPoint fakeGlucosePoint(String uuid, num mgPerDl, DateTime time) {
  return HealthDataPoint(
    uuid: uuid,
    value: NumericHealthValue(numericValue: mgPerDl),
    type: HealthDataType.BLOOD_GLUCOSE,
    unit: HealthDataUnit.MILLIGRAM_PER_DECILITER,
    dateFrom: time,
    dateTo: time,
    sourcePlatform: HealthPlatformType.appleHealth,
    sourceDeviceId: 'synthetic-device',
    sourceId: 'synthetic.source',
    sourceName: 'Synthetic source',
  );
}
