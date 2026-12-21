import '../data/database.dart';

/// One daily check on one day (DESIGN §8.5): a saved supplement with the daily
/// check on, and the supplement records of that day that count as ticking it.
///
/// Nothing is stored for the tick. A box is ticked when the day has a supplement
/// record with the same name as the entry, ignoring case, however the record was
/// logged (AC-21.13).
class DailyCheck {
  const DailyCheck(this.entry, this.records);

  /// The saved supplement.
  final SavedSupplement entry;

  /// The records of the day with the entry's name, oldest first.
  final List<SupplementIntake> records;

  bool get ticked => records.isNotEmpty;

  static String _key(String name) => name.trim().toLowerCase();

  /// The daily checks among [saved] (those with the daily check on), with the
  /// records of one day, [intakes], that tick them. The order of [saved] is
  /// kept.
  static List<DailyCheck> of(
    List<SavedSupplement> saved,
    List<SupplementIntake> intakes,
  ) => [
    for (final entry in saved)
      if (entry.dailyCheck)
        DailyCheck(entry, [
          for (final intake in intakes)
            if (_key(intake.name) == _key(entry.name)) intake,
        ]),
  ];
}
