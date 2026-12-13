import 'package:drift/drift.dart';

import 'common.dart';

/// Insulin events, exactly as the user recorded them (DESIGN §6.4).
@TableIndex(name: 'insulin_events_local_date', columns: {#localDate})
class InsulinEvents extends Table with RecordColumns {
  /// Above 0, at most 100. Decimals are allowed.
  RealColumn get units => real().check(
    // ignore: recursive_getters
    units.isBiggerThanValue(0) & units.isSmallerOrEqualValue(100),
  )();

  TextColumn get insulinType => text().nullable().check(
    // ignore: recursive_getters
    insulinType.length.isSmallerOrEqualValue(100),
  )();
}
