import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/models/summary.dart';

import '../test_support/fake_healthkit_adapter.dart';
import '../test_support/fixtures.dart';
import '../test_support/test_app.dart';

// All records are invented test values (DESIGN §17.4).
void main() {
  final tuesday = DateTime.utc(2026, 3, 10);

  group('AC-22.1 the periods', () {
    SummaryPeriod week(int year, int month, int day) =>
        SummaryPeriod.containing(
          SummaryKind.week,
          DateTime.utc(year, month, day),
        );

    test('AC-22.1 a week runs from Monday to Sunday', () {
      // Every day of the test week is in the same week.
      for (var day = 9; day <= 15; day++) {
        final period = week(2026, 3, day);
        expect(period.firstDate, '2026-03-09', reason: 'day $day');
        expect(period.lastDate, '2026-03-15', reason: 'day $day');
        expect(period.dayCount, 7);
      }
      // The Sunday before and the Monday after are in other weeks.
      expect(week(2026, 3, 8).lastDate, '2026-03-08');
      expect(week(2026, 3, 16).firstDate, '2026-03-16');
    });

    test('AC-22.1 a week can reach over a month and a year', () {
      final overMonth = week(2026, 3, 31);
      expect(overMonth.firstDate, '2026-03-30');
      expect(overMonth.lastDate, '2026-04-05');

      final overYear = week(2026, 1, 1);
      expect(overYear.firstDate, '2025-12-29');
      expect(overYear.lastDate, '2026-01-04');
    });

    test('AC-22.1 a month is a calendar month', () {
      SummaryPeriod month(int year, int month, int day) =>
          SummaryPeriod.containing(
            SummaryKind.month,
            DateTime.utc(year, month, day),
          );

      expect(month(2026, 3, 10).firstDate, '2026-03-01');
      expect(month(2026, 3, 10).lastDate, '2026-03-31');
      expect(month(2026, 3, 10).dayCount, 31);
      expect(month(2026, 4, 30).dayCount, 30);
      expect(month(2026, 2, 1).dayCount, 28);
      expect(month(2028, 2, 29).dayCount, 29);
      expect(month(2026, 12, 31).lastDate, '2026-12-31');
    });

    test('AC-22.1 previous and next move one period', () {
      final march = SummaryPeriod.containing(SummaryKind.week, tuesday);
      expect(march.previous.firstDate, '2026-03-02');
      expect(march.previous.lastDate, '2026-03-08');
      expect(march.next.firstDate, '2026-03-16');
      expect(march.next.lastDate, '2026-03-22');
      expect(march.next.previous, march);

      final month = SummaryPeriod.containing(SummaryKind.month, tuesday);
      expect(month.previous.firstDate, '2026-02-01');
      expect(month.previous.lastDate, '2026-02-28');
      expect(month.next.firstDate, '2026-04-01');
      expect(month.next.lastDate, '2026-04-30');
      final january = SummaryPeriod.containing(
        SummaryKind.month,
        DateTime.utc(2026, 1, 15),
      );
      expect(january.previous.firstDate, '2025-12-01');
    });

    test('AC-22.1 only the records of the period are counted', () async {
      final services = testServices();
      await storeTestWeek(services);
      // The days around the week.
      await services.water.save(
        enteredTime: DateTime.utc(2026, 3, 8, 12),
        amountMl: 5000,
      );
      await services.water.save(
        enteredTime: DateTime.utc(2026, 3, 16, 12),
        amountMl: 5000,
      );

      final summary = await services.summaries
          .watch(SummaryKind.week, tuesday)
          .first;

      expect(summary.water!.value, closeTo(1446, 1e-9));
      expect(summary.water!.daysWithData, 5);
    });
  });

  group('AC-22.4 the hand-calculated test week', () {
    late PeriodSummary week;

    setUp(() async {
      final services = testServices();
      await storeTestWeek(services);
      week = await services.summaries.watch(SummaryKind.week, tuesday).first;
    });

    test('AC-22.4 energy and the macronutrients are averaged over the days '
        'that have a value', () {
      void expectAverage(Nutrient nutrient, double value) {
        final average = week.nutrition[nutrient]!;
        expect(average.value, closeTo(value, 1e-9), reason: '$nutrient');
        expect(average.daysWithData, 3, reason: '$nutrient');
        expect(average.periodDays, 7, reason: '$nutrient');
      }

      expectAverage(Nutrient.kcal, 1600);
      expectAverage(Nutrient.protein, 257.0 / 3);
      expectAverage(Nutrient.carbs, 583.0 / 3);
      expectAverage(Nutrient.fat, 48);
      expect(week.nutrition.keys, Nutrient.energyAndMacros);
    });

    test('AC-22.4 water is averaged over its 5 of 7 days', () {
      expect(week.water!.value, closeTo(1446, 1e-9));
      expect(week.water!.daysWithData, 5);
      expect(week.water!.periodDays, 7);
    });

    test('AC-22.4 exercise is 3 sessions and 135 minutes', () {
      expect(week.exerciseSessions, 3);
      expect(week.exerciseMinutes, 135);
    });

    test('AC-22.4 sleep is averaged over 4 of 7 days, by the day of waking '
        'up', () {
      // 450 + 480 + 405 + 540 = 1,875 minutes over 4 days. The night that ends
      // on Monday 16 is not in the week.
      expect(week.sleepMinutes!.value, closeTo(468.75, 1e-9));
      expect(week.sleepMinutes!.daysWithData, 4);
      expect(week.sleepMinutes!.periodDays, 7);
    });

    test('AC-22.4 the first and last weight', () {
      expect(week.firstWeight!.weightKg, 80.0);
      expect(week.lastWeight!.weightKg, 79.2);
    });

    test('AC-22.4 supplement records are counted', () {
      expect(week.supplementRecords, 4);
    });

    test('AC-22.4 the test week is a period with data', () {
      expect(week.hasData, isTrue);
    });
  });

  group('AC-23.1 glucose statistics', () {
    test('AC-23.1 a week with readings has their count, mean, lowest and '
        'highest value, and the days that have one', () async {
      final services = testServices();
      await storeTestGlucoseWeek(services);

      final summary = await services.summaries
          .watch(SummaryKind.week, tuesday)
          .first;

      final glucose = summary.glucose!;
      expect(glucose.readingCount, 5);
      expect(glucose.mean, closeTo(122, 1e-9));
      expect(glucose.minimum, 90);
      expect(glucose.maximum, 180);
      expect(glucose.daysWithReadings, 3);
      expect(glucose.periodDays, 7);
      expect(summary.hasData, isTrue);
    });

    test('AC-23.1 a reading belongs to the period of its own local date, not '
        'of its UTC date', () async {
      final services = testServices();
      await storeTestGlucoseWeek(services);

      // 23:30 UTC on Sun 15 is 00:30 on Mon 16 in Bratislava, so it is not in
      // the week (the 40 would be its lowest value); 23:30 UTC on Sun 08 is
      // 00:30 on Mon 09, so it is.
      await services.glucose.importReadings([
        fakeSample('g-edge', DateTime.utc(2026, 3, 8, 23, 30), mgPerDl: 70),
      ]);
      final summary = await services.summaries
          .watch(SummaryKind.week, tuesday)
          .first;

      final glucose = summary.glucose!;
      expect(glucose.readingCount, 6);
      expect(glucose.minimum, 70);
      expect(glucose.daysWithReadings, 3);
    });

    test('AC-23.1 a month counts the days of the month', () async {
      final services = testServices();
      await storeTestGlucoseWeek(services);

      final summary = await services.summaries
          .watch(SummaryKind.month, tuesday)
          .first;

      final glucose = summary.glucose!;
      expect(glucose.readingCount, 7);
      expect(glucose.mean, closeTo(950 / 7, 1e-9));
      expect(glucose.minimum, 40);
      expect(glucose.maximum, 300);
      expect(glucose.daysWithReadings, 5);
      expect(glucose.periodDays, 31);
    });

    test('AC-23.1 a period without readings has no glucose figures, and '
        'other records do not make any up', () async {
      final services = testServices();
      await storeTestWeek(services);

      final summary = await services.summaries
          .watch(SummaryKind.week, tuesday)
          .first;

      expect(summary.glucose, isNull);
      expect(summary.hasData, isTrue);
    });

    test('AC-23.1 readings alone make a period with data', () async {
      final services = testServices();
      await storeTestGlucoseWeek(services);

      final summary = await services.summaries
          .watch(SummaryKind.week, DateTime.utc(2026, 3, 2))
          .first;

      // The week before has only the reading of Sun 08 at 21:00.
      expect(summary.glucose!.readingCount, 1);
      expect(summary.hasData, isTrue);
    });

    test('AC-23.1 the figures follow a new import', () async {
      final services = testServices();
      final stream = services.summaries.watch(SummaryKind.week, tuesday);
      final counts = <int?>[];
      final subscription = stream.listen(
        (summary) => counts.add(summary.glucose?.readingCount),
      );
      addTearDown(subscription.cancel);
      Future<void> settle() => Future<void>.delayed(Duration.zero);

      await settle();
      await services.glucose.importReadings([
        fakeSample('g-new', DateTime.utc(2026, 3, 10, 9, 0)),
      ]);
      await settle();

      expect(counts.first, isNull);
      expect(counts.last, 1);
    });
  });

  test('AC-22.3 water logged on 5 of 7 days is averaged over those 5 days '
      'only', () async {
    final services = testServices();
    for (final (day, amountMl) in [
      (9, 1000),
      (10, 2000),
      (11, 3000),
      (13, 500),
      (15, 500),
      // Two entries on one day are one day.
      (15, 500),
    ]) {
      await services.water.save(
        enteredTime: DateTime.utc(2026, 3, day, 9),
        amountMl: amountMl,
      );
    }

    final summary = await services.summaries
        .watch(SummaryKind.week, tuesday)
        .first;

    // 1,000 + 2,000 + 3,000 + 500 + 1,000 = 7,500 over 5 days.
    expect(summary.water!.value, closeTo(1500, 1e-9));
    expect(summary.water!.daysWithData, 5);
    expect(summary.water!.periodDays, 7);
  });

  test('AC-22.3 the same rule applies to a month, over its 31 days', () async {
    final services = testServices();
    await services.water.save(
      enteredTime: DateTime.utc(2026, 3, 1, 9),
      amountMl: 1000,
    );
    await services.water.save(
      enteredTime: DateTime.utc(2026, 3, 31, 9),
      amountMl: 2000,
    );

    final summary = await services.summaries
        .watch(SummaryKind.month, tuesday)
        .first;

    expect(summary.water!.value, 1500);
    expect(summary.water!.daysWithData, 2);
    expect(summary.water!.periodDays, 31);
  });

  test('AC-22.3 a nutrient that no meal has a value for is not recorded, not '
      'zero', () async {
    final services = testServices();
    await services.meal.save(
      enteredTime: DateTime.utc(2026, 3, 10, 12),
      items: const [
        FoodItem(
          name: 'Test food',
          quantity: 1,
          quantityUnit: 'piece',
          nutrients: {Nutrient.kcal: 300},
        ),
      ],
    );

    final summary = await services.summaries
        .watch(SummaryKind.week, tuesday)
        .first;

    expect(summary.nutrition.keys, [Nutrient.kcal]);
    expect(summary.nutrition[Nutrient.protein], isNull);
  });

  test('AC-22.6 a period with no records has no data', () async {
    final services = testServices();

    final summary = await services.summaries
        .watch(SummaryKind.week, tuesday)
        .first;

    expect(summary.hasData, isFalse);
    expect(summary.nutrition, isEmpty);
    expect(summary.water, isNull);
    expect(summary.sleepMinutes, isNull);
    expect(summary.firstWeight, isNull);
    expect(summary.exerciseSessions, 0);
    expect(summary.supplementRecords, 0);
  });

  test('AC-22.6 a week next to the test week has no data', () async {
    final services = testServices();
    await storeTestWeek(services);

    final summary = await services.summaries
        .watch(SummaryKind.week, DateTime.utc(2026, 3, 2))
        .first;

    expect(summary.hasData, isFalse);
  });

  test(
    'AC-26.3 a summary follows a record that is changed and deleted',
    () async {
      final services = testServices();
      final water = await services.water.save(
        enteredTime: DateTime.utc(2026, 3, 10, 9),
        amountMl: 500,
      );
      final stream = services.summaries.watch(SummaryKind.week, tuesday);
      final emitted = <int?>[];
      final subscription = stream.listen(
        (summary) => emitted.add(summary.water?.value.round()),
      );
      addTearDown(subscription.cancel);
      Future<void> settle() => Future<void>.delayed(Duration.zero);

      await settle();
      await services.water.update(
        water.id,
        enteredTime: DateTime.utc(2026, 3, 10, 9),
        amountMl: 750,
      );
      await settle();
      await services.water.delete(water.id);
      await settle();

      expect(emitted.first, 500);
      expect(emitted, contains(750));
      expect(emitted.last, isNull);
    },
  );
}
