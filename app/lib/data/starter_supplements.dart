import 'package:drift/drift.dart';
import 'package:uuid/uuid.dart';

import '../strings.dart';

/// One entry of the starter list of saved supplements (DESIGN §6.8): one piece
/// of a product, with the micronutrients printed on its label.
class StarterSupplement {
  const StarterSupplement(
    this.name,
    this.unit, {
    this.amount = 1,
    this.nutrients = const {},
    this.dailyCheck = false,
  });

  final String name;

  /// The usual amount, or null for none.
  final double? amount;
  final String unit;

  /// The content of one piece, by column name of `saved_supplements`.
  final Map<String, double> nutrients;

  /// Whether the entry has the daily check on at first (DESIGN §8.5): creatine
  /// only.
  final bool dailyCheck;
}

/// The starter list, as read from the product labels on 2026-12-21 (label
/// serving ÷ number of pieces in it). These are product facts, not records of
/// anyone's intake. The names are in `strings.dart`.
const starterSupplements = [
  StarterSupplement(Strings.starterAshwagandha, Strings.unitCapsule),
  StarterSupplement(
    Strings.starterCreatine,
    Strings.unitGram,
    amount: null,
    dailyCheck: true,
  ),
  StarterSupplement(
    Strings.starterMagnesium,
    Strings.unitCapsule,
    nutrients: {'magnesium_mg': 75},
  ),
  StarterSupplement(
    Strings.starterMensEssentials,
    Strings.unitTablet,
    nutrients: {
      'magnesium_mg': 42,
      'iron_mg': 7.25,
      'vitamin_a_ug': 250,
      'vitamin_c_mg': 120,
      'vitamin_d_ug': 2.5,
      'vitamin_e_mg': 10,
      'vitamin_k_ug': 37.5,
      'vitamin_b6_mg': 2.8,
      'vitamin_b12_ug': 5,
      'folate_ug': 200,
    },
  ),
  StarterSupplement(
    Strings.starterOmega3,
    Strings.unitCapsule,
    nutrients: {'vitamin_e_mg': 1},
  ),
  StarterSupplement(
    Strings.starterVitalityComplex,
    Strings.unitTablet,
    nutrients: {
      'magnesium_mg': 60,
      'iron_mg': 3.5,
      'vitamin_a_ug': 200,
      'vitamin_c_mg': 250,
      'vitamin_e_mg': 12,
      'vitamin_b6_mg': 1.4,
      'vitamin_b12_ug': 2.5,
      'folate_ug': 200,
    },
  ),
  StarterSupplement(
    Strings.starterVitaminD3,
    Strings.unitCapsule,
    nutrients: {'vitamin_d_ug': 140},
  ),
];

/// Adds the starter list to an empty `saved_supplements` table (DESIGN §6.8).
///
/// It runs once in a database's life: when the database is created, or, for a
/// database made before step 22, when it is upgraded to version 10. Nothing
/// checks for the entries later, so one that was edited or deleted stays that
/// way (AC-21.5).
///
/// It is plain SQL on the version-10 columns, so that it keeps working in the
/// upgrade after later versions add columns to the table.
Future<void> insertStarterSupplements(GeneratedDatabase database) async {
  final now = DateTime.now().millisecondsSinceEpoch;
  for (final supplement in starterSupplements) {
    final columns = [
      'id',
      'name',
      'default_amount',
      'default_unit',
      ...supplement.nutrients.keys,
      'created_at_utc',
      'updated_at_utc',
    ];
    await database.customStatement(
      'INSERT INTO saved_supplements (${columns.join(', ')}) '
      'VALUES (${List.filled(columns.length, '?').join(', ')})',
      [
        const Uuid().v4(),
        supplement.name,
        supplement.amount,
        supplement.unit,
        ...supplement.nutrients.values,
        now,
        now,
      ],
    );
  }
}

/// Turns the daily check on for the starter entries that have it on at first
/// (creatine, DESIGN §8.5). An entry is found by its name, exactly as in the
/// starter list, so one the user has renamed is left alone. It adds no entry.
///
/// It runs when the database is created, right after [insertStarterSupplements],
/// and in the upgrade to version 12 that adds the column.
Future<void> enableStarterDailyChecks(GeneratedDatabase database) async {
  for (final supplement in starterSupplements) {
    if (!supplement.dailyCheck) continue;
    await database.customStatement(
      'UPDATE saved_supplements SET daily_check = 1 WHERE name = ?',
      [supplement.name],
    );
  }
}
