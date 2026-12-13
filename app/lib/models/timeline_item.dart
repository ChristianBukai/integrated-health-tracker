import '../data/database.dart';
import '../services/record_time.dart';

/// The record types a timeline can show. Later build steps add theirs.
enum TimelineItemType { water }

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
