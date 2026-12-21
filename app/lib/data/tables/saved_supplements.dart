import 'package:drift/drift.dart';

/// Supplements saved to be logged again by the piece (FR-43, DESIGN §6.8).
///
/// One row describes **one** tablet, capsule or other piece, so the user only
/// says how many were taken. A logged supplement is a copy and has no link back
/// to the saved one (AC-21.3).
///
/// An empty micronutrient column means "not recorded", never zero. The values
/// are the content of one `default_unit`, as printed on the label. They are
/// stored from the start (the starter list has them) and used from step 22a.
class SavedSupplements extends Table {
  /// UUID version 4.
  TextColumn get id => text()();

  TextColumn get name => text().check(
    // ignore: recursive_getters
    name.length.isSmallerOrEqualValue(100),
  )();

  /// The usual amount: for the starter list 1, or nothing (creatine).
  RealColumn get defaultAmount => real().nullable().check(
    // ignore: recursive_getters
    defaultAmount.isBiggerOrEqualValue(0),
  )();

  TextColumn get defaultUnit => text().nullable().check(
    // ignore: recursive_getters
    defaultUnit.length.isSmallerOrEqualValue(20),
  )();

  // The 14 micronutrients of SPEC FR-26, in the units of SPEC §9.3, in one
  // `default_unit`.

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

  /// Whether today's dashboard shows this entry with a tick box (DESIGN §8.5):
  /// for something taken once a day, such as creatine. Ticking it logs an
  /// ordinary supplement record. Added in version 12.
  BoolColumn get dailyCheck => boolean().withDefault(const Constant(false))();

  IntColumn get createdAtUtc => integer()();

  IntColumn get updatedAtUtc => integer()();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
