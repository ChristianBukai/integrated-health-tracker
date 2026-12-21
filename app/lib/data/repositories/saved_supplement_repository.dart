import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../../models/nutrient_totals.dart';
import '../../services/clock.dart';
import '../database.dart';
import 'repository_support.dart';

/// The only code that reads and writes saved supplements (FR-43).
///
/// A saved supplement describes one piece (one tablet, one capsule). It only
/// ever touches the saved supplements: supplements already logged are copies
/// and stay as they are (AC-21.3). The repository never works out or fills in
/// an amount; it stores what the user typed. The micronutrients are those of
/// one piece, as printed on the label (DESIGN §6.8).
///
/// Every write runs in a transaction and fails with [SaveFailed].
class SavedSupplementRepository {
  SavedSupplementRepository(this._db, this._clock);

  final AppDatabase _db;
  final Clock _clock;

  /// Saves a new saved supplement and returns it as stored.
  Future<SavedSupplement> save({
    required String name,
    double? amount,
    String? unit,
    Map<Nutrient, double> nutrients = const {},
    bool dailyCheck = false,
  }) => guardWrite(
    () => _db.transaction(() async {
      _check(name);
      final now = _clock.now().millisecondsSinceEpoch;
      return _db
          .into(_db.savedSupplements)
          .insertReturning(
            _withNutrients(
              SavedSupplementsCompanion.insert(
                id: const Uuid().v4(),
                name: name.trim(),
                defaultAmount: Value(amount),
                defaultUnit: Value(trimmedOrNull(unit)),
                dailyCheck: Value(dailyCheck),
                createdAtUtc: now,
                updatedAtUtc: now,
              ),
              nutrients,
            ),
          );
    }),
  );

  /// Replaces the name, amount and unit of the saved supplement [id] and
  /// returns it as stored. With [nutrients] the micronutrients are replaced
  /// too, and with [dailyCheck] the daily check; without them the ones it
  /// holds are kept.
  Future<SavedSupplement> update(
    String id, {
    required String name,
    double? amount,
    String? unit,
    Map<Nutrient, double>? nutrients,
    bool? dailyCheck,
  }) => guardWrite(
    () => _db.transaction(() async {
      _check(name);
      final values = SavedSupplementsCompanion(
        name: Value(name.trim()),
        defaultAmount: Value(amount),
        defaultUnit: Value(trimmedOrNull(unit)),
        dailyCheck: Value.absentIfNull(dailyCheck),
        updatedAtUtc: Value(_clock.now().millisecondsSinceEpoch),
      );
      final rows = await (_db.update(_db.savedSupplements)..where(_hasId(id)))
          .writeReturning(
            nutrients == null ? values : _withNutrients(values, nutrients),
          );
      if (rows.isEmpty) throw StateError('No saved supplement to update.');
      return rows.single;
    }),
  );

  /// Removes the saved supplement [id]. Nothing happens if it is already gone.
  /// A deleted entry never comes back by itself (AC-21.5).
  Future<void> delete(String id) => guardWrite(
    () => _db.transaction(() async {
      await (_db.delete(_db.savedSupplements)..where(_hasId(id))).go();
    }),
  );

  /// The saved supplement [id], or null if there is none.
  Future<SavedSupplement?> getById(String id) =>
      (_db.select(_db.savedSupplements)..where(_hasId(id))).getSingleOrNull();

  /// Every saved supplement, by name, ignoring case. A new list arrives after
  /// every change.
  Stream<List<SavedSupplement>> watchAll() =>
      (_db.select(_db.savedSupplements)..orderBy([
            // "apple" and "Apple" belong together.
            (row) => OrderingTerm.asc(row.name.collate(Collate.noCase)),
            (row) => OrderingTerm.asc(row.createdAtUtc),
            (row) => OrderingTerm.asc(row.id),
          ]))
          .watch();

  /// The saved supplements with the daily check on, by name, ignoring case.
  Future<List<SavedSupplement>> getDailyChecks() =>
      (_db.select(_db.savedSupplements)
            ..where((row) => row.dailyCheck.equals(true))
            ..orderBy([
              (row) => OrderingTerm.asc(row.name.collate(Collate.noCase)),
              (row) => OrderingTerm.asc(row.createdAtUtc),
              (row) => OrderingTerm.asc(row.id),
            ]))
          .get();

  void _check(String name) {
    if (name.trim().isEmpty) {
      throw ArgumentError('A saved supplement needs a name.');
    }
  }

  /// [row] with the 14 micronutrient columns set from [nutrients]: a nutrient
  /// that is not in the map is stored as "not recorded".
  SavedSupplementsCompanion _withNutrients(
    SavedSupplementsCompanion row,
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

  Expression<bool> Function($SavedSupplementsTable) _hasId(String id) =>
      (row) => row.id.equals(id);
}
