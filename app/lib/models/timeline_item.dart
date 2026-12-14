import '../data/database.dart';
import '../data/repositories/meal_repository.dart';
import '../services/record_time.dart';
import 'nutrient_totals.dart';

/// The record types a timeline can show, in the order the add-entry chooser
/// offers them. Later build steps add theirs.
enum TimelineItemType {
  meal,
  insulin,
  exercise,
  water,
  sleep,
  weight,
  supplement,
}

/// One record on a day's timeline, whatever its type (DESIGN §3).
///
/// The class is `sealed`: each later record type adds its subclass here, and
/// `flutter analyze` then points at every place that must handle it.
sealed class TimelineItem {
  const TimelineItem();

  TimelineItemType get type;

  /// The record's ID.
  String get id;

  /// Where the item sits in the day, in milliseconds since 1970 UTC
  /// (DESIGN §6.6, rule 4). Sleep uses its end here.
  int get sortTimeUtc;

  /// When the record was created; decides between equal times.
  int get createdAtUtc;

  /// The time to show: the wall time as it was entered (DESIGN §6.6, rule 2).
  DateTime get time;
}

/// A meal with its food items.
final class MealTimelineItem extends TimelineItem {
  const MealTimelineItem(this.entry);

  final MealWithItems entry;

  /// The meal's food items, as the nutrition calculator takes them.
  List<FoodItem> get foods => [
    for (final item in entry.items) FoodItem.fromRow(item),
  ];

  @override
  TimelineItemType get type => TimelineItemType.meal;

  @override
  String get id => entry.meal.id;

  @override
  int get sortTimeUtc => entry.meal.occurredAtUtc;

  @override
  int get createdAtUtc => entry.meal.createdAtUtc;

  @override
  DateTime get time =>
      wallTimeOf(entry.meal.occurredAtUtc, entry.meal.utcOffsetMin);
}

/// An insulin event the user recorded.
final class InsulinItem extends TimelineItem {
  const InsulinItem(this.event);

  final InsulinEvent event;

  @override
  TimelineItemType get type => TimelineItemType.insulin;

  @override
  String get id => event.id;

  @override
  int get sortTimeUtc => event.occurredAtUtc;

  @override
  int get createdAtUtc => event.createdAtUtc;

  @override
  DateTime get time => wallTimeOf(event.occurredAtUtc, event.utcOffsetMin);
}

/// An exercise session, at its start time.
final class ExerciseItem extends TimelineItem {
  const ExerciseItem(this.session);

  final ExerciseSession session;

  @override
  TimelineItemType get type => TimelineItemType.exercise;

  @override
  String get id => session.id;

  @override
  int get sortTimeUtc => session.occurredAtUtc;

  @override
  int get createdAtUtc => session.createdAtUtc;

  @override
  DateTime get time => wallTimeOf(session.occurredAtUtc, session.utcOffsetMin);
}

/// Water the user drank.
final class WaterItem extends TimelineItem {
  const WaterItem(this.entry);

  final WaterIntake entry;

  @override
  TimelineItemType get type => TimelineItemType.water;

  @override
  String get id => entry.id;

  @override
  int get sortTimeUtc => entry.occurredAtUtc;

  @override
  int get createdAtUtc => entry.createdAtUtc;

  @override
  DateTime get time => wallTimeOf(entry.occurredAtUtc, entry.utcOffsetMin);
}

/// A sleep, at its end: it belongs to the wake-up day.
final class SleepItem extends TimelineItem {
  const SleepItem(this.record);

  final SleepRecord record;

  @override
  TimelineItemType get type => TimelineItemType.sleep;

  @override
  String get id => record.id;

  @override
  int get sortTimeUtc => record.endUtc;

  @override
  int get createdAtUtc => record.createdAtUtc;

  /// The wake-up time.
  @override
  DateTime get time => wallTimeOf(record.endUtc, record.endUtcOffsetMin);

  /// When the sleep began, as entered.
  DateTime get start => wallTimeOf(record.occurredAtUtc, record.utcOffsetMin);

  int get durationMin => minutesBetween(record.occurredAtUtc, record.endUtc);
}

/// A weight the user measured.
final class WeightItem extends TimelineItem {
  const WeightItem(this.measurement);

  final WeightMeasurement measurement;

  @override
  TimelineItemType get type => TimelineItemType.weight;

  @override
  String get id => measurement.id;

  @override
  int get sortTimeUtc => measurement.occurredAtUtc;

  @override
  int get createdAtUtc => measurement.createdAtUtc;

  @override
  DateTime get time =>
      wallTimeOf(measurement.occurredAtUtc, measurement.utcOffsetMin);
}

/// A supplement the user took.
final class SupplementItem extends TimelineItem {
  const SupplementItem(this.intake);

  final SupplementIntake intake;

  @override
  TimelineItemType get type => TimelineItemType.supplement;

  @override
  String get id => intake.id;

  @override
  int get sortTimeUtc => intake.occurredAtUtc;

  @override
  int get createdAtUtc => intake.createdAtUtc;

  @override
  DateTime get time => wallTimeOf(intake.occurredAtUtc, intake.utcOffsetMin);
}
