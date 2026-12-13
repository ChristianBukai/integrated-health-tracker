import 'package:drift/drift.dart';

import 'common.dart';

/// The allowed values of the `activity_type` column (DESIGN §6.4).
abstract final class ActivityType {
  static const strength = 'strength';
  static const cardio = 'cardio';
  static const walking = 'walking';
  static const other = 'other';
}

/// The allowed values of the `intensity` column (DESIGN §6.4).
abstract final class ExerciseIntensity {
  static const low = 'low';
  static const moderate = 'moderate';
  static const high = 'high';
}

/// Exercise sessions. `occurred_at_utc` is the start (DESIGN §6.4).
@TableIndex(name: 'exercise_sessions_local_date', columns: {#localDate})
class ExerciseSessions extends Table with RecordColumns {
  TextColumn get activityType => text().check(
    // ignore: recursive_getters
    activityType.isIn(const [
      ActivityType.strength,
      ActivityType.cardio,
      ActivityType.walking,
      ActivityType.other,
    ]),
  )();

  TextColumn get customName => text().nullable().check(
    // ignore: recursive_getters
    customName.length.isSmallerOrEqualValue(100),
  )();

  IntColumn get durationMin => integer().check(
    // ignore: recursive_getters
    durationMin.isBetweenValues(1, 600),
  )();

  TextColumn get intensity => text().nullable().check(
    // ignore: recursive_getters
    intensity.isIn(const [
      ExerciseIntensity.low,
      ExerciseIntensity.moderate,
      ExerciseIntensity.high,
    ]),
  )();
}
