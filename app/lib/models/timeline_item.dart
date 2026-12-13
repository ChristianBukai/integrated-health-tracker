import '../data/database.dart';
import '../services/record_time.dart';

/// The record types a timeline can show, in the order the add-entry chooser
/// offers them. Later build steps add theirs.
enum TimelineItemType { insulin, exercise, water }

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
  /// (DESIGN §6.6, rule 4). Sleep will use its end here.
  int get sortTimeUtc;

  /// When the record was created; decides between equal times.
  int get createdAtUtc;

  /// The time to show: the wall time as it was entered (DESIGN §6.6, rule 2).
  DateTime get time;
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
