import 'package:drift/drift.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/starter_supplements.dart';
import 'package:integrated_health_tracker/data/repositories/exercise_repository.dart';
import 'package:integrated_health_tracker/data/repositories/glucose_repository.dart';
import 'package:integrated_health_tracker/data/repositories/insulin_repository.dart';
import 'package:integrated_health_tracker/data/repositories/meal_repository.dart';
import 'package:integrated_health_tracker/data/repositories/reminder_settings_repository.dart';
import 'package:integrated_health_tracker/data/repositories/saved_meal_repository.dart';
import 'package:integrated_health_tracker/data/repositories/saved_supplement_repository.dart';
import 'package:integrated_health_tracker/data/repositories/settings_repository.dart';
import 'package:integrated_health_tracker/data/repositories/sleep_repository.dart';
import 'package:integrated_health_tracker/data/repositories/supplement_repository.dart';
import 'package:integrated_health_tracker/data/repositories/target_repository.dart';
import 'package:integrated_health_tracker/data/repositories/water_repository.dart';
import 'package:integrated_health_tracker/data/repositories/weight_repository.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/platform/healthkit_adapter.dart';

import '../test_support/fixed_clock.dart';
import '../test_support/test_database.dart';

void main() {
  final eight = DateTime.utc(2026, 3, 10, 8);

  /// A row written straight to the table, without the repository.
  WaterIntakesCompanion waterRow(String id, {int amountMl = 250}) =>
      WaterIntakesCompanion.insert(
        id: id,
        occurredAtUtc: eight.millisecondsSinceEpoch,
        utcOffsetMin: 0,
        timeZone: 'Europe/London',
        localDate: '2026-03-10',
        createdAtUtc: eight.millisecondsSinceEpoch,
        updatedAtUtc: eight.millisecondsSinceEpoch,
        source: 'manual',
        amountMl: amountMl,
      );

  /// "name type" of every column, with "?" for columns that may be empty.
  Future<List<String>> columnsOf(AppDatabase database, String table) async {
    final rows = await database.customSelect('PRAGMA table_info($table)').get();
    return [
      for (final row in rows)
        '${row.read<String>('name')} ${row.read<String>('type')}'
            '${row.read<int>('notnull') == 1 ? '' : '?'}',
    ];
  }

  group('schema version 12', () {
    test(
      'has the water and settings tables with the designed columns',
      () async {
        final database = inMemoryDatabase();

        expect(database.schemaVersion, 12);
        expect(await columnsOf(database, 'water_intakes'), [
          'id TEXT',
          'occurred_at_utc INTEGER',
          'utc_offset_min INTEGER',
          'time_zone TEXT',
          'local_date TEXT',
          'created_at_utc INTEGER',
          'updated_at_utc INTEGER',
          'source TEXT',
          'notes TEXT?',
          'amount_ml INTEGER',
        ]);
        expect(await columnsOf(database, 'app_settings'), [
          'id INTEGER',
          'glucose_unit TEXT',
          'weight_unit TEXT',
          'water_unit TEXT',
          'disclaimer_accepted INTEGER',
          'health_connect_attempted INTEGER',
          'notifications_requested INTEGER',
          'daily_check_time TEXT?',
        ]);
      },
    );

    test('has the insulin and exercise tables with the designed '
        'columns', () async {
      final database = inMemoryDatabase();
      const common = [
        'id TEXT',
        'occurred_at_utc INTEGER',
        'utc_offset_min INTEGER',
        'time_zone TEXT',
        'local_date TEXT',
        'created_at_utc INTEGER',
        'updated_at_utc INTEGER',
        'source TEXT',
        'notes TEXT?',
      ];

      expect(await columnsOf(database, 'insulin_events'), [
        ...common,
        'units REAL',
        'insulin_type TEXT?',
      ]);
      expect(await columnsOf(database, 'exercise_sessions'), [
        ...common,
        'activity_type TEXT',
        'custom_name TEXT?',
        'duration_min INTEGER',
        'intensity TEXT?',
      ]);
    });

    test('has the sleep and weight tables with the designed columns', () async {
      final database = inMemoryDatabase();
      const common = [
        'id TEXT',
        'occurred_at_utc INTEGER',
        'utc_offset_min INTEGER',
        'time_zone TEXT',
        'local_date TEXT',
        'created_at_utc INTEGER',
        'updated_at_utc INTEGER',
        'source TEXT',
        'notes TEXT?',
      ];

      expect(await columnsOf(database, 'sleep_records'), [
        ...common,
        'end_utc INTEGER',
        'end_utc_offset_min INTEGER',
      ]);
      expect(await columnsOf(database, 'weight_measurements'), [
        ...common,
        'weight_kg REAL',
      ]);
    });

    test('has the supplement table with the designed columns', () async {
      final database = inMemoryDatabase();

      expect(await columnsOf(database, 'supplement_intakes'), [
        'id TEXT',
        'occurred_at_utc INTEGER',
        'utc_offset_min INTEGER',
        'time_zone TEXT',
        'local_date TEXT',
        'created_at_utc INTEGER',
        'updated_at_utc INTEGER',
        'source TEXT',
        'notes TEXT?',
        'name TEXT',
        'amount REAL?',
        'amount_unit TEXT?',
        for (final column in [
          'fibre_g',
          'sodium_mg',
          'potassium_mg',
          'calcium_mg',
          'magnesium_mg',
          'iron_mg',
          'vitamin_a_ug',
          'vitamin_c_mg',
          'vitamin_d_ug',
          'vitamin_e_mg',
          'vitamin_k_ug',
          'vitamin_b6_mg',
          'vitamin_b12_ug',
          'folate_ug',
        ])
          '$column REAL?',
      ]);
    });

    test('refuses a supplement record with a negative micronutrient', () async {
      final database = inMemoryDatabase();
      Future<void> insert(String id, double? magnesium) =>
          database.customStatement(
            'INSERT INTO supplement_intakes (id, occurred_at_utc, '
            'utc_offset_min, time_zone, local_date, created_at_utc, '
            'updated_at_utc, source, name, magnesium_mg) '
            "VALUES (?, 0, 0, 'Europe/London', '2026-03-10', 0, 0, 'manual', "
            "'n', ?)",
            [id, magnesium],
          );

      await expectLater(insert('a', -0.5), throwsA(anything));
      await insert('b', 0);
      await insert('c', null);

      expect(
        await database.select(database.supplementIntakes).get(),
        hasLength(2),
      );
    });

    test('has the meal and food item tables with the designed '
        'columns', () async {
      final database = inMemoryDatabase();

      expect(await columnsOf(database, 'meals'), [
        'id TEXT',
        'occurred_at_utc INTEGER',
        'utc_offset_min INTEGER',
        'time_zone TEXT',
        'local_date TEXT',
        'created_at_utc INTEGER',
        'updated_at_utc INTEGER',
        'source TEXT',
        'notes TEXT?',
        'meal_type TEXT?',
        'name TEXT?',
      ]);
      expect(await columnsOf(database, 'meal_items'), [
        'id TEXT',
        'meal_id TEXT',
        'position INTEGER',
        'name TEXT',
        'quantity REAL',
        'quantity_unit TEXT',
        for (final column in [
          'kcal',
          'protein_g',
          'carbs_g',
          'fat_g',
          'fibre_g',
          'sodium_mg',
          'potassium_mg',
          'calcium_mg',
          'magnesium_mg',
          'iron_mg',
          'vitamin_a_ug',
          'vitamin_c_mg',
          'vitamin_d_ug',
          'vitamin_e_mg',
          'vitamin_k_ug',
          'vitamin_b6_mg',
          'vitamin_b12_ug',
          'folate_ug',
        ])
          '$column REAL?',
      ]);
      final reference = await database
          .customSelect('PRAGMA foreign_key_list(meal_items)')
          .getSingle();
      expect(
        [
          for (final column in ['table', 'from', 'to', 'on_delete'])
            reference.read<String>(column),
        ],
        ['meals', 'meal_id', 'id', 'CASCADE'],
      );
    });

    test('has the saved meal tables with the designed columns', () async {
      final database = inMemoryDatabase();

      expect(await columnsOf(database, 'saved_meals'), [
        'id TEXT',
        'name TEXT',
        'created_at_utc INTEGER',
        'updated_at_utc INTEGER',
      ]);
      // The columns of meal_items, with the saved meal in place of the meal.
      expect(await columnsOf(database, 'saved_meal_items'), [
        for (final column in await columnsOf(database, 'meal_items'))
          column.replaceFirst('meal_id', 'saved_meal_id'),
      ]);
      final reference = await database
          .customSelect('PRAGMA foreign_key_list(saved_meal_items)')
          .getSingle();
      expect(
        [
          for (final column in ['table', 'from', 'to', 'on_delete'])
            reference.read<String>(column),
        ],
        ['saved_meals', 'saved_meal_id', 'id', 'CASCADE'],
      );
    });

    test('has the saved supplement table with the designed columns', () async {
      final database = inMemoryDatabase();

      expect(await columnsOf(database, 'saved_supplements'), [
        'id TEXT',
        'name TEXT',
        'default_amount REAL?',
        'default_unit TEXT?',
        for (final column in [
          'fibre_g',
          'sodium_mg',
          'potassium_mg',
          'calcium_mg',
          'magnesium_mg',
          'iron_mg',
          'vitamin_a_ug',
          'vitamin_c_mg',
          'vitamin_d_ug',
          'vitamin_e_mg',
          'vitamin_k_ug',
          'vitamin_b6_mg',
          'vitamin_b12_ug',
          'folate_ug',
        ])
          '$column REAL?',
        'daily_check INTEGER',
        'created_at_utc INTEGER',
        'updated_at_utc INTEGER',
      ]);
    });

    test(
      'refuses saved supplement values that break the designed rules',
      () async {
        final database = inMemoryDatabase();
        Future<void> insert(
          String id, {
          String name = 'n',
          double? amount,
          String? unit,
          double? magnesium,
        }) => database.customStatement(
          'INSERT INTO saved_supplements (id, name, default_amount, '
          'default_unit, magnesium_mg, created_at_utc, updated_at_utc) '
          'VALUES (?, ?, ?, ?, ?, 0, 0)',
          [id, name, amount, unit, magnesium],
        );

        for (final refused in [
          () => insert('a', name: 'n' * 101),
          () => insert('b', amount: -1),
          () => insert('c', unit: 'u' * 21),
          () => insert('d', magnesium: -0.5),
        ]) {
          await expectLater(refused(), throwsA(anything));
        }
        await insert('e', amount: 0, unit: 'u' * 20, magnesium: 0);
        await expectLater(insert('e'), throwsA(anything));

        // The daily check is 0 or 1.
        await expectLater(
          database.customStatement(
            'INSERT INTO saved_supplements (id, name, daily_check, '
            "created_at_utc, updated_at_utc) VALUES ('f', 'n', 2, 0, 0)",
          ),
          throwsA(anything),
        );

        // The starter list is there as well.
        expect(
          await database.select(database.savedSupplements).get(),
          hasLength(starterSupplements.length + 1),
        );
      },
    );

    test('has the target tables with the designed columns', () async {
      final database = inMemoryDatabase();

      expect(await columnsOf(database, 'nutrition_targets'), [
        'id TEXT',
        'measure TEXT',
        'daily_amount REAL?',
        'effective_from TEXT',
        'updated_at_utc INTEGER',
      ]);
      expect(await columnsOf(database, 'water_targets'), [
        'id TEXT',
        'daily_amount_ml INTEGER?',
        'effective_from TEXT',
        'updated_at_utc INTEGER',
      ]);
    });

    test('has the glucose tables with the designed columns', () async {
      final database = inMemoryDatabase();

      expect(await columnsOf(database, 'glucose_readings'), [
        'id TEXT',
        'healthkit_uuid TEXT',
        'occurred_at_utc INTEGER',
        'utc_offset_min INTEGER',
        'time_zone TEXT',
        'local_date TEXT',
        'value_mg_dl REAL',
        'source_name TEXT',
        'source TEXT',
        'imported_at_utc INTEGER',
      ]);
      expect(await columnsOf(database, 'glucose_sync_state'), [
        'id INTEGER',
        'last_attempt_at_utc INTEGER?',
        'last_success_at_utc INTEGER?',
        'newest_reading_at_utc INTEGER?',
        'last_error TEXT?',
      ]);
    });

    test('has one empty glucose status row and takes no second one', () async {
      final database = inMemoryDatabase();

      await expectLater(
        database
            .into(database.glucoseSyncState)
            .insert(const GlucoseSyncStateCompanion(id: Value(2))),
        throwsA(anything),
      );

      expect(await database.select(database.glucoseSyncState).get(), [
        const GlucoseSyncStateRow(id: 1),
      ]);
    });

    test('has the reminder settings table with the designed columns', () async {
      final database = inMemoryDatabase();

      expect(await columnsOf(database, 'reminder_settings'), [
        'kind TEXT',
        'enabled INTEGER',
        'interval_min INTEGER?',
        'active_from TEXT?',
        'active_to TEXT?',
        'fixed_times TEXT?',
        'updated_at_utc INTEGER',
      ]);
      expect(await database.select(database.reminderSettings).get(), isEmpty);
    });

    test('refuses reminder settings that break the designed rules', () async {
      final database = inMemoryDatabase();
      Future<void> insert(
        String kind, {
        int enabled = 1,
        int? interval,
        String? from,
        String? to,
        String? times,
      }) => database.customStatement(
        'INSERT INTO reminder_settings (kind, enabled, interval_min, '
        'active_from, active_to, fixed_times, updated_at_utc) '
        'VALUES (?, ?, ?, ?, ?, ?, 0)',
        [kind, enabled, interval, from, to, times],
      );
      for (final refused in [
        // A third kind.
        () => insert('sleep'),
        // An interval that is not offered, a time that is not HH:MM, a start
        // that is not before the end.
        () => insert('water', interval: 45),
        () => insert('water', from: '8:00', to: '20:00'),
        () => insert('water', from: '20:00', to: '08:00'),
        () => insert('water', from: '08:00', to: '08:00'),
        // Water settings on a meal row and the other way round.
        () => insert('meal', interval: 60),
        () => insert('water', times: '["08:00"]'),
        () => insert('water', enabled: 2),
      ]) {
        await expectLater(refused(), throwsA(anything));
      }
      expect(await database.select(database.reminderSettings).get(), isEmpty);

      await insert('water', interval: 120, from: '08:00', to: '20:00');
      await insert('meal', times: '["08:00"]');
      // A second row of a kind.
      await expectLater(insert('water'), throwsA(anything));
      await expectLater(insert('meal'), throwsA(anything));

      expect(
        await database.select(database.reminderSettings).get(),
        hasLength(2),
      );
    });

    test('refuses an unknown measure and a second target of one day', () async {
      final database = inMemoryDatabase();
      Future<void> nutrition(String id, String measure, [double? amount = 1]) =>
          database.customStatement(
            'INSERT INTO nutrition_targets (id, measure, daily_amount, '
            'effective_from, updated_at_utc) '
            "VALUES (?, ?, ?, '2026-03-10', 0)",
            [id, measure, amount],
          );
      Future<void> water(String id, int? amountMl) => database.customStatement(
        'INSERT INTO water_targets (id, daily_amount_ml, effective_from, '
        "updated_at_utc) VALUES (?, ?, '2026-03-10', 0)",
        [id, amountMl],
      );
      await nutrition('a', 'kcal');
      await water('a', null);

      for (final refused in [
        () => nutrition('b', 'alcohol_g'),
        () => nutrition('c', 'kcal'),
        () => nutrition('d', 'protein_g', 0),
        () => water('b', 250),
      ]) {
        await expectLater(refused(), throwsA(anything));
      }
      // No amount is allowed: it means "no target".
      await nutrition('e', 'protein_g', null);

      expect(
        await database.select(database.nutritionTargets).get(),
        hasLength(2),
      );
      expect(await database.select(database.waterTargets).get(), hasLength(1));
    });

    test('indexes local_date and switches foreign keys on', () async {
      final database = inMemoryDatabase();

      for (final table in [
        'water_intakes',
        'insulin_events',
        'exercise_sessions',
        'sleep_records',
        'weight_measurements',
        'supplement_intakes',
        'meals',
        'glucose_readings',
      ]) {
        final indexed = await database
            .customSelect('PRAGMA index_info(${table}_local_date)')
            .getSingle();
        expect(indexed.read<String>('name'), 'local_date');
      }
      final foreignKeys = await database
          .customSelect('PRAGMA foreign_keys')
          .getSingle();

      expect(foreignKeys.read<int>('foreign_keys'), 1);
    });

    test('refuses an unknown source and a second settings row', () async {
      final database = inMemoryDatabase();

      await expectLater(
        database
            .into(database.waterIntakes)
            .insert(waterRow('a').copyWith(source: const Value('guess'))),
        throwsA(anything),
      );
      await expectLater(
        database
            .into(database.appSettings)
            .insert(const AppSettingsCompanion(id: Value(2))),
        throwsA(anything),
      );

      expect(await database.select(database.waterIntakes).get(), isEmpty);
      expect(await database.select(database.appSettings).get(), hasLength(1));
    });
  });

  group('T-S3.1 in a Windows test', () {
    test('T-S3.1 records can be saved, read, updated and deleted', () async {
      final database = inMemoryDatabase();
      final table = database.waterIntakes;

      await database.into(table).insert(waterRow('a'));
      expect((await database.select(table).getSingle()).amountMl, 250);

      await database
          .update(table)
          .write(const WaterIntakesCompanion(amountMl: Value(500)));
      expect((await database.select(table).getSingle()).amountMl, 500);

      await database.delete(table).go();
      expect(await database.select(table).get(), isEmpty);
    });

    test('T-S3.1 a failed transaction is rolled back completely', () async {
      final database = inMemoryDatabase();
      final table = database.waterIntakes;
      await database.into(table).insert(waterRow('kept'));

      await expectLater(
        database.transaction(() async {
          await database.into(table).insert(waterRow('first'));
          await database
              .update(table)
              .write(const WaterIntakesCompanion(amountMl: Value(999)));
          // Refused by the database: the same ID again.
          await database.into(table).insert(waterRow('first'));
        }),
        throwsA(anything),
      );

      final rows = await database.select(table).get();
      expect(rows.map((row) => (row.id, row.amountMl)), [('kept', 250)]);
    });
  });

  group('close and reopen a database file', () {
    test('AC-25.1 water entries are all present and unchanged', () async {
      final file = temporaryDatabaseFile();
      final first = openDatabaseFile(file);
      final repository = WaterRepository(first, FixedClock());
      await repository.save(enteredTime: eight, amountMl: 250, notes: 'glass');
      await repository.save(enteredTime: eight, amountMl: 500);
      final before = await first.select(first.waterIntakes).get();
      await first.close();

      final second = openDatabaseFile(file);
      addTearDown(second.close);

      expect(before, hasLength(2));
      expect(await second.select(second.waterIntakes).get(), before);
    });

    test('AC-25.1 insulin events are all present and unchanged', () async {
      final file = temporaryDatabaseFile();
      final first = openDatabaseFile(file);
      final repository = InsulinRepository(first, FixedClock());
      await repository.save(
        enteredTime: eight,
        units: 4.5,
        insulinType: 'Test type A',
        notes: 'note',
      );
      await repository.save(enteredTime: eight, units: 6);
      final before = await first.select(first.insulinEvents).get();
      await first.close();

      final second = openDatabaseFile(file);
      addTearDown(second.close);

      expect(before, hasLength(2));
      expect(await second.select(second.insulinEvents).get(), before);
    });

    test('AC-25.1 exercise sessions are all present and unchanged', () async {
      final file = temporaryDatabaseFile();
      final first = openDatabaseFile(file);
      final repository = ExerciseRepository(first, FixedClock());
      await repository.save(
        enteredTime: eight,
        activityType: 'other',
        customName: 'Test activity',
        durationMin: 30,
        intensity: 'low',
        notes: 'note',
      );
      await repository.save(
        enteredTime: eight,
        activityType: 'cardio',
        durationMin: 45,
      );
      final before = await first.select(first.exerciseSessions).get();
      await first.close();

      final second = openDatabaseFile(file);
      addTearDown(second.close);

      expect(before, hasLength(2));
      expect(await second.select(second.exerciseSessions).get(), before);
    });

    test('AC-25.1 sleep records are all present and unchanged', () async {
      final file = temporaryDatabaseFile();
      final first = openDatabaseFile(file);
      final repository = SleepRepository(first, FixedClock());
      await repository.save(
        enteredStart: DateTime.utc(2026, 3, 9, 23),
        enteredEnd: DateTime.utc(2026, 3, 10, 7),
        notes: 'note',
      );
      await repository.save(
        enteredStart: DateTime.utc(2026, 3, 10, 13),
        enteredEnd: DateTime.utc(2026, 3, 10, 14),
      );
      final before = await first.select(first.sleepRecords).get();
      await first.close();

      final second = openDatabaseFile(file);
      addTearDown(second.close);

      expect(before, hasLength(2));
      expect(await second.select(second.sleepRecords).get(), before);
    });

    test('AC-25.1 weights are all present and unchanged', () async {
      final file = temporaryDatabaseFile();
      final first = openDatabaseFile(file);
      final repository = WeightRepository(first, FixedClock());
      await repository.save(enteredTime: eight, weightKg: 80, notes: 'note');
      await repository.save(enteredTime: eight, weightKg: 79.25);
      final before = await first.select(first.weightMeasurements).get();
      await first.close();

      final second = openDatabaseFile(file);
      addTearDown(second.close);

      expect(before, hasLength(2));
      expect(await second.select(second.weightMeasurements).get(), before);
    });

    test('AC-25.1 supplement records are all present and unchanged', () async {
      final file = temporaryDatabaseFile();
      final first = openDatabaseFile(file);
      final repository = SupplementRepository(first, FixedClock());
      await repository.save(
        enteredTime: eight,
        name: 'Test supplement',
        amount: 1.5,
        amountUnit: 'capsule',
        notes: 'note',
      );
      await repository.save(enteredTime: eight, name: 'Other supplement');
      await repository.save(
        enteredTime: eight,
        name: 'Third supplement',
        amount: 2,
        amountUnit: 'tablet',
        nutrients: {Nutrient.magnesium: 42, Nutrient.vitaminC: 120},
      );
      final before = await first.select(first.supplementIntakes).get();
      await first.close();

      final second = openDatabaseFile(file);
      addTearDown(second.close);

      expect(before, hasLength(3));
      expect(
        before.where((row) => row.magnesiumMg == 42 && row.vitaminCMg == 120),
        hasLength(1),
      );
      expect(await second.select(second.supplementIntakes).get(), before);
    });

    test('AC-25.1 meals and their food items are all present and '
        'unchanged', () async {
      final file = temporaryDatabaseFile();
      final first = openDatabaseFile(file);
      final repository = MealRepository(first, FixedClock());
      await repository.save(
        enteredTime: eight,
        mealType: 'lunch',
        name: 'Test meal',
        notes: 'note',
        items: const [
          FoodItem(
            name: 'Test food',
            quantity: 150,
            quantityUnit: 'g',
            nutrients: {Nutrient.kcal: 200, Nutrient.folate: 1.5},
          ),
          FoodItem(name: 'Other food', quantity: 1, quantityUnit: 'bowl'),
        ],
      );
      final meals = await first.select(first.meals).get();
      final items = await first.select(first.mealItems).get();
      await first.close();

      final second = openDatabaseFile(file);
      addTearDown(second.close);

      expect(meals, hasLength(1));
      expect(items, hasLength(2));
      expect(await second.select(second.meals).get(), meals);
      expect(await second.select(second.mealItems).get(), items);
    });

    test('AC-25.1 saved meals and their food items are all present and '
        'unchanged', () async {
      final file = temporaryDatabaseFile();
      final first = openDatabaseFile(file);
      final repository = SavedMealRepository(first, FixedClock());
      await repository.save(
        name: 'Test meal',
        items: const [
          FoodItem(
            name: 'Test food',
            quantity: 150,
            quantityUnit: 'g',
            nutrients: {Nutrient.kcal: 200, Nutrient.folate: 1.5},
          ),
          FoodItem(name: 'Other food', quantity: 1, quantityUnit: 'bowl'),
        ],
      );
      final meals = await first.select(first.savedMeals).get();
      final items = await first.select(first.savedMealItems).get();
      await first.close();

      final second = openDatabaseFile(file);
      addTearDown(second.close);

      expect(meals, hasLength(1));
      expect(items, hasLength(2));
      expect(await second.select(second.savedMeals).get(), meals);
      expect(await second.select(second.savedMealItems).get(), items);
    });

    test('AC-25.1 saved supplements, with the starter list, are all present '
        'and unchanged', () async {
      final file = temporaryDatabaseFile();
      final first = openDatabaseFile(file);
      final repository = SavedSupplementRepository(first, FixedClock());
      await repository.save(
        name: 'Test supplement',
        amount: 2,
        unit: 'tablet',
        nutrients: {Nutrient.magnesium: 42, Nutrient.folate: 200},
      );
      await repository.save(name: 'Other supplement', dailyCheck: true);
      final before = await first.select(first.savedSupplements).get();
      await first.close();

      final second = openDatabaseFile(file);
      addTearDown(second.close);

      expect(before, hasLength(starterSupplements.length + 2));
      // The daily check of the starter entry and of the new one are kept.
      expect(
        before.where((row) => row.dailyCheck).map((row) => row.name).toList()
          ..sort(),
        ['Creatine', 'Other supplement'],
      );
      expect(await second.select(second.savedSupplements).get(), before);
    });

    test('AC-25.1 targets are all present and unchanged', () async {
      final file = temporaryDatabaseFile();
      final first = openDatabaseFile(file);
      final repository = TargetRepository(first, FixedClock());
      await repository.setAll(
        nutrition: {Nutrient.kcal: 2000, Nutrient.vitaminB12: 2.4},
        water: (dailyAmountMl: 2000),
        effectiveFrom: '2026-03-01',
      );
      await repository.setAll(
        nutrition: {Nutrient.kcal: null},
        water: (dailyAmountMl: null),
        effectiveFrom: '2026-03-10',
      );
      final nutrition = await first.select(first.nutritionTargets).get();
      final water = await first.select(first.waterTargets).get();
      await first.close();

      final second = openDatabaseFile(file);
      addTearDown(second.close);

      expect(nutrition, hasLength(3));
      expect(water, hasLength(2));
      expect(await second.select(second.nutritionTargets).get(), nutrition);
      expect(await second.select(second.waterTargets).get(), water);
    });

    test('AC-25.1 reminder settings are all present and unchanged', () async {
      final file = temporaryDatabaseFile();
      final first = openDatabaseFile(file);
      final repository = ReminderSettingsRepository(first, FixedClock());
      await repository.saveWater(
        const WaterReminder(
          enabled: true,
          intervalMin: 90,
          fromMinute: 7 * 60 + 30,
          toMinute: 21 * 60,
        ),
      );
      await repository.saveMeal(
        const MealReminder(enabled: true, times: [13 * 60, 8 * 60]),
      );
      final rows = await first.select(first.reminderSettings).get();
      await first.close();

      final second = openDatabaseFile(file);
      addTearDown(second.close);

      expect(rows, hasLength(2));
      expect(await second.select(second.reminderSettings).get(), rows);
      expect(
        await ReminderSettingsRepository(second, FixedClock()).get(),
        const Reminders(
          water: WaterReminder(
            enabled: true,
            intervalMin: 90,
            fromMinute: 7 * 60 + 30,
            toMinute: 21 * 60,
          ),
          meal: MealReminder(enabled: true, times: [8 * 60, 13 * 60]),
        ),
      );
    });

    test('AC-25.1 AC-06.4 glucose readings and their status are all present '
        'and unchanged', () async {
      final file = temporaryDatabaseFile();
      final first = openDatabaseFile(file);
      final repository = GlucoseRepository(first, FixedClock());
      await repository.recordAttempt();
      await repository.importReadings([
        for (final minute in [0, 5])
          GlucoseSample(
            uuid: 'synthetic-$minute',
            mgPerDl: 100.0 + minute,
            time: eight.add(Duration(minutes: minute)),
            sourceName: 'Dexcom G6',
          ),
      ]);
      await repository.recordSuccess();
      final readings = await first.select(first.glucoseReadings).get();
      final status = await first.select(first.glucoseSyncState).get();
      await first.close();

      final second = openDatabaseFile(file);
      addTearDown(second.close);

      expect(readings, hasLength(2));
      expect(await second.select(second.glucoseReadings).get(), readings);
      // Still the one row: reopening does not add an empty one.
      expect(status, hasLength(1));
      expect(await second.select(second.glucoseSyncState).get(), status);
    });

    test('AC-25.1 settings are present and unchanged', () async {
      final file = temporaryDatabaseFile();
      final first = openDatabaseFile(file);
      final before = await SettingsRepository(first).update(
        glucoseUnit: 'mmol_l',
        weightUnit: 'lb',
        waterUnit: 'fl_oz',
        disclaimerAccepted: true,
        healthConnectAttempted: true,
        notificationsRequested: true,
      );
      final withTime = await SettingsRepository(first)
          .setDailyCheckTime(20 * 60);
      await first.close();

      final second = openDatabaseFile(file);
      addTearDown(second.close);

      // Still the one row: reopening does not add the defaults again.
      expect(await second.select(second.appSettings).get(), [withTime]);
      expect(before.dailyCheckTime, null);
      expect(withTime.dailyCheckTime, '20:00');
    });
  });
}
