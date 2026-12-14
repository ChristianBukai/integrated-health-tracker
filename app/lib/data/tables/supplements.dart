import 'package:drift/drift.dart';

import 'common.dart';

/// Supplements and vitamins the user took, exactly as recorded (DESIGN §6.4).
@TableIndex(name: 'supplement_intakes_local_date', columns: {#localDate})
class SupplementIntakes extends Table with RecordColumns {
  TextColumn get name => text().check(
    // ignore: recursive_getters
    name.length.isSmallerOrEqualValue(100),
  )();

  /// 0 or more, or nothing if the user gave no amount.
  RealColumn get amount => real().nullable().check(
    // ignore: recursive_getters
    amount.isBiggerOrEqualValue(0),
  )();

  TextColumn get amountUnit => text().nullable().check(
    // ignore: recursive_getters
    amountUnit.length.isSmallerOrEqualValue(20),
  )();
}
