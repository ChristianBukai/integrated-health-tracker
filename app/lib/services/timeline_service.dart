import 'dart:async';

import '../data/repositories/exercise_repository.dart';
import '../data/repositories/insulin_repository.dart';
import '../data/repositories/meal_repository.dart';
import '../data/repositories/sleep_repository.dart';
import '../data/repositories/supplement_repository.dart';
import '../data/repositories/water_repository.dart';
import '../data/repositories/weight_repository.dart';
import '../models/timeline_item.dart';

/// Gathers one day's records of every type into a single sorted list
/// (DESIGN §3).
class TimelineService {
  TimelineService(
    this._water,
    this._insulin,
    this._exercise,
    this._sleep,
    this._weight,
    this._supplement,
    this._meal,
  );

  final WaterRepository _water;
  final InsulinRepository _insulin;
  final ExerciseRepository _exercise;
  final SleepRepository _sleep;
  final WeightRepository _weight;
  final SupplementRepository _supplement;
  final MealRepository _meal;

  /// The items of one `local_date` (`YYYY-MM-DD`), in time order. A new list
  /// arrives after every change.
  ///
  /// Only the types in [visibleTypes] are included; null means all of them.
  Stream<List<TimelineItem>> watchDay(
    String localDate, {
    Set<TimelineItemType>? visibleTypes,
  }) {
    // One stream per record type. Later build steps add theirs.
    final perType = <Stream<List<TimelineItem>>>[
      _meal
          .watchByDate(localDate)
          .map((meals) => [for (final meal in meals) MealTimelineItem(meal)]),
      _water
          .watchByDate(localDate)
          .map((entries) => [for (final entry in entries) WaterItem(entry)]),
      _insulin
          .watchByDate(localDate)
          .map((events) => [for (final event in events) InsulinItem(event)]),
      _exercise
          .watchByDate(localDate)
          .map(
            (sessions) => [
              for (final session in sessions) ExerciseItem(session),
            ],
          ),
      _sleep
          .watchByDate(localDate)
          .map((records) => [for (final record in records) SleepItem(record)]),
      _weight
          .watchByDate(localDate)
          .map(
            (measurements) => [
              for (final measurement in measurements) WeightItem(measurement),
            ],
          ),
      _supplement
          .watchByDate(localDate)
          .map(
            (intakes) => [for (final intake in intakes) SupplementItem(intake)],
          ),
    ];
    return latestOfEach(perType).map(
      (lists) =>
          itemsOfTypes([for (final list in lists) ...list], visibleTypes)
            ..sort(compareTimelineItems),
    );
  }
}

/// The [items] whose type is in [visibleTypes], in the same order; null means
/// all of them. Filtering only leaves items out of the list: no record is
/// changed or deleted (FR-10).
List<TimelineItem> itemsOfTypes(
  List<TimelineItem> items,
  Set<TimelineItemType>? visibleTypes,
) => [
  for (final item in items)
    if (visibleTypes == null || visibleTypes.contains(item.type)) item,
];

/// The order of a day (DESIGN §6.6, rule 4): sort time, then creation time,
/// then ID.
int compareTimelineItems(TimelineItem a, TimelineItem b) {
  var result = a.sortTimeUtc.compareTo(b.sortTimeUtc);
  if (result == 0) result = a.createdAtUtc.compareTo(b.createdAtUtc);
  if (result == 0) result = a.id.compareTo(b.id);
  return result;
}

/// Merges several streams: each event holds the latest value of every source,
/// in the order of [sources]. The first event comes once all have delivered.
Stream<List<T>> latestOfEach<T>(List<Stream<T>> sources) {
  return Stream.multi((controller) {
    final latest = <int, T>{};
    var finished = 0;
    final subscriptions = [
      for (var index = 0; index < sources.length; index++)
        sources[index].listen(
          (value) {
            latest[index] = value;
            if (latest.length == sources.length) {
              controller.add([
                for (var i = 0; i < sources.length; i++) latest[i] as T,
              ]);
            }
          },
          onError: controller.addError,
          onDone: () {
            if (++finished == sources.length) controller.close();
          },
        ),
    ];
    controller.onCancel = () => Future.wait([
      for (final subscription in subscriptions) subscription.cancel(),
    ]);
  });
}
