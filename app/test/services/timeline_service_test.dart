import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/exercise_repository.dart';
import 'package:integrated_health_tracker/data/repositories/insulin_repository.dart';
import 'package:integrated_health_tracker/data/repositories/meal_repository.dart';
import 'package:integrated_health_tracker/data/repositories/sleep_repository.dart';
import 'package:integrated_health_tracker/data/repositories/supplement_repository.dart';
import 'package:integrated_health_tracker/data/repositories/water_repository.dart';
import 'package:integrated_health_tracker/data/repositories/weight_repository.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/models/timeline_item.dart';
import 'package:integrated_health_tracker/services/timeline_service.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../test_support/fixed_clock.dart';
import '../test_support/test_database.dart';

void main() {
  late FixedClock clock;
  late WaterRepository water;
  late InsulinRepository insulin;
  late ExerciseRepository exercise;
  late SleepRepository sleep;
  late WeightRepository weight;
  late SupplementRepository supplement;
  late MealRepository meal;
  late TimelineService timeline;

  setUp(() {
    clock = FixedClock(nowUtc: DateTime.utc(2026, 3, 31, 12));
    final database = inMemoryDatabase();
    water = WaterRepository(database, clock);
    insulin = InsulinRepository(database, clock);
    exercise = ExerciseRepository(database, clock);
    sleep = SleepRepository(database, clock);
    weight = WeightRepository(database, clock);
    supplement = SupplementRepository(database, clock);
    meal = MealRepository(database, clock);
    timeline = TimelineService(
      water,
      insulin,
      exercise,
      sleep,
      weight,
      supplement,
      meal,
    );
  });

  /// Saves an entry at a wall time. The amount tells entries apart.
  Future<WaterIntake> drink(DateTime wallTime, [int amountMl = 250]) =>
      water.save(enteredTime: wallTime, amountMl: amountMl);

  Future<List<String>> timesOn(String localDate) async => [
    for (final item in await timeline.watchDay(localDate).first)
      Strings.timeOfDay(item.time),
  ];

  List<int> amounts(List<TimelineItem> items) => [
    for (final item in items) (item as WaterItem).entry.amountMl,
  ];

  test('AC-01.2 records at 12:30, 07:15 and 19:00 are listed as 07:15, 12:30, '
      '19:00', () async {
    for (final (hour, minute) in [(12, 30), (7, 15), (19, 0)]) {
      await drink(DateTime.utc(2026, 3, 10, hour, minute));
    }

    expect(await timesOn('2026-03-10'), ['07:15', '12:30', '19:00']);
  });

  test('AC-01.3 of two records with the same time, the one created first is '
      'listed first', () async {
    final eight = DateTime.utc(2026, 3, 10, 8);
    // The amounts are chosen so that sorting by amount would not pass.
    for (final (second, amount) in [(1, 500), (2, 250), (3, 330)]) {
      clock.nowUtc = DateTime.utc(2026, 3, 31, 12, 0, second);
      await drink(eight, amount);
    }

    final items = await timeline.watchDay('2026-03-10').first;

    expect(amounts(items), [500, 250, 330]);
  });

  test('AC-01.2 a meal takes its place among the other records of its day, '
      'and the list follows changes', () async {
    const food = [
      FoodItem(name: 'Test food', quantity: 1, quantityUnit: 'piece'),
    ];
    await drink(DateTime.utc(2026, 3, 10, 7));
    await drink(DateTime.utc(2026, 3, 10, 19));
    final saved = await meal.save(
      enteredTime: DateTime.utc(2026, 3, 10, 12, 30),
      items: food,
    );
    await meal.save(enteredTime: DateTime.utc(2026, 3, 9, 12), items: food);

    final items = await timeline.watchDay('2026-03-10').first;

    expect(
      [for (final item in items) item.type],
      [TimelineItemType.water, TimelineItemType.meal, TimelineItemType.water],
    );
    expect(await timesOn('2026-03-10'), ['07:00', '12:30', '19:00']);

    await meal.delete(saved.meal.id);
    expect(await timesOn('2026-03-10'), ['07:00', '19:00']);
  });

  test('records with the same time and creation time are sorted by ID', () {
    WaterItem item(String id) => WaterItem(
      WaterIntake(
        id: id,
        occurredAtUtc: 1000,
        utcOffsetMin: 0,
        timeZone: 'Europe/London',
        localDate: '1970-01-01',
        createdAtUtc: 2000,
        updatedAtUtc: 2000,
        source: 'manual',
        amountMl: 250,
      ),
    );

    final items = [item('b'), item('c'), item('a')]..sort(compareTimelineItems);

    expect([for (final item in items) item.id], ['a', 'b', 'c']);
  });

  test('AC-01.9 a record saved at 08:00 in Bratislava still shows 08:00 on its '
      'day after the phone moves to London', () async {
    await drink(DateTime.utc(2026, 3, 10, 8));

    clock.zone = TestZone.london;

    expect(await timesOn('2026-03-10'), ['08:00']);
    expect(await timesOn('2026-03-09'), isEmpty);
    expect(await timesOn('2026-03-11'), isEmpty);
  });

  // In the EU the clocks jump from 02:00 to 03:00 on 29 March 2026.
  test('AC-01.10 records around the clock change of 2026-03-29 each appear '
      'exactly once, at the time entered', () async {
    for (final entered in [
      DateTime.utc(2026, 3, 30, 0, 0),
      DateTime.utc(2026, 3, 29, 23, 59),
      DateTime.utc(2026, 3, 29, 3, 0),
      DateTime.utc(2026, 3, 29, 1, 59),
      DateTime.utc(2026, 3, 29, 0, 0),
      DateTime.utc(2026, 3, 28, 23, 59),
      DateTime.utc(2026, 3, 28, 2, 30),
    ]) {
      await drink(entered);
    }

    expect(await timesOn('2026-03-28'), ['02:30', '23:59']);
    expect(await timesOn('2026-03-29'), ['00:00', '01:59', '03:00', '23:59']);
    expect(await timesOn('2026-03-30'), ['00:00']);
  });

  test('a time in the skipped hour stays on its day, as entered', () async {
    await drink(DateTime.utc(2026, 3, 29, 2, 30));

    expect(await timesOn('2026-03-29'), ['02:30']);
  });

  test('the day is delivered again after every change', () async {
    final expectation = expectLater(
      timeline.watchDay('2026-03-10').map(amounts),
      emitsInOrder([
        isEmpty,
        [250],
        [500],
        isEmpty,
      ]),
    );
    await pumpEventQueue();

    final entry = await drink(DateTime.utc(2026, 3, 10, 8));
    await pumpEventQueue();
    await water.update(
      entry.id,
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      amountMl: 500,
    );
    await pumpEventQueue();
    await water.delete(entry.id);

    await expectation;
  });

  test(
    'AC-01.2 records of different types are listed in one time order',
    () async {
      await drink(DateTime.utc(2026, 3, 10, 19));
      await exercise.save(
        enteredTime: DateTime.utc(2026, 3, 10, 7, 15),
        activityType: 'walking',
        durationMin: 30,
      );
      await insulin.save(
        enteredTime: DateTime.utc(2026, 3, 10, 12, 30),
        units: 4,
      );

      final items = await timeline.watchDay('2026-03-10').first;

      expect(
        [for (final item in items) item.type],
        [
          TimelineItemType.exercise,
          TimelineItemType.insulin,
          TimelineItemType.water,
        ],
      );
      expect(await timesOn('2026-03-10'), ['07:15', '12:30', '19:00']);
      expect(await timesOn('2026-03-09'), isEmpty);
    },
  );

  test(
    'AC-01.3 across types too, the one created first is listed first',
    () async {
      final eight = DateTime.utc(2026, 3, 10, 8);
      clock.nowUtc = DateTime.utc(2026, 3, 31, 12, 0, 1);
      await insulin.save(enteredTime: eight, units: 4);
      clock.nowUtc = DateTime.utc(2026, 3, 31, 12, 0, 2);
      await drink(eight);
      clock.nowUtc = DateTime.utc(2026, 3, 31, 12, 0, 3);
      await exercise.save(
        enteredTime: eight,
        activityType: 'cardio',
        durationMin: 30,
      );

      final items = await timeline.watchDay('2026-03-10').first;

      expect(
        [for (final item in items) item.type],
        [
          TimelineItemType.insulin,
          TimelineItemType.water,
          TimelineItemType.exercise,
        ],
      );
    },
  );

  test(
    'only the visible types are listed, and hiding deletes nothing',
    () async {
      await drink(DateTime.utc(2026, 3, 10, 8));

      expect(
        await timeline.watchDay('2026-03-10', visibleTypes: {}).first,
        isEmpty,
      );
      expect(
        await timeline
            .watchDay('2026-03-10', visibleTypes: {TimelineItemType.water})
            .first,
        hasLength(1),
      );
      expect(await timeline.watchDay('2026-03-10').first, hasLength(1));
    },
  );

  test('AC-17.3 a sleep from 23:00 on 3 March to 07:00 on 4 March is on 4 '
      'March, at its end time, and not on 3 March', () async {
    // Entries before and after the wake-up time, and one before the start.
    await drink(DateTime.utc(2026, 3, 4, 8));
    await drink(DateTime.utc(2026, 3, 4, 6, 30));
    await drink(DateTime.utc(2026, 3, 3, 12));
    await sleep.save(
      enteredStart: DateTime.utc(2026, 3, 3, 23),
      enteredEnd: DateTime.utc(2026, 3, 4, 7),
    );

    final wakeDay = await timeline.watchDay('2026-03-04').first;

    expect(
      [for (final item in wakeDay) item.type],
      [TimelineItemType.water, TimelineItemType.sleep, TimelineItemType.water],
    );
    expect(await timesOn('2026-03-04'), ['06:30', '07:00', '08:00']);
    expect(await timesOn('2026-03-03'), ['12:00']);
  });

  test('AC-01.2 sleep and weight take their place among the others', () async {
    await weight.save(
      enteredTime: DateTime.utc(2026, 3, 10, 7, 10),
      weightKg: 80,
    );
    await drink(DateTime.utc(2026, 3, 10, 6));
    await sleep.save(
      enteredStart: DateTime.utc(2026, 3, 9, 23),
      enteredEnd: DateTime.utc(2026, 3, 10, 7),
    );

    final items = await timeline.watchDay('2026-03-10').first;

    expect(
      [for (final item in items) item.type],
      [TimelineItemType.water, TimelineItemType.sleep, TimelineItemType.weight],
    );
  });

  test('AC-01.2 supplements take their place among the others', () async {
    await drink(DateTime.utc(2026, 3, 10, 9));
    await supplement.save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      name: 'Test supplement',
    );
    await supplement.save(
      enteredTime: DateTime.utc(2026, 3, 9, 8),
      name: 'Other day',
    );
    await weight.save(enteredTime: DateTime.utc(2026, 3, 10, 7), weightKg: 80);

    final items = await timeline.watchDay('2026-03-10').first;

    expect(
      [for (final item in items) item.type],
      [
        TimelineItemType.weight,
        TimelineItemType.supplement,
        TimelineItemType.water,
      ],
    );
    expect(await timesOn('2026-03-10'), ['07:00', '08:00', '09:00']);
  });

  test('AC-04.1 only the visible types are listed, in time order', () async {
    await drink(DateTime.utc(2026, 3, 10, 8));
    await insulin.save(
      enteredTime: DateTime.utc(2026, 3, 10, 9),
      units: 4,
      insulinType: 'Test insulin',
    );
    await weight.save(enteredTime: DateTime.utc(2026, 3, 10, 7), weightKg: 80);

    final items = await timeline
        .watchDay(
          '2026-03-10',
          visibleTypes: {TimelineItemType.water, TimelineItemType.weight},
        )
        .first;

    expect(
      [for (final item in items) item.type],
      [TimelineItemType.weight, TimelineItemType.water],
    );
    expect(
      await timeline.watchDay('2026-03-10', visibleTypes: {}).first,
      isEmpty,
    );
  });

  test('AC-04.2 a type shown again has the same records as before', () async {
    await drink(DateTime.utc(2026, 3, 10, 8), 300);
    final before = await timeline.watchDay('2026-03-10').first;

    await timeline.watchDay('2026-03-10', visibleTypes: {}).first;

    final after = await timeline
        .watchDay('2026-03-10', visibleTypes: {TimelineItemType.water})
        .first;
    expect(amounts(after), [300]);
    expect(
      (after.single as WaterItem).entry,
      (before.single as WaterItem).entry,
    );
  });

  group('merging the streams of several record types', () {
    test('waits for all of them, then follows each', () async {
      final first = StreamController<String>();
      final second = StreamController<String>();
      final events = <List<String>>[];
      var done = false;
      latestOfEach([first.stream, second.stream])
          .listen(events.add, onDone: () => done = true);

      second.add('b1');
      await pumpEventQueue();
      expect(events, isEmpty);

      first.add('a1');
      await pumpEventQueue();
      second.add('b2');
      await pumpEventQueue();

      expect(events, [
        ['a1', 'b1'],
        ['a1', 'b2'],
      ]);

      await first.close();
      await pumpEventQueue();
      expect(done, isFalse);
      await second.close();
      await pumpEventQueue();
      expect(done, isTrue);
    });

    test('passes errors on and stops listening when cancelled', () async {
      final first = StreamController<String>();
      final second = StreamController<String>();
      final errors = <Object>[];
      final subscription = latestOfEach([first.stream, second.stream])
          .listen((_) {}, onError: errors.add);

      first.addError('synthetic failure');
      await pumpEventQueue();
      expect(errors, ['synthetic failure']);

      await subscription.cancel();
      expect(first.hasListener, isFalse);
      expect(second.hasListener, isFalse);
    });
  });
}
