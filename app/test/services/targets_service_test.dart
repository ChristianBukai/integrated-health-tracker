import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/target_repository.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/services/targets_service.dart';

import '../test_support/fixed_clock.dart';
import '../test_support/test_database.dart';

// All amounts and days are invented test values.
void main() {
  late TargetsService service;

  setUp(() {
    final database = inMemoryDatabase();
    service = TargetsService(TargetRepository(database, FixedClock()));
  });

  /// The kcal target on each of the given days of March 2026.
  Future<List<double?>> kcalOn(List<int> days) async => [
    for (final day in days)
      (await service.getOn('2026-03-${'$day'.padLeft(2, '0')}'))
          .nutrition[Nutrient.kcal],
  ];

  Future<void> setKcal(double? amount, String day) => service
      .setNutritionTarget(Nutrient.kcal, amount, effectiveFrom: day)
      .then((_) {});

  test('AC-16.4 the water target in effect on a day is the one its total is '
      'shown against', () async {
    await service.setWaterTarget(2000, effectiveFrom: '2026-03-01');
    await service.setWaterTarget(2500, effectiveFrom: '2026-03-11');

    expect((await service.getOn('2026-03-10')).waterMl, 2000);
    expect((await service.watchOn('2026-03-10').first).waterMl, 2000);
  });

  group('AC-12.3 the target in effect on a day', () {
    test('AC-12.3 2,000 kcal since 1 March, changed to 1,800 on 10 March: 1 to '
        '9 March keep 2,000', () async {
      await setKcal(2000, '2026-03-01');
      await setKcal(1800, '2026-03-10');

      expect(await kcalOn([1, 2, 3, 4, 5, 6, 7, 8, 9]), List.filled(9, 2000));
      expect(await kcalOn([10, 11, 31]), [1800, 1800, 1800]);
      // Before the first target there was none.
      expect((await service.getOn('2026-02-28')).nutrition, isEmpty);
    });

    test('AC-12.3 a cleared target is gone from that day on only', () async {
      await setKcal(2000, '2026-03-01');
      await setKcal(null, '2026-03-10');

      expect(await kcalOn([9, 10, 11]), [2000, null, null]);
    });

    test('AC-12.3 each measure has its own history, water too', () async {
      await service.setTargets(
        nutrition: {Nutrient.kcal: 2000, Nutrient.protein: 120},
        water: (dailyAmountMl: 2000),
        effectiveFrom: '2026-03-01',
      );
      await setKcal(1800, '2026-03-10');
      await service.setWaterTarget(2500, effectiveFrom: '2026-03-05');

      final fourth = await service.getOn('2026-03-04');
      final ninth = await service.getOn('2026-03-09');
      final tenth = await service.getOn('2026-03-10');

      expect(fourth.waterMl, 2000);
      expect(ninth.nutrition, {Nutrient.kcal: 2000, Nutrient.protein: 120});
      expect(ninth.waterMl, 2500);
      expect(tenth.nutrition, {Nutrient.kcal: 1800, Nutrient.protein: 120});
      expect(tenth.waterMl, 2500);
    });

    test('AC-12.3 the newest day up to the one asked for counts, in whatever '
        'order the rows come', () {
      NutritionTarget row(double amount, String day) => NutritionTarget(
        id: day,
        measure: 'kcal',
        dailyAmount: amount,
        effectiveFrom: day,
        updatedAtUtc: 0,
      );
      final rows = (
        nutrition: [
          row(1800, '2026-03-10'),
          row(1500, '2026-03-20'),
          row(2000, '2026-03-01'),
        ],
        water: <WaterTarget>[],
      );

      double? on(String day) =>
          TargetsService.inEffect(rows, day).nutrition[Nutrient.kcal];

      expect(on('2026-02-28'), isNull);
      expect(on('2026-03-09'), 2000);
      expect(on('2026-03-19'), 1800);
      expect(on('2027-01-01'), 1500);
    });
  });

  group('AC-12.4 changed twice on one day', () {
    test('AC-12.4 the last value entered applies', () async {
      await setKcal(2000, '2026-03-01');
      await setKcal(1900, '2026-03-10');
      await setKcal(1800, '2026-03-10');

      expect(await kcalOn([9, 10]), [2000, 1800]);
    });

    test(
      'AC-12.4 clearing and setting again on one day keeps the last',
      () async {
        await setKcal(2000, '2026-03-01');
        await setKcal(null, '2026-03-10');
        await setKcal(1700, '2026-03-10');

        expect(await kcalOn([10]), [1700]);

        await setKcal(null, '2026-03-10');

        expect(await kcalOn([9, 10]), [2000, null]);
      },
    );

    test('AC-12.4 the water target follows the same rule', () async {
      await service.setWaterTarget(2000, effectiveFrom: '2026-03-10');
      await service.setWaterTarget(2250, effectiveFrom: '2026-03-10');

      expect((await service.getOn('2026-03-10')).waterMl, 2250);
      expect((await service.getOn('2026-03-09')).waterMl, isNull);
    });
  });

  test('AC-12.3 the watched targets of a day follow changes', () async {
    final seen = service
        .watchOn('2026-03-09')
        .map((targets) => targets.nutrition[Nutrient.kcal])
        .distinct();
    final expectation = expectLater(seen, emitsInOrder([null, 2000.0, 1900.0]));
    await pumpEventQueue();

    await setKcal(2000, '2026-03-01');
    await pumpEventQueue();
    // From the 10th on: the 9th does not change.
    await setKcal(1800, '2026-03-10');
    await pumpEventQueue();
    await setKcal(1900, '2026-03-09');

    await expectation;
  });
}
