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

  // The 14 micronutrients of SPEC FR-26, in the units of SPEC §9.3: the content
  // of one `amount_unit`, not of the whole amount (added in version 11). An
  // empty column means "not recorded", never zero.

  RealColumn get fibreG => real().nullable().check(
    // ignore: recursive_getters
    fibreG.isBiggerOrEqualValue(0),
  )();

  RealColumn get sodiumMg => real().nullable().check(
    // ignore: recursive_getters
    sodiumMg.isBiggerOrEqualValue(0),
  )();

  RealColumn get potassiumMg => real().nullable().check(
    // ignore: recursive_getters
    potassiumMg.isBiggerOrEqualValue(0),
  )();

  RealColumn get calciumMg => real().nullable().check(
    // ignore: recursive_getters
    calciumMg.isBiggerOrEqualValue(0),
  )();

  RealColumn get magnesiumMg => real().nullable().check(
    // ignore: recursive_getters
    magnesiumMg.isBiggerOrEqualValue(0),
  )();

  RealColumn get ironMg => real().nullable().check(
    // ignore: recursive_getters
    ironMg.isBiggerOrEqualValue(0),
  )();

  RealColumn get vitaminAUg => real().nullable().check(
    // ignore: recursive_getters
    vitaminAUg.isBiggerOrEqualValue(0),
  )();

  RealColumn get vitaminCMg => real().nullable().check(
    // ignore: recursive_getters
    vitaminCMg.isBiggerOrEqualValue(0),
  )();

  RealColumn get vitaminDUg => real().nullable().check(
    // ignore: recursive_getters
    vitaminDUg.isBiggerOrEqualValue(0),
  )();

  RealColumn get vitaminEMg => real().nullable().check(
    // ignore: recursive_getters
    vitaminEMg.isBiggerOrEqualValue(0),
  )();

  RealColumn get vitaminKUg => real().nullable().check(
    // ignore: recursive_getters
    vitaminKUg.isBiggerOrEqualValue(0),
  )();

  RealColumn get vitaminB6Mg => real().nullable().check(
    // ignore: recursive_getters
    vitaminB6Mg.isBiggerOrEqualValue(0),
  )();

  RealColumn get vitaminB12Ug => real().nullable().check(
    // ignore: recursive_getters
    vitaminB12Ug.isBiggerOrEqualValue(0),
  )();

  RealColumn get folateUg => real().nullable().check(
    // ignore: recursive_getters
    folateUg.isBiggerOrEqualValue(0),
  )();
}
