import 'dart:io' show Platform;

import 'package:health/health.dart';

/// One blood-glucose reading as Apple Health hands it over.
class GlucoseSample {
  const GlucoseSample({
    required this.uuid,
    required this.mgPerDl,
    required this.time,
    required this.sourceName,
  });

  /// Apple Health's identifier of this reading.
  final String uuid;

  /// The value in mg/dL.
  final double mgPerDl;

  /// When the reading was taken.
  final DateTime time;

  /// The name of the app or device that wrote it to Apple Health.
  final String sourceName;
}

/// A thin wrapper around the `health` package (DESIGN §10).
///
/// It only ever asks for **read** access to blood glucose and never writes to
/// Apple Health. On any platform other than iOS it is "not available": it asks
/// for nothing and returns no readings.
class HealthKitAdapter {
  HealthKitAdapter({bool? isIOS, Health? health})
    : isAvailable = isIOS ?? Platform.isIOS,
      _injectedHealth = health;

  static const _types = [HealthDataType.BLOOD_GLUCOSE];

  /// Whether Apple Health can be used on this device.
  final bool isAvailable;

  final Health? _injectedHealth;

  // Created on first use, so nothing of the plug-in is touched off iOS.
  late final Health _health = _injectedHealth ?? Health();
  bool _configured = false;

  Future<void> _configure() async {
    if (_configured) return;
    await _health.configure();
    _configured = true;
  }

  /// Shows the iOS Health permission sheet, if iOS still needs an answer.
  ///
  /// True means only that the request finished. iOS does not tell an app
  /// whether reading was allowed. False means the request failed, or Apple
  /// Health is not available.
  Future<bool> requestReadAccess() async {
    if (!isAvailable) return false;
    await _configure();
    return _health.requestAuthorization(
      _types,
      permissions: const [HealthDataAccess.READ],
    );
  }

  /// The blood-glucose readings between [start] and [end], newest first.
  ///
  /// The list is empty when there is no data, when reading was not allowed
  /// (iOS does not say which), or when Apple Health is not available.
  Future<List<GlucoseSample>> readGlucose(DateTime start, DateTime end) async {
    if (!isAvailable) return const [];
    await _configure();
    final points = await _health.getHealthDataFromTypes(
      types: _types,
      preferredUnits: const {
        HealthDataType.BLOOD_GLUCOSE: HealthDataUnit.MILLIGRAM_PER_DECILITER,
      },
      startTime: start,
      endTime: end,
    );
    return [
      for (final point in points)
        GlucoseSample(
          uuid: point.uuid,
          mgPerDl: (point.value as NumericHealthValue).numericValue.toDouble(),
          time: point.dateFrom,
          sourceName: point.sourceName,
        ),
    ]..sort((a, b) => b.time.compareTo(a.time));
  }
}
