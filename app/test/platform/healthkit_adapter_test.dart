import 'package:flutter_test/flutter_test.dart';
import 'package:health/health.dart';
import 'package:integrated_health_tracker/platform/healthkit_adapter.dart';

import '../test_support/fake_health.dart';

void main() {
  final start = DateTime(2026, 3, 9);
  final end = DateTime(2026, 3, 10);

  group('off iOS', () {
    test('reports "not available", asks for nothing and reads nothing', () async {
      // Any call on this plug-in is recorded, so an empty record proves that
      // the adapter never touched it.
      final health = FakeHealth();
      final adapter = HealthKitAdapter(isIOS: false, health: health);

      expect(adapter.isAvailable, isFalse);
      expect(await adapter.requestReadAccess(), isFalse);
      expect(await adapter.readGlucose(start, end), isEmpty);
      expect(health.calls, isEmpty);
    });

    test('is what a test run on the PC gets by default', () {
      expect(HealthKitAdapter().isAvailable, isFalse);
    });
  });

  group('on iOS', () {
    test('AC-05.5 asks only to read blood glucose', () async {
      final health = FakeHealth();
      final adapter = HealthKitAdapter(isIOS: true, health: health);

      expect(await adapter.requestReadAccess(), isTrue);

      expect(health.requestedTypes, [HealthDataType.BLOOD_GLUCOSE]);
      expect(health.requestedPermissions, [HealthDataAccess.READ]);
      expect(health.calls, ['configure', 'requestAuthorization']);
    });

    test('reads blood glucose in mg/dL for the range, newest first', () async {
      final health = FakeHealth(
        points: [
          fakeGlucosePoint('older', 101, DateTime(2026, 3, 9, 8)),
          fakeGlucosePoint('newer', 102.5, DateTime(2026, 3, 9, 9)),
        ],
      );
      final adapter = HealthKitAdapter(isIOS: true, health: health);

      final samples = await adapter.readGlucose(start, end);

      expect(health.readTypes, [HealthDataType.BLOOD_GLUCOSE]);
      expect(health.readUnits, {
        HealthDataType.BLOOD_GLUCOSE: HealthDataUnit.MILLIGRAM_PER_DECILITER,
      });
      expect(health.readStart, start);
      expect(health.readEnd, end);
      expect(samples.map((sample) => sample.uuid), ['newer', 'older']);
      expect(samples.first.mgPerDl, 102.5);
      expect(samples.first.time, DateTime(2026, 3, 9, 9));
      expect(samples.first.sourceName, 'Synthetic source');
    });

    test('passes an Apple Health error on, so that the update can report '
        'it', () async {
      final health = FakeHealth(readError: Exception('synthetic failure'));
      final adapter = HealthKitAdapter(isIOS: true, health: health);

      await expectLater(
        adapter.readGlucose(start, end),
        throwsA(isA<Exception>()),
      );
    });
  });
}
