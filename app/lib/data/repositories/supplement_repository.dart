import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../models/nutrient_totals.dart';
import '../../services/clock.dart';
import '../../services/record_time.dart';
import '../database.dart';
import '../tables/common.dart';
import 'repository_support.dart';

/// The only code that reads and writes supplement records.
///
/// It stores what the user typed and nothing else: no amount or unit is ever
/// worked out or filled in (FR-42). The micronutrients of one piece are stored
/// as given, and are not multiplied by the amount here (DESIGN §6.8).
///
/// Every write runs in a transaction and fails with [SaveFailed].
/// An `enteredTime` is the wall time the user chose (see [Clock]).
class SupplementRepository {
  SupplementRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Saves a new record and returns it as stored.
  Future<SupplementIntake> save({
    required DateTime enteredTime,
    required String name,
    double? amount,
    String? amountUnit,
    Map<Nutrient, double> nutrients = const {},
    String? notes,
  }) => guardWrite(
    () => _db.transaction(() async {
      final time = await recordTimeFor(enteredTime, _clock);
      final now = _clock.now().millisecondsSinceEpoch;
      return _db
          .into(_db.supplementIntakes)
          .insertReturning(
            _withNutrients(
              SupplementIntakesCompanion.insert(
                id: const Uuid().v4(),
                occurredAtUtc: time.occurredAtUtc,
                utcOffsetMin: time.utcOffsetMin,
                timeZone: time.timeZone,
                localDate: time.localDate,
                createdAtUtc: now,
                updatedAtUtc: now,
                source: RecordSource.manual,
                notes: Value(trimmedOrNull(notes)),
                name: name.trim(),
                amount: Value(amount),
                amountUnit: Value(trimmedOrNull(amountUnit)),
              ),
              nutrients,
            ),
          );
    }),
  );

  /// Replaces the values of the record [id] and returns it as stored. The time
  /// is kept if it was left as it was (see [changedRecordTime]).
  Future<SupplementIntake> update(
    String id, {
    required DateTime enteredTime,
    required String name,
    double? amount,
    String? amountUnit,
    Map<Nutrient, double>? nutrients,
    String? notes,
  }) => guardWrite(
    () => _db.transaction(() async {
      final stored = await getById(id);
      if (stored == null) throw StateError('No supplement record to update.');
      final time = await changedRecordTime(
        enteredTime,
        occurredAtUtc: stored.occurredAtUtc,
        utcOffsetMin: stored.utcOffsetMin,
        clock: _clock,
      );
      final values = SupplementIntakesCompanion(
        occurredAtUtc: Value.absentIfNull(time?.occurredAtUtc),
        utcOffsetMin: Value.absentIfNull(time?.utcOffsetMin),
        timeZone: Value.absentIfNull(time?.timeZone),
        localDate: Value.absentIfNull(time?.localDate),
        updatedAtUtc: Value(_clock.now().millisecondsSinceEpoch),
        notes: Value(trimmedOrNull(notes)),
        name: Value(name.trim()),
        amount: Value(amount),
        amountUnit: Value(trimmedOrNull(amountUnit)),
      );
      final rows = await (_db.update(_db.supplementIntakes)..where(_hasId(id)))
          .writeReturning(
            // Without [nutrients] the stored ones are kept.
            nutrients == null ? values : _withNutrients(values, nutrients),
          );
      return rows.single;
    }),
  );

  /// Removes the record [id]. Nothing happens if it is already gone.
  Future<void> delete(String id) => guardWrite(
    () => _db.transaction(() async {
      await (_db.delete(_db.supplementIntakes)..where(_hasId(id))).go();
    }),
  );

  /// The record [id], or null if there is none.
  Future<SupplementIntake?> getById(String id) =>
      (_db.select(_db.supplementIntakes)..where(_hasId(id))).getSingleOrNull();

  /// The record [id], or null once there is none. A new value arrives after
  /// every change.
  Stream<SupplementIntake?> watchById(String id) => (_db.select(
    _db.supplementIntakes,
  )..where(_hasId(id))).watchSingleOrNull();

  /// The records of one `local_date`, oldest first (DESIGN §6.6, rule 4).
  /// A new list arrives after every change.
  Stream<List<SupplementIntake>> watchByDate(String localDate) =>
      (_db.select(_db.supplementIntakes)
            ..where((row) => row.localDate.equals(localDate))
            ..orderBy([
              (row) => OrderingTerm.asc(row.occurredAtUtc),
              (row) => OrderingTerm.asc(row.createdAtUtc),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .watch();

  /// The records of one `local_date` as they are now, oldest first.
  Future<List<SupplementIntake>> getByDate(String localDate) =>
      (_db.select(_db.supplementIntakes)
            ..where((row) => row.localDate.equals(localDate))
            ..orderBy([
              (row) => OrderingTerm.asc(row.occurredAtUtc),
              (row) => OrderingTerm.asc(row.createdAtUtc),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .get();

  /// The records from the `local_date` [from] to [to], both included, oldest
  /// first. A new list arrives after every change. Used by the summaries.
  Stream<List<SupplementIntake>> watchByDateRange(String from, String to) =>
      (_db.select(_db.supplementIntakes)
            ..where((row) => row.localDate.isBetweenValues(from, to))
            ..orderBy([
              (row) => OrderingTerm.asc(row.occurredAtUtc),
              (row) => OrderingTerm.asc(row.createdAtUtc),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .watch();

  /// [row] with the 14 micronutrient columns set from [nutrients]: a nutrient
  /// that is not in the map is stored as "not recorded".
  SupplementIntakesCompanion _withNutrients(
    SupplementIntakesCompanion row,
    Map<Nutrient, double> nutrients,
  ) => row.copyWith(
    fibreG: Value(nutrients[Nutrient.fibre]),
    sodiumMg: Value(nutrients[Nutrient.sodium]),
    potassiumMg: Value(nutrients[Nutrient.potassium]),
    calciumMg: Value(nutrients[Nutrient.calcium]),
    magnesiumMg: Value(nutrients[Nutrient.magnesium]),
    ironMg: Value(nutrients[Nutrient.iron]),
    vitaminAUg: Value(nutrients[Nutrient.vitaminA]),
    vitaminCMg: Value(nutrients[Nutrient.vitaminC]),
    vitaminDUg: Value(nutrients[Nutrient.vitaminD]),
    vitaminEMg: Value(nutrients[Nutrient.vitaminE]),
    vitaminKUg: Value(nutrients[Nutrient.vitaminK]),
    vitaminB6Mg: Value(nutrients[Nutrient.vitaminB6]),
    vitaminB12Ug: Value(nutrients[Nutrient.vitaminB12]),
    folateUg: Value(nutrients[Nutrient.folate]),
  );

  Expression<bool> Function($SupplementIntakesTable) _hasId(String id) =>
      (row) => row.id.equals(id);
}
