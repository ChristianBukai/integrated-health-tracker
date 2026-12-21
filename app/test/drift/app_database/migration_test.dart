// Migration tests (DESIGN §17.1). First written by
// `dart run drift_dev make-migrations`, which leaves this file alone once it
// exists; the data below is filled in by hand. The files in `generated/` are
// rewritten by that command. All data is synthetic.
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:drift_dev/api/migrations_native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';

import 'generated/schema.dart';
import 'generated/schema_v1.dart' as v1;
import 'generated/schema_v2.dart' as v2;
import 'generated/schema_v3.dart' as v3;
import 'generated/schema_v4.dart' as v4;
import 'generated/schema_v5.dart' as v5;
import 'generated/schema_v6.dart' as v6;
import 'generated/schema_v7.dart' as v7;
import 'generated/schema_v8.dart' as v8;
import 'generated/schema_v10.dart' as v10;
import 'generated/schema_v11.dart' as v11;
import 'generated/schema_v12.dart' as v12;
import 'generated/schema_v9.dart' as v9;

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late SchemaVerifier verifier;

  setUpAll(() {
    verifier = SchemaVerifier(GeneratedHelper());
  });

  group('every older version upgrades to every newer one', () {
    const versions = GeneratedHelper.versions;
    for (final (i, fromVersion) in versions.indexed) {
      group('from $fromVersion', () {
        for (final toVersion in versions.skip(i + 1)) {
          test(
            'AC-25.7 to $toVersion gives the tables of that version',
            () async {
              final schema = await verifier.schemaAt(fromVersion);
              final db = AppDatabase(schema.newConnection());
              await verifier.migrateAndValidate(db, toVersion);
              await db.close();
            },
          );
        }
      });
    }
  });

  test('AC-25.7 the upgrade from version 1 to 2 keeps every water entry and '
      'the settings', () async {
    // 10 March 2026, 07:00 and 11:00 UTC.
    const eight = 1773126000000;
    const noon = 1773140400000;
    const oldWater = [
      v1.WaterIntakesData(
        id: 'synthetic-1',
        occurredAtUtc: eight,
        utcOffsetMin: 60,
        timeZone: 'Europe/Bratislava',
        localDate: '2026-03-10',
        createdAtUtc: eight,
        updatedAtUtc: eight,
        source: 'manual',
        notes: 'Glass',
        amountMl: 250,
      ),
      v1.WaterIntakesData(
        id: 'synthetic-2',
        occurredAtUtc: noon,
        utcOffsetMin: 60,
        timeZone: 'Europe/Bratislava',
        localDate: '2026-03-10',
        createdAtUtc: noon,
        updatedAtUtc: noon,
        source: 'manual',
        amountMl: 500,
      ),
    ];
    // Not the default values, so that adding the defaults again would show.
    const oldSettings = [
      v1.AppSettingsData(
        id: 1,
        glucoseUnit: 'mmol_l',
        weightUnit: 'lb',
        waterUnit: 'fl_oz',
        disclaimerAccepted: 1,
        healthConnectAttempted: 1,
        notificationsRequested: 1,
      ),
    ];

    await verifier.testWithDataIntegrity(
      oldVersion: 1,
      newVersion: 2,
      createOld: v1.DatabaseAtV1.new,
      createNew: v2.DatabaseAtV2.new,
      openTestedDatabase: AppDatabase.new,
      createItems: (batch, oldDb) {
        batch.insertAll(oldDb.waterIntakes, oldWater);
        batch.insertAll(oldDb.appSettings, oldSettings);
      },
      validateItems: (newDb) async {
        final water = await newDb.select(newDb.waterIntakes).get();
        expect(
          [for (final row in water) row.toJson()],
          [for (final row in oldWater) row.toJson()],
        );
        final settings = await newDb.select(newDb.appSettings).get();
        expect(
          [for (final row in settings) row.toJson()],
          [for (final row in oldSettings) row.toJson()],
        );
        expect(await newDb.select(newDb.insulinEvents).get(), isEmpty);
        expect(await newDb.select(newDb.exerciseSessions).get(), isEmpty);
      },
    );
  });

  test('AC-25.7 an upgraded database refuses the same values as a new one, and '
      'is marked as version 2', () async {
    final schema = await verifier.schemaAt(1);
    final db = AppDatabase(schema.newConnection());
    await verifier.migrateAndValidate(db, 2);
    const columns =
        'id, occurred_at_utc, utc_offset_min, time_zone, local_date, '
        'created_at_utc, updated_at_utc, source';
    const common = "'x', 0, 0, 'Europe/London', '2026-03-10', 0, 0, 'manual'";

    for (final insert in [
      'INSERT INTO insulin_events ($columns, units) VALUES ($common, 0)',
      'INSERT INTO insulin_events ($columns, units) VALUES ($common, 100.5)',
      'INSERT INTO exercise_sessions ($columns, activity_type, duration_min) '
          "VALUES ($common, 'swimming', 30)",
      'INSERT INTO exercise_sessions ($columns, activity_type, duration_min) '
          "VALUES ($common, 'cardio', 601)",
    ]) {
      await expectLater(db.customStatement(insert), throwsA(anything));
    }
    final version = await db.customSelect('PRAGMA user_version').getSingle();

    expect(version.read<int>('user_version'), 2);
    await db.close();
  });

  test('AC-25.7 an upgrade that fails part of the way changes nothing', () async {
    final schema = await verifier.schemaAt(1);
    schema.rawDatabase
      ..execute(
        'INSERT INTO water_intakes (id, occurred_at_utc, utc_offset_min, '
        'time_zone, local_date, created_at_utc, updated_at_utc, source, '
        "amount_ml) VALUES ('kept', 0, 0, 'Europe/London', '2026-03-10', 0, 0, "
        "'manual', 250)",
      )
      // In the way of the upgrade's last statement.
      ..execute(
        'CREATE INDEX exercise_sessions_local_date ON water_intakes (amount_ml)',
      );
    final db = AppDatabase(schema.newConnection());

    await expectLater(db.select(db.waterIntakes).get(), throwsA(anything));
    await db.close();

    final raw = schema.rawDatabase;
    expect(
      raw.select(
        "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN "
        "('insulin_events', 'exercise_sessions')",
      ),
      isEmpty,
    );
    expect(raw.select('PRAGMA user_version').single['user_version'], 1);
    expect(raw.select('SELECT id FROM water_intakes').single['id'], 'kept');
  });

  group('the upgrade to version 3 (sleep and weight)', () {
    // 10 March 2026, 07:00 and 11:00 UTC.
    const eight = 1773126000000;
    const noon = 1773140400000;

    test('AC-25.7 from version 2 keeps every water entry, insulin event, '
        'exercise session and the settings', () async {
      const oldWater = [
        v2.WaterIntakesData(
          id: 'synthetic-water',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Glass',
          amountMl: 250,
        ),
      ];
      // Not the default values, so that adding the defaults again would show.
      const oldSettings = [
        v2.AppSettingsData(
          id: 1,
          glucoseUnit: 'mmol_l',
          weightUnit: 'lb',
          waterUnit: 'fl_oz',
          disclaimerAccepted: 1,
          healthConnectAttempted: 1,
          notificationsRequested: 1,
        ),
      ];
      const oldInsulin = [
        v2.InsulinEventsData(
          id: 'synthetic-insulin',
          occurredAtUtc: noon,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: noon,
          updatedAtUtc: noon,
          source: 'manual',
          notes: 'Note',
          units: 4.5,
          insulinType: 'Test type A',
        ),
      ];
      const oldExercise = [
        v2.ExerciseSessionsData(
          id: 'synthetic-exercise',
          occurredAtUtc: noon,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: noon,
          updatedAtUtc: noon,
          source: 'manual',
          activityType: 'other',
          customName: 'Test activity',
          durationMin: 30,
          intensity: 'low',
        ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 2,
        newVersion: 3,
        createOld: v2.DatabaseAtV2.new,
        createNew: v3.DatabaseAtV3.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.waterIntakes, oldWater);
          batch.insertAll(oldDb.appSettings, oldSettings);
          batch.insertAll(oldDb.insulinEvents, oldInsulin);
          batch.insertAll(oldDb.exerciseSessions, oldExercise);
        },
        validateItems: (newDb) async {
          Future<List<Map<String, dynamic>>> rows(
            TableInfo<Table, DataClass> table,
          ) async => [
            for (final row in await newDb.select(table).get()) row.toJson(),
          ];

          expect(await rows(newDb.waterIntakes), [
            for (final row in oldWater) row.toJson(),
          ]);
          expect(await rows(newDb.appSettings), [
            for (final row in oldSettings) row.toJson(),
          ]);
          expect(await rows(newDb.insulinEvents), [
            for (final row in oldInsulin) row.toJson(),
          ]);
          expect(await rows(newDb.exerciseSessions), [
            for (final row in oldExercise) row.toJson(),
          ]);
          expect(await rows(newDb.sleepRecords), isEmpty);
          expect(await rows(newDb.weightMeasurements), isEmpty);
        },
      );
    });

    test('AC-25.7 from version 1, two versions behind, keeps every water '
        'entry', () async {
      const oldWater = [
        v1.WaterIntakesData(
          id: 'synthetic-water',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          amountMl: 250,
        ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 1,
        newVersion: 3,
        createOld: v1.DatabaseAtV1.new,
        createNew: v3.DatabaseAtV3.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.waterIntakes, oldWater);
        },
        validateItems: (newDb) async {
          final water = await newDb.select(newDb.waterIntakes).get();
          expect(
            [for (final row in water) row.toJson()],
            [for (final row in oldWater) row.toJson()],
          );
        },
      );
    });

    test(
      'AC-25.7 an upgraded database refuses the same sleep and weight values '
      'as a new one, and is marked as version 3',
      () async {
        final schema = await verifier.schemaAt(2);
        final db = AppDatabase(schema.newConnection());
        await verifier.migrateAndValidate(db, 3);
        const columns =
            'id, occurred_at_utc, utc_offset_min, time_zone, local_date, '
            'created_at_utc, updated_at_utc, source';
        const common =
            "'x', 0, 0, 'Europe/London', '2026-03-10', 0, 0, 'manual'";

        for (final insert in [
          // Ends when it starts, and lasts a millisecond over 24 hours.
          'INSERT INTO sleep_records ($columns, end_utc, end_utc_offset_min) '
              'VALUES ($common, 0, 0)',
          'INSERT INTO sleep_records ($columns, end_utc, end_utc_offset_min) '
              'VALUES ($common, 86400001, 0)',
          'INSERT INTO weight_measurements ($columns, weight_kg) '
              'VALUES ($common, 19.99)',
          'INSERT INTO weight_measurements ($columns, weight_kg) '
              'VALUES ($common, 400.01)',
        ]) {
          await expectLater(db.customStatement(insert), throwsA(anything));
        }
        final version = await db
            .customSelect('PRAGMA user_version')
            .getSingle();

        expect(version.read<int>('user_version'), 3);
        await db.close();
      },
    );

    test('AC-25.7 an upgrade from version 2 that fails part of the way changes '
        'nothing', () async {
      final schema = await verifier.schemaAt(2);
      schema.rawDatabase
        ..execute(
          'INSERT INTO water_intakes (id, occurred_at_utc, utc_offset_min, '
          'time_zone, local_date, created_at_utc, updated_at_utc, source, '
          "amount_ml) VALUES ('kept', 0, 0, 'Europe/London', '2026-03-10', 0, "
          "0, 'manual', 250)",
        )
        // In the way of the upgrade's last statement.
        ..execute(
          'CREATE INDEX weight_measurements_local_date ON water_intakes '
          '(amount_ml)',
        );
      final db = AppDatabase(schema.newConnection());

      await expectLater(db.select(db.waterIntakes).get(), throwsA(anything));
      await db.close();

      final raw = schema.rawDatabase;
      expect(
        raw.select(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN "
          "('sleep_records', 'weight_measurements')",
        ),
        isEmpty,
      );
      expect(raw.select('PRAGMA user_version').single['user_version'], 2);
      expect(raw.select('SELECT id FROM water_intakes').single['id'], 'kept');
    });
  });

  group('the upgrade to version 4 (supplements)', () {
    // 10 March 2026, 07:00 and 11:00 UTC.
    const eight = 1773126000000;
    const noon = 1773140400000;

    test('AC-25.7 from version 3 keeps every record of every type and the '
        'settings', () async {
      const oldWater = [
        v3.WaterIntakesData(
          id: 'synthetic-water',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Glass',
          amountMl: 250,
        ),
      ];
      // Not the default values, so that adding the defaults again would show.
      const oldSettings = [
        v3.AppSettingsData(
          id: 1,
          glucoseUnit: 'mmol_l',
          weightUnit: 'lb',
          waterUnit: 'fl_oz',
          disclaimerAccepted: 1,
          healthConnectAttempted: 1,
          notificationsRequested: 1,
        ),
      ];
      const oldInsulin = [
        v3.InsulinEventsData(
          id: 'synthetic-insulin',
          occurredAtUtc: noon,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: noon,
          updatedAtUtc: noon,
          source: 'manual',
          units: 4.5,
          insulinType: 'Test type A',
        ),
      ];
      const oldExercise = [
        v3.ExerciseSessionsData(
          id: 'synthetic-exercise',
          occurredAtUtc: noon,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: noon,
          updatedAtUtc: noon,
          source: 'manual',
          activityType: 'cardio',
          durationMin: 30,
        ),
      ];
      const oldSleep = [
        v3.SleepRecordsData(
          id: 'synthetic-sleep',
          occurredAtUtc: eight - 28800000,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          endUtc: eight,
          endUtcOffsetMin: 60,
        ),
      ];
      const oldWeight = [
        v3.WeightMeasurementsData(
          id: 'synthetic-weight',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Note',
          weightKg: 80.25,
        ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 3,
        newVersion: 4,
        createOld: v3.DatabaseAtV3.new,
        createNew: v4.DatabaseAtV4.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.waterIntakes, oldWater);
          batch.insertAll(oldDb.appSettings, oldSettings);
          batch.insertAll(oldDb.insulinEvents, oldInsulin);
          batch.insertAll(oldDb.exerciseSessions, oldExercise);
          batch.insertAll(oldDb.sleepRecords, oldSleep);
          batch.insertAll(oldDb.weightMeasurements, oldWeight);
        },
        validateItems: (newDb) async {
          Future<List<Map<String, dynamic>>> rows(
            TableInfo<Table, DataClass> table,
          ) async => [
            for (final row in await newDb.select(table).get()) row.toJson(),
          ];

          expect(await rows(newDb.waterIntakes), [
            for (final row in oldWater) row.toJson(),
          ]);
          expect(await rows(newDb.appSettings), [
            for (final row in oldSettings) row.toJson(),
          ]);
          expect(await rows(newDb.insulinEvents), [
            for (final row in oldInsulin) row.toJson(),
          ]);
          expect(await rows(newDb.exerciseSessions), [
            for (final row in oldExercise) row.toJson(),
          ]);
          expect(await rows(newDb.sleepRecords), [
            for (final row in oldSleep) row.toJson(),
          ]);
          expect(await rows(newDb.weightMeasurements), [
            for (final row in oldWeight) row.toJson(),
          ]);
          expect(await rows(newDb.supplementIntakes), isEmpty);
        },
      );
    });

    // The oldest database an iPhone can still hold: three versions behind.
    test('AC-25.7 from version 1 keeps every water entry and the '
        'settings', () async {
      const oldWater = [
        v1.WaterIntakesData(
          id: 'synthetic-water',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Glass',
          amountMl: 250,
        ),
      ];
      const oldSettings = [
        v1.AppSettingsData(
          id: 1,
          glucoseUnit: 'mmol_l',
          weightUnit: 'lb',
          waterUnit: 'fl_oz',
          disclaimerAccepted: 1,
          healthConnectAttempted: 1,
          notificationsRequested: 1,
        ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 1,
        newVersion: 4,
        createOld: v1.DatabaseAtV1.new,
        createNew: v4.DatabaseAtV4.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.waterIntakes, oldWater);
          batch.insertAll(oldDb.appSettings, oldSettings);
        },
        validateItems: (newDb) async {
          final water = await newDb.select(newDb.waterIntakes).get();
          expect(
            [for (final row in water) row.toJson()],
            [for (final row in oldWater) row.toJson()],
          );
          final settings = await newDb.select(newDb.appSettings).get();
          expect(
            [for (final row in settings) row.toJson()],
            [for (final row in oldSettings) row.toJson()],
          );
          expect(await newDb.select(newDb.supplementIntakes).get(), isEmpty);
        },
      );
    });

    test('AC-25.7 an upgraded database refuses the same supplement values as a '
        'new one, and is marked as version 4', () async {
      final schema = await verifier.schemaAt(3);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 4);
      const columns =
          'id, occurred_at_utc, utc_offset_min, time_zone, local_date, '
          'created_at_utc, updated_at_utc, source';
      const common = "'x', 0, 0, 'Europe/London', '2026-03-10', 0, 0, 'manual'";

      for (final insert in [
        // No name, a name and a unit that are too long, a negative amount.
        'INSERT INTO supplement_intakes ($columns) VALUES ($common)',
        'INSERT INTO supplement_intakes ($columns, name) '
            "VALUES ($common, '${'n' * 101}')",
        'INSERT INTO supplement_intakes ($columns, name, amount_unit) '
            "VALUES ($common, 'n', '${'u' * 21}')",
        'INSERT INTO supplement_intakes ($columns, name, amount) '
            "VALUES ($common, 'n', -0.5)",
      ]) {
        await expectLater(db.customStatement(insert), throwsA(anything));
      }
      final version = await db.customSelect('PRAGMA user_version').getSingle();

      expect(version.read<int>('user_version'), 4);
      await db.close();
    });

    test('AC-25.7 an upgrade from version 3 that fails part of the way changes '
        'nothing', () async {
      final schema = await verifier.schemaAt(3);
      schema.rawDatabase
        ..execute(
          'INSERT INTO water_intakes (id, occurred_at_utc, utc_offset_min, '
          'time_zone, local_date, created_at_utc, updated_at_utc, source, '
          "amount_ml) VALUES ('kept', 0, 0, 'Europe/London', '2026-03-10', 0, "
          "0, 'manual', 250)",
        )
        // In the way of the upgrade's last statement.
        ..execute(
          'CREATE INDEX supplement_intakes_local_date ON water_intakes '
          '(amount_ml)',
        );
      final db = AppDatabase(schema.newConnection());

      await expectLater(db.select(db.waterIntakes).get(), throwsA(anything));
      await db.close();

      final raw = schema.rawDatabase;
      expect(
        raw.select(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name = "
          "'supplement_intakes'",
        ),
        isEmpty,
      );
      expect(raw.select('PRAGMA user_version').single['user_version'], 3);
      expect(raw.select('SELECT id FROM water_intakes').single['id'], 'kept');
    });
  });

  group('the upgrade to version 5 (meals)', () {
    // 10 March 2026, 07:00 and 11:00 UTC.
    const eight = 1773126000000;
    const noon = 1773140400000;

    test('AC-25.7 from version 4 keeps every record of every type and the '
        'settings', () async {
      const oldWater = [
        v4.WaterIntakesData(
          id: 'synthetic-water',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Glass',
          amountMl: 250,
        ),
      ];
      // Not the default values, so that adding the defaults again would show.
      const oldSettings = [
        v4.AppSettingsData(
          id: 1,
          glucoseUnit: 'mmol_l',
          weightUnit: 'lb',
          waterUnit: 'fl_oz',
          disclaimerAccepted: 1,
          healthConnectAttempted: 1,
          notificationsRequested: 1,
        ),
      ];
      const oldInsulin = [
        v4.InsulinEventsData(
          id: 'synthetic-insulin',
          occurredAtUtc: noon,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: noon,
          updatedAtUtc: noon,
          source: 'manual',
          units: 4.5,
          insulinType: 'Test type A',
        ),
      ];
      const oldExercise = [
        v4.ExerciseSessionsData(
          id: 'synthetic-exercise',
          occurredAtUtc: noon,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: noon,
          updatedAtUtc: noon,
          source: 'manual',
          activityType: 'cardio',
          durationMin: 30,
        ),
      ];
      const oldSleep = [
        v4.SleepRecordsData(
          id: 'synthetic-sleep',
          occurredAtUtc: eight - 28800000,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          endUtc: eight,
          endUtcOffsetMin: 60,
        ),
      ];
      const oldWeight = [
        v4.WeightMeasurementsData(
          id: 'synthetic-weight',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          weightKg: 80.25,
        ),
      ];
      const oldSupplements = [
        v4.SupplementIntakesData(
          id: 'synthetic-supplement',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          name: 'Test supplement',
          amount: 1.5,
          amountUnit: 'capsule',
        ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 4,
        newVersion: 5,
        createOld: v4.DatabaseAtV4.new,
        createNew: v5.DatabaseAtV5.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.waterIntakes, oldWater);
          batch.insertAll(oldDb.appSettings, oldSettings);
          batch.insertAll(oldDb.insulinEvents, oldInsulin);
          batch.insertAll(oldDb.exerciseSessions, oldExercise);
          batch.insertAll(oldDb.sleepRecords, oldSleep);
          batch.insertAll(oldDb.weightMeasurements, oldWeight);
          batch.insertAll(oldDb.supplementIntakes, oldSupplements);
        },
        validateItems: (newDb) async {
          Future<List<Map<String, dynamic>>> rows(
            TableInfo<Table, DataClass> table,
          ) async => [
            for (final row in await newDb.select(table).get()) row.toJson(),
          ];

          expect(await rows(newDb.waterIntakes), [
            for (final row in oldWater) row.toJson(),
          ]);
          expect(await rows(newDb.appSettings), [
            for (final row in oldSettings) row.toJson(),
          ]);
          expect(await rows(newDb.insulinEvents), [
            for (final row in oldInsulin) row.toJson(),
          ]);
          expect(await rows(newDb.exerciseSessions), [
            for (final row in oldExercise) row.toJson(),
          ]);
          expect(await rows(newDb.sleepRecords), [
            for (final row in oldSleep) row.toJson(),
          ]);
          expect(await rows(newDb.weightMeasurements), [
            for (final row in oldWeight) row.toJson(),
          ]);
          expect(await rows(newDb.supplementIntakes), [
            for (final row in oldSupplements) row.toJson(),
          ]);
          expect(await rows(newDb.meals), isEmpty);
          expect(await rows(newDb.mealItems), isEmpty);
        },
      );
    });

    // The oldest database an iPhone can still hold: four versions behind.
    test('AC-25.7 from version 1 keeps every water entry and the '
        'settings', () async {
      const oldWater = [
        v1.WaterIntakesData(
          id: 'synthetic-water',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Glass',
          amountMl: 250,
        ),
      ];
      const oldSettings = [
        v1.AppSettingsData(
          id: 1,
          glucoseUnit: 'mmol_l',
          weightUnit: 'lb',
          waterUnit: 'fl_oz',
          disclaimerAccepted: 1,
          healthConnectAttempted: 1,
          notificationsRequested: 1,
        ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 1,
        newVersion: 5,
        createOld: v1.DatabaseAtV1.new,
        createNew: v5.DatabaseAtV5.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.waterIntakes, oldWater);
          batch.insertAll(oldDb.appSettings, oldSettings);
        },
        validateItems: (newDb) async {
          final water = await newDb.select(newDb.waterIntakes).get();
          expect(
            [for (final row in water) row.toJson()],
            [for (final row in oldWater) row.toJson()],
          );
          final settings = await newDb.select(newDb.appSettings).get();
          expect(
            [for (final row in settings) row.toJson()],
            [for (final row in oldSettings) row.toJson()],
          );
          expect(await newDb.select(newDb.meals).get(), isEmpty);
        },
      );
    });

    test('AC-25.7 an upgraded database refuses the same meal values as a new '
        'one, deletes a meal\'s items with it, and is marked as version '
        '5', () async {
      final schema = await verifier.schemaAt(4);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 5);
      const columns =
          'id, occurred_at_utc, utc_offset_min, time_zone, local_date, '
          'created_at_utc, updated_at_utc, source';
      const common = "'x', 0, 0, 'Europe/London', '2026-03-10', 0, 0, 'manual'";
      const item = 'id, meal_id, position, name, quantity, quantity_unit';
      await db.customStatement('INSERT INTO meals ($columns) VALUES ($common)');
      await db.customStatement(
        "INSERT INTO meal_items ($item) VALUES ('i', 'x', 0, 'n', 1, 'g')",
      );

      for (final insert in [
        // An unknown meal type and a name that is too long.
        'INSERT INTO meals ($columns, meal_type) '
            "VALUES (${common.replaceFirst("'x'", "'y'")}, 'brunch')",
        'INSERT INTO meals ($columns, name) '
            "VALUES (${common.replaceFirst("'x'", "'z'")}, '${'n' * 101}')",
        // An item of no meal, one without a quantity and too much energy.
        "INSERT INTO meal_items ($item) VALUES ('a', 'no', 0, 'n', 1, 'g')",
        "INSERT INTO meal_items ($item) VALUES ('b', 'x', 0, 'n', 0, 'g')",
        'INSERT INTO meal_items ($item, kcal) '
            "VALUES ('c', 'x', 0, 'n', 1, 'g', 5000.5)",
        'INSERT INTO meal_items ($item, folate_ug) '
            "VALUES ('d', 'x', 0, 'n', 1, 'g', -1)",
      ]) {
        await expectLater(db.customStatement(insert), throwsA(anything));
      }
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), 5);

      await db.customStatement('DELETE FROM meals');
      expect(await db.select(db.mealItems).get(), isEmpty);
      await db.close();
    });

    test('AC-25.7 an upgrade from version 4 that fails part of the way changes '
        'nothing', () async {
      final schema = await verifier.schemaAt(4);
      schema.rawDatabase
        ..execute(
          'INSERT INTO water_intakes (id, occurred_at_utc, utc_offset_min, '
          'time_zone, local_date, created_at_utc, updated_at_utc, source, '
          "amount_ml) VALUES ('kept', 0, 0, 'Europe/London', '2026-03-10', 0, "
          "0, 'manual', 250)",
        )
        // In the way of the upgrade's last statement.
        ..execute(
          'CREATE INDEX meal_items_meal_id ON water_intakes (amount_ml)',
        );
      final db = AppDatabase(schema.newConnection());

      await expectLater(db.select(db.waterIntakes).get(), throwsA(anything));
      await db.close();

      final raw = schema.rawDatabase;
      expect(
        raw.select(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN "
          "('meals', 'meal_items')",
        ),
        isEmpty,
      );
      expect(raw.select('PRAGMA user_version').single['user_version'], 4);
      expect(raw.select('SELECT id FROM water_intakes').single['id'], 'kept');
    });
  });

  group('the upgrade to version 6 (saved meals)', () {
    // 10 March 2026, 07:00 UTC.
    const eight = 1773126000000;

    test(
      'AC-25.7 from version 5 keeps every record and the settings',
      () async {
        const oldWater = [
          v5.WaterIntakesData(
            id: 'synthetic-water',
            occurredAtUtc: eight,
            utcOffsetMin: 60,
            timeZone: 'Europe/Bratislava',
            localDate: '2026-03-10',
            createdAtUtc: eight,
            updatedAtUtc: eight,
            source: 'manual',
            notes: 'Glass',
            amountMl: 250,
          ),
        ];
        // Not the default values, so that adding the defaults again would show.
        const oldSettings = [
          v5.AppSettingsData(
            id: 1,
            glucoseUnit: 'mmol_l',
            weightUnit: 'lb',
            waterUnit: 'fl_oz',
            disclaimerAccepted: 1,
            healthConnectAttempted: 1,
            notificationsRequested: 1,
          ),
        ];
        const oldMeals = [
          v5.MealsData(
            id: 'synthetic-meal',
            occurredAtUtc: eight,
            utcOffsetMin: 60,
            timeZone: 'Europe/Bratislava',
            localDate: '2026-03-10',
            createdAtUtc: eight,
            updatedAtUtc: eight,
            source: 'manual',
            mealType: 'lunch',
            name: 'Test meal',
          ),
        ];
        const oldItems = [
          v5.MealItemsData(
            id: 'synthetic-item',
            mealId: 'synthetic-meal',
            position: 0,
            name: 'Test food',
            quantity: 150,
            quantityUnit: 'g',
            kcal: 200,
            folateUg: 1.5,
          ),
        ];

        await verifier.testWithDataIntegrity(
          oldVersion: 5,
          newVersion: 6,
          createOld: v5.DatabaseAtV5.new,
          createNew: v6.DatabaseAtV6.new,
          openTestedDatabase: AppDatabase.new,
          createItems: (batch, oldDb) {
            batch.insertAll(oldDb.waterIntakes, oldWater);
            batch.insertAll(oldDb.appSettings, oldSettings);
            batch.insertAll(oldDb.meals, oldMeals);
            batch.insertAll(oldDb.mealItems, oldItems);
          },
          validateItems: (newDb) async {
            Future<List<Map<String, dynamic>>> rows(
              TableInfo<Table, DataClass> table,
            ) async => [
              for (final row in await newDb.select(table).get()) row.toJson(),
            ];

            expect(await rows(newDb.waterIntakes), [
              for (final row in oldWater) row.toJson(),
            ]);
            expect(await rows(newDb.appSettings), [
              for (final row in oldSettings) row.toJson(),
            ]);
            expect(await rows(newDb.meals), [
              for (final row in oldMeals) row.toJson(),
            ]);
            expect(await rows(newDb.mealItems), [
              for (final row in oldItems) row.toJson(),
            ]);
            expect(await rows(newDb.savedMeals), isEmpty);
            expect(await rows(newDb.savedMealItems), isEmpty);
          },
        );
      },
    );

    // The oldest database an iPhone can still hold: five versions behind.
    test('AC-25.7 from version 1 keeps every water entry and the '
        'settings', () async {
      const oldWater = [
        v1.WaterIntakesData(
          id: 'synthetic-water',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Glass',
          amountMl: 250,
        ),
      ];
      const oldSettings = [
        v1.AppSettingsData(
          id: 1,
          glucoseUnit: 'mmol_l',
          weightUnit: 'lb',
          waterUnit: 'fl_oz',
          disclaimerAccepted: 1,
          healthConnectAttempted: 1,
          notificationsRequested: 1,
        ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 1,
        newVersion: 6,
        createOld: v1.DatabaseAtV1.new,
        createNew: v6.DatabaseAtV6.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.waterIntakes, oldWater);
          batch.insertAll(oldDb.appSettings, oldSettings);
        },
        validateItems: (newDb) async {
          final water = await newDb.select(newDb.waterIntakes).get();
          expect(
            [for (final row in water) row.toJson()],
            [for (final row in oldWater) row.toJson()],
          );
          final settings = await newDb.select(newDb.appSettings).get();
          expect(
            [for (final row in settings) row.toJson()],
            [for (final row in oldSettings) row.toJson()],
          );
          expect(await newDb.select(newDb.savedMeals).get(), isEmpty);
        },
      );
    });

    test('AC-25.7 an upgraded database refuses the same saved meal values as a '
        'new one, deletes a saved meal\'s items with it, and is marked as '
        'version 6', () async {
      final schema = await verifier.schemaAt(5);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 6);
      const columns = 'id, name, created_at_utc, updated_at_utc';
      const item = 'id, saved_meal_id, position, name, quantity, quantity_unit';
      await db.customStatement(
        "INSERT INTO saved_meals ($columns) VALUES ('x', 'n', 0, 0)",
      );
      await db.customStatement(
        "INSERT INTO saved_meal_items ($item) VALUES ('i', 'x', 0, 'n', 1, 'g')",
      );

      for (final insert in [
        // A name that is too long.
        'INSERT INTO saved_meals ($columns) '
            "VALUES ('y', '${'n' * 101}', 0, 0)",
        // An item of no saved meal, one without a quantity and too much energy.
        "INSERT INTO saved_meal_items ($item) "
            "VALUES ('a', 'no', 0, 'n', 1, 'g')",
        "INSERT INTO saved_meal_items ($item) "
            "VALUES ('b', 'x', 0, 'n', 0, 'g')",
        'INSERT INTO saved_meal_items ($item, kcal) '
            "VALUES ('c', 'x', 0, 'n', 1, 'g', 5000.5)",
        'INSERT INTO saved_meal_items ($item, folate_ug) '
            "VALUES ('d', 'x', 0, 'n', 1, 'g', -1)",
      ]) {
        await expectLater(db.customStatement(insert), throwsA(anything));
      }
      final version = await db.customSelect('PRAGMA user_version').getSingle();
      expect(version.read<int>('user_version'), 6);

      await db.customStatement('DELETE FROM saved_meals');
      expect(await db.select(db.savedMealItems).get(), isEmpty);
      await db.close();
    });

    test('AC-25.7 an upgrade from version 5 that fails part of the way changes '
        'nothing', () async {
      final schema = await verifier.schemaAt(5);
      schema.rawDatabase
        ..execute(
          'INSERT INTO water_intakes (id, occurred_at_utc, utc_offset_min, '
          'time_zone, local_date, created_at_utc, updated_at_utc, source, '
          "amount_ml) VALUES ('kept', 0, 0, 'Europe/London', '2026-03-10', 0, "
          "0, 'manual', 250)",
        )
        // In the way of the upgrade's last statement.
        ..execute(
          'CREATE INDEX saved_meal_items_saved_meal_id '
          'ON water_intakes (amount_ml)',
        );
      final db = AppDatabase(schema.newConnection());

      await expectLater(db.select(db.waterIntakes).get(), throwsA(anything));
      await db.close();

      final raw = schema.rawDatabase;
      expect(
        raw.select(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN "
          "('saved_meals', 'saved_meal_items')",
        ),
        isEmpty,
      );
      expect(raw.select('PRAGMA user_version').single['user_version'], 5);
      expect(raw.select('SELECT id FROM water_intakes').single['id'], 'kept');
    });
  });

  group('the upgrade to version 7 (targets)', () {
    // 10 March 2026, 07:00 UTC.
    const eight = 1773126000000;

    test('AC-25.7 from version 6 keeps every record, saved meal and the '
        'settings', () async {
      const oldWater = [
        v6.WaterIntakesData(
          id: 'synthetic-water',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Glass',
          amountMl: 250,
        ),
      ];
      // Not the default values, so that adding the defaults again would show.
      const oldSettings = [
        v6.AppSettingsData(
          id: 1,
          glucoseUnit: 'mmol_l',
          weightUnit: 'lb',
          waterUnit: 'fl_oz',
          disclaimerAccepted: 1,
          healthConnectAttempted: 1,
          notificationsRequested: 1,
        ),
      ];
      const oldMeals = [
        v6.MealsData(
          id: 'synthetic-meal',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          mealType: 'lunch',
          name: 'Test meal',
        ),
      ];
      const oldItems = [
        v6.MealItemsData(
          id: 'synthetic-item',
          mealId: 'synthetic-meal',
          position: 0,
          name: 'Test food',
          quantity: 150,
          quantityUnit: 'g',
          kcal: 200,
        ),
      ];
      const oldSavedMeals = [
        v6.SavedMealsData(
          id: 'synthetic-saved-meal',
          name: 'Test saved meal',
          createdAtUtc: eight,
          updatedAtUtc: eight,
        ),
      ];
      const oldSavedItems = [
        v6.SavedMealItemsData(
          id: 'synthetic-saved-item',
          savedMealId: 'synthetic-saved-meal',
          position: 0,
          name: 'Test food',
          quantity: 1,
          quantityUnit: 'piece',
          folateUg: 1.5,
        ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 6,
        newVersion: 7,
        createOld: v6.DatabaseAtV6.new,
        createNew: v7.DatabaseAtV7.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.waterIntakes, oldWater);
          batch.insertAll(oldDb.appSettings, oldSettings);
          batch.insertAll(oldDb.meals, oldMeals);
          batch.insertAll(oldDb.mealItems, oldItems);
          batch.insertAll(oldDb.savedMeals, oldSavedMeals);
          batch.insertAll(oldDb.savedMealItems, oldSavedItems);
        },
        validateItems: (newDb) async {
          Future<List<Map<String, dynamic>>> rows(
            TableInfo<Table, DataClass> table,
          ) async => [
            for (final row in await newDb.select(table).get()) row.toJson(),
          ];

          expect(await rows(newDb.waterIntakes), [
            for (final row in oldWater) row.toJson(),
          ]);
          expect(await rows(newDb.appSettings), [
            for (final row in oldSettings) row.toJson(),
          ]);
          expect(await rows(newDb.meals), [
            for (final row in oldMeals) row.toJson(),
          ]);
          expect(await rows(newDb.mealItems), [
            for (final row in oldItems) row.toJson(),
          ]);
          expect(await rows(newDb.savedMeals), [
            for (final row in oldSavedMeals) row.toJson(),
          ]);
          expect(await rows(newDb.savedMealItems), [
            for (final row in oldSavedItems) row.toJson(),
          ]);
          // No target is made up for the user (AC-12.2).
          expect(await rows(newDb.nutritionTargets), isEmpty);
          expect(await rows(newDb.waterTargets), isEmpty);
        },
      );
    });

    // The oldest database an iPhone can still hold: six versions behind.
    test('AC-25.7 from version 1 keeps every water entry and the '
        'settings', () async {
      const oldWater = [
        v1.WaterIntakesData(
          id: 'synthetic-water',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Glass',
          amountMl: 250,
        ),
      ];
      const oldSettings = [
        v1.AppSettingsData(
          id: 1,
          glucoseUnit: 'mmol_l',
          weightUnit: 'lb',
          waterUnit: 'fl_oz',
          disclaimerAccepted: 1,
          healthConnectAttempted: 1,
          notificationsRequested: 1,
        ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 1,
        newVersion: 7,
        createOld: v1.DatabaseAtV1.new,
        createNew: v7.DatabaseAtV7.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.waterIntakes, oldWater);
          batch.insertAll(oldDb.appSettings, oldSettings);
        },
        validateItems: (newDb) async {
          final water = await newDb.select(newDb.waterIntakes).get();
          expect(
            [for (final row in water) row.toJson()],
            [for (final row in oldWater) row.toJson()],
          );
          final settings = await newDb.select(newDb.appSettings).get();
          expect(
            [for (final row in settings) row.toJson()],
            [for (final row in oldSettings) row.toJson()],
          );
          expect(await newDb.select(newDb.nutritionTargets).get(), isEmpty);
        },
      );
    });

    test('AC-25.7 an upgraded database refuses the same target values as a new '
        'one, and is marked as version 7', () async {
      final schema = await verifier.schemaAt(6);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 7);
      const nutrition =
          'INSERT INTO nutrition_targets (id, measure, daily_amount, '
          'effective_from, updated_at_utc) VALUES';
      const water =
          'INSERT INTO water_targets (id, daily_amount_ml, effective_from, '
          'updated_at_utc) VALUES';
      await db.customStatement("$nutrition ('a', 'kcal', 1, '2026-03-10', 0)");
      await db.customStatement("$water ('a', 1, '2026-03-10', 0)");

      for (final insert in [
        // An unknown measure, no amount above 0 and a second one for the day.
        "$nutrition ('b', 'alcohol_g', 1, '2026-03-10', 0)",
        "$nutrition ('c', 'fat_g', 0, '2026-03-10', 0)",
        "$nutrition ('d', 'kcal', 2, '2026-03-10', 0)",
        "$water ('b', 0, '2026-03-11', 0)",
        "$water ('c', 2, '2026-03-10', 0)",
      ]) {
        await expectLater(db.customStatement(insert), throwsA(anything));
      }
      final version = await db.customSelect('PRAGMA user_version').getSingle();

      expect(version.read<int>('user_version'), 7);
      await db.close();
    });

    test('AC-25.7 an upgrade from version 6 that fails part of the way changes '
        'nothing', () async {
      final schema = await verifier.schemaAt(6);
      schema.rawDatabase
        ..execute(
          'INSERT INTO water_intakes (id, occurred_at_utc, utc_offset_min, '
          'time_zone, local_date, created_at_utc, updated_at_utc, source, '
          "amount_ml) VALUES ('kept', 0, 0, 'Europe/London', '2026-03-10', 0, "
          "0, 'manual', 250)",
        )
        // In the way of the upgrade's last statement.
        ..execute('CREATE INDEX water_targets ON water_intakes (amount_ml)');
      final db = AppDatabase(schema.newConnection());

      await expectLater(db.select(db.waterIntakes).get(), throwsA(anything));
      await db.close();

      final raw = schema.rawDatabase;
      expect(
        raw.select(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN "
          "('nutrition_targets', 'water_targets')",
        ),
        isEmpty,
      );
      expect(raw.select('PRAGMA user_version').single['user_version'], 6);
      expect(raw.select('SELECT id FROM water_intakes').single['id'], 'kept');
    });
  });

  group('the upgrade to version 8 (glucose)', () {
    // 10 March 2026, 07:00 UTC.
    const eight = 1773126000000;

    /// The two new tables are there, with no reading and the one empty row.
    Future<void> expectNoGlucoseYet(AppDatabase database) async {
      expect(await database.select(database.glucoseReadings).get(), isEmpty);
      expect(
        [
          for (final row
              in await database.select(database.glucoseSyncState).get())
            row.toJson(),
        ],
        [const GlucoseSyncStateRow(id: 1).toJson()],
      );
    }

    test('AC-25.7 from version 7 keeps every record, target and the '
        'settings', () async {
      const oldWater = [
        v7.WaterIntakesData(
          id: 'synthetic-water',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Glass',
          amountMl: 250,
        ),
      ];
      // Not the default values, so that adding the defaults again would show.
      const oldSettings = [
        v7.AppSettingsData(
          id: 1,
          glucoseUnit: 'mmol_l',
          weightUnit: 'lb',
          waterUnit: 'fl_oz',
          disclaimerAccepted: 1,
          healthConnectAttempted: 1,
          notificationsRequested: 1,
        ),
      ];
      const oldMeals = [
        v7.MealsData(
          id: 'synthetic-meal',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          mealType: 'lunch',
          name: 'Test meal',
        ),
      ];
      const oldItems = [
        v7.MealItemsData(
          id: 'synthetic-item',
          mealId: 'synthetic-meal',
          position: 0,
          name: 'Test food',
          quantity: 150,
          quantityUnit: 'g',
          kcal: 200,
        ),
      ];
      const oldTargets = [
        v7.NutritionTargetsData(
          id: 'synthetic-target',
          measure: 'kcal',
          dailyAmount: 2000,
          effectiveFrom: '2026-03-01',
          updatedAtUtc: eight,
        ),
      ];
      const oldWaterTargets = [
        v7.WaterTargetsData(
          id: 'synthetic-water-target',
          dailyAmountMl: 2000,
          effectiveFrom: '2026-03-01',
          updatedAtUtc: eight,
        ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 7,
        newVersion: 8,
        createOld: v7.DatabaseAtV7.new,
        createNew: v8.DatabaseAtV8.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.waterIntakes, oldWater);
          batch.insertAll(oldDb.appSettings, oldSettings);
          batch.insertAll(oldDb.meals, oldMeals);
          batch.insertAll(oldDb.mealItems, oldItems);
          batch.insertAll(oldDb.nutritionTargets, oldTargets);
          batch.insertAll(oldDb.waterTargets, oldWaterTargets);
        },
        validateItems: (newDb) async {
          Future<List<Map<String, dynamic>>> rows(
            TableInfo<Table, DataClass> table,
          ) async => [
            for (final row in await newDb.select(table).get()) row.toJson(),
          ];

          expect(await rows(newDb.waterIntakes), [
            for (final row in oldWater) row.toJson(),
          ]);
          expect(await rows(newDb.appSettings), [
            for (final row in oldSettings) row.toJson(),
          ]);
          expect(await rows(newDb.meals), [
            for (final row in oldMeals) row.toJson(),
          ]);
          expect(await rows(newDb.mealItems), [
            for (final row in oldItems) row.toJson(),
          ]);
          expect(await rows(newDb.nutritionTargets), [
            for (final row in oldTargets) row.toJson(),
          ]);
          expect(await rows(newDb.waterTargets), [
            for (final row in oldWaterTargets) row.toJson(),
          ]);
          expect(await rows(newDb.glucoseReadings), isEmpty);
          expect(
            await newDb.select(newDb.glucoseSyncState).get(),
            hasLength(1),
          );
        },
      );
    });

    // The oldest database an iPhone can still hold: seven versions behind.
    test('AC-25.7 from version 1 keeps every water entry and the '
        'settings', () async {
      final schema = await verifier.schemaAt(1);
      schema.rawDatabase
        ..execute(
          'INSERT INTO water_intakes (id, occurred_at_utc, utc_offset_min, '
          'time_zone, local_date, created_at_utc, updated_at_utc, source, '
          "amount_ml) VALUES ('kept', 0, 0, 'Europe/London', '2026-03-10', 0, "
          "0, 'manual', 250)",
        )
        ..execute(
          "INSERT INTO app_settings (id, water_unit) VALUES (1, 'fl_oz')",
        );
      final db = AppDatabase(schema.newConnection());

      await verifier.migrateAndValidate(db, 8);

      final water = await db.select(db.waterIntakes).getSingle();
      expect((water.id, water.amountMl), ('kept', 250));
      final settings = await db.select(db.appSettings).getSingle();
      expect(settings.waterUnit, 'fl_oz');
      await expectNoGlucoseYet(db);
      await db.close();
    });

    test('AC-25.7 an upgraded database refuses the same glucose values as a '
        'new one, and is marked as version 8', () async {
      final schema = await verifier.schemaAt(7);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 8);
      const reading =
          'INSERT INTO glucose_readings (id, healthkit_uuid, occurred_at_utc, '
          'utc_offset_min, time_zone, local_date, value_mg_dl, source_name, '
          'source, imported_at_utc) VALUES';
      const rest = "0, 0, 'Europe/London', '2026-03-10', 100, 'n'";
      await db.customStatement("$reading ('a', 'u', $rest, 'apple_health', 0)");

      for (final insert in [
        // The same identifier again, and a reading typed in by hand.
        "$reading ('b', 'u', $rest, 'apple_health', 0)",
        "$reading ('c', 'v', $rest, 'manual', 0)",
        // A second status row.
        'INSERT INTO glucose_sync_state (id) VALUES (2)',
      ]) {
        await expectLater(db.customStatement(insert), throwsA(anything));
      }
      final version = await db.customSelect('PRAGMA user_version').getSingle();

      expect(version.read<int>('user_version'), 8);
      await db.close();
    });

    test('AC-25.7 an upgrade from version 7 that fails part of the way changes '
        'nothing', () async {
      final schema = await verifier.schemaAt(7);
      schema.rawDatabase
        ..execute(
          'INSERT INTO water_intakes (id, occurred_at_utc, utc_offset_min, '
          'time_zone, local_date, created_at_utc, updated_at_utc, source, '
          "amount_ml) VALUES ('kept', 0, 0, 'Europe/London', '2026-03-10', 0, "
          "0, 'manual', 250)",
        )
        // In the way of the upgrade's index, after both tables were made.
        ..execute(
          'CREATE INDEX glucose_readings_local_date ON water_intakes '
          '(amount_ml)',
        );
      final db = AppDatabase(schema.newConnection());

      await expectLater(db.select(db.waterIntakes).get(), throwsA(anything));
      await db.close();

      final raw = schema.rawDatabase;
      expect(
        raw.select(
          "SELECT name FROM sqlite_master WHERE type = 'table' AND name IN "
          "('glucose_readings', 'glucose_sync_state')",
        ),
        isEmpty,
      );
      expect(raw.select('PRAGMA user_version').single['user_version'], 7);
      expect(raw.select('SELECT id FROM water_intakes').single['id'], 'kept');
    });
  });

  group('the upgrade to version 9 (reminders)', () {
    // 10 March 2026, 07:00 UTC.
    const eight = 1773126000000;

    test('AC-25.7 from version 8 keeps every record, glucose reading and the '
        'settings, and starts with no reminder settings', () async {
      const oldWater = [
        v8.WaterIntakesData(
          id: 'synthetic-water',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Glass',
          amountMl: 250,
        ),
      ];
      // Not the default values, so that adding the defaults again would show.
      const oldSettings = [
        v8.AppSettingsData(
          id: 1,
          glucoseUnit: 'mmol_l',
          weightUnit: 'lb',
          waterUnit: 'fl_oz',
          disclaimerAccepted: 1,
          healthConnectAttempted: 1,
          notificationsRequested: 1,
        ),
      ];
      const oldReadings = [
        v8.GlucoseReadingsData(
          id: 'synthetic-reading',
          healthkitUuid: 'synthetic-uuid',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          valueMgDl: 100,
          sourceName: 'Dexcom G6',
          source: 'apple_health',
          importedAtUtc: eight,
        ),
      ];
      const oldStatus = [
        v8.GlucoseSyncStateData(
          id: 1,
          lastAttemptAtUtc: eight,
          lastSuccessAtUtc: eight,
          newestReadingAtUtc: eight,
          lastError: 'synthetic error',
        ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 8,
        newVersion: 9,
        createOld: v8.DatabaseAtV8.new,
        createNew: v9.DatabaseAtV9.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.waterIntakes, oldWater);
          batch.insertAll(oldDb.appSettings, oldSettings);
          batch.insertAll(oldDb.glucoseReadings, oldReadings);
          batch.insertAll(oldDb.glucoseSyncState, oldStatus);
        },
        validateItems: (newDb) async {
          Future<List<Map<String, dynamic>>> rows(
            TableInfo<Table, DataClass> table,
          ) async => [
            for (final row in await newDb.select(table).get()) row.toJson(),
          ];

          expect(await rows(newDb.waterIntakes), [
            for (final row in oldWater) row.toJson(),
          ]);
          expect(await rows(newDb.appSettings), [
            for (final row in oldSettings) row.toJson(),
          ]);
          expect(await rows(newDb.glucoseReadings), [
            for (final row in oldReadings) row.toJson(),
          ]);
          expect(await rows(newDb.glucoseSyncState), [
            for (final row in oldStatus) row.toJson(),
          ]);
          expect(await rows(newDb.reminderSettings), isEmpty);
        },
      );
    });

    // The oldest database an iPhone can still hold: eight versions behind.
    test('AC-25.7 from version 1 keeps every water entry and the '
        'settings', () async {
      final schema = await verifier.schemaAt(1);
      schema.rawDatabase
        ..execute(
          'INSERT INTO water_intakes (id, occurred_at_utc, utc_offset_min, '
          'time_zone, local_date, created_at_utc, updated_at_utc, source, '
          "amount_ml) VALUES ('kept', 0, 0, 'Europe/London', '2026-03-10', 0, "
          "0, 'manual', 250)",
        )
        ..execute(
          "INSERT INTO app_settings (id, water_unit) VALUES (1, 'fl_oz')",
        );
      final db = AppDatabase(schema.newConnection());

      await verifier.migrateAndValidate(db, 9);

      final water = await db.select(db.waterIntakes).getSingle();
      expect((water.id, water.amountMl), ('kept', 250));
      final settings = await db.select(db.appSettings).getSingle();
      expect(settings.waterUnit, 'fl_oz');
      expect(await db.select(db.reminderSettings).get(), isEmpty);
      await db.close();
    });

    test('AC-25.7 an upgraded database refuses the same reminder values as a '
        'new one, and is marked as version 9', () async {
      final schema = await verifier.schemaAt(8);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 9);
      const insert =
          'INSERT INTO reminder_settings (kind, enabled, interval_min, '
          'active_from, active_to, fixed_times, updated_at_utc) VALUES';
      for (final refused in [
        // An unknown kind.
        "$insert ('sleep', 0, NULL, NULL, NULL, NULL, 0)",
        // An interval that is not offered.
        "$insert ('water', 0, 45, NULL, NULL, NULL, 0)",
        // A start that is not before the end, and a time that is not HH:MM.
        "$insert ('water', 0, NULL, '20:00', '08:00', NULL, 0)",
        "$insert ('water', 0, NULL, '8:00', '20:00', NULL, 0)",
        // Meal times on a water row, and an interval on a meal row.
        "$insert ('water', 0, NULL, NULL, NULL, '[\"08:00\"]', 0)",
        "$insert ('meal', 0, 60, NULL, NULL, NULL, 0)",
      ]) {
        await expectLater(db.customStatement(refused), throwsA(anything));
      }
      await db.customStatement(
        "$insert ('water', 1, 120, '08:00', '20:00', NULL, 0)",
      );
      // A second row of the same kind.
      await expectLater(
        db.customStatement("$insert ('water', 0, NULL, NULL, NULL, NULL, 0)"),
        throwsA(anything),
      );
      final version = await db.customSelect('PRAGMA user_version').getSingle();

      expect(version.read<int>('user_version'), 9);
      expect(await db.select(db.reminderSettings).get(), hasLength(1));
      await db.close();
    });
  });

  group('the upgrade to version 10 (saved supplements)', () {
    // 10 March 2026, 07:00 UTC.
    const eight = 1773126000000;

    /// The seven names of the starter list, by name.
    const starterNames = [
      'Ashwagandha 500 mg (GymBeam)',
      'Creatine',
      'Magnesium bisglycinate (GymBeam)',
      "Men's Essentials (GymBeam)",
      'Omega 3 (GymBeam)',
      'Vitality Complex (GymBeam)',
      'Vitamin D3 Plus 5600 IU (My Power Way)',
    ];

    // Read with plain SQL: the tested database is at version 10, which has
    // fewer columns than the tables of the newest version.
    Future<List<String>> savedNames(AppDatabase database) async => [
      for (final row
          in await database
              .customSelect('SELECT name FROM saved_supplements')
              .get())
        row.read<String>('name'),
    ]..sort();

    test('AC-25.7 AC-21.4 from version 9 keeps every record and the settings, '
        'and adds the starter list', () async {
      const oldWater = [
        v9.WaterIntakesData(
          id: 'synthetic-water',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Glass',
          amountMl: 250,
        ),
      ];
      // Not the default values, so that adding the defaults again would show.
      const oldSettings = [
        v9.AppSettingsData(
          id: 1,
          glucoseUnit: 'mmol_l',
          weightUnit: 'lb',
          waterUnit: 'fl_oz',
          disclaimerAccepted: 1,
          healthConnectAttempted: 1,
          notificationsRequested: 1,
        ),
      ];
      const oldSupplements = [
        v9.SupplementIntakesData(
          id: 'synthetic-supplement',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          name: 'Test supplement',
          amount: 2,
          amountUnit: 'tablet',
        ),
      ];
      const oldReminders = [
        v9.ReminderSettingsData(
          kind: 'water',
          enabled: 1,
          intervalMin: 120,
          activeFrom: '08:00',
          activeTo: '20:00',
          updatedAtUtc: eight,
        ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 9,
        newVersion: 10,
        createOld: v9.DatabaseAtV9.new,
        createNew: v10.DatabaseAtV10.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.waterIntakes, oldWater);
          batch.insertAll(oldDb.appSettings, oldSettings);
          batch.insertAll(oldDb.supplementIntakes, oldSupplements);
          batch.insertAll(oldDb.reminderSettings, oldReminders);
        },
        validateItems: (newDb) async {
          Future<List<Map<String, dynamic>>> rows(
            TableInfo<Table, DataClass> table,
          ) async => [
            for (final row in await newDb.select(table).get()) row.toJson(),
          ];

          expect(await rows(newDb.waterIntakes), [
            for (final row in oldWater) row.toJson(),
          ]);
          expect(await rows(newDb.appSettings), [
            for (final row in oldSettings) row.toJson(),
          ]);
          expect(await rows(newDb.supplementIntakes), [
            for (final row in oldSupplements) row.toJson(),
          ]);
          expect(await rows(newDb.reminderSettings), [
            for (final row in oldReminders) row.toJson(),
          ]);
          expect(
            [
              for (final row
                  in await newDb.select(newDb.savedSupplements).get())
                row.name,
            ]..sort(),
            starterNames,
          );
        },
      );
    });

    // The oldest database an iPhone can still hold: nine versions behind.
    test('AC-25.7 AC-21.4 from version 1 keeps every water entry and the '
        'settings, and adds the starter list', () async {
      final schema = await verifier.schemaAt(1);
      schema.rawDatabase
        ..execute(
          'INSERT INTO water_intakes (id, occurred_at_utc, utc_offset_min, '
          'time_zone, local_date, created_at_utc, updated_at_utc, source, '
          "amount_ml) VALUES ('kept', 0, 0, 'Europe/London', '2026-03-10', 0, "
          "0, 'manual', 250)",
        )
        ..execute(
          "INSERT INTO app_settings (id, water_unit) VALUES (1, 'fl_oz')",
        );
      final db = AppDatabase(schema.newConnection());

      await verifier.migrateAndValidate(db, 10);

      final water = await db.select(db.waterIntakes).getSingle();
      expect((water.id, water.amountMl), ('kept', 250));
      final settings = await db.select(db.appSettings).getSingle();
      expect(settings.waterUnit, 'fl_oz');
      expect(await savedNames(db), starterNames);
      await db.close();
    });

    test('AC-25.7 AC-21.4 the starter list of an upgraded database is the same '
        'as that of a new one, apart from the identifiers and times', () async {
      final schema = await verifier.schemaAt(9);
      final upgraded = AppDatabase(schema.newConnection());
      // All the way to the newest version, the one a new database has.
      await verifier.migrateAndValidate(upgraded, 12);
      final created = AppDatabase(NativeDatabase.memory());

      Future<List<List<Object?>>> contents(AppDatabase database) async => [
        for (final row in await (database.select(
          database.savedSupplements,
        )..orderBy([(row) => OrderingTerm.asc(row.name)])).get())
          [
            for (final entry in row.toJson().entries)
              if (!const {
                'id',
                'createdAtUtc',
                'updatedAtUtc',
              }.contains(entry.key))
                entry.value,
          ],
      ];

      expect(await contents(upgraded), await contents(created));
      expect(await contents(created), hasLength(7));
      await upgraded.close();
      await created.close();
    });

    test('AC-25.7 an upgraded database refuses the same saved supplement '
        'values as a new one, and is marked as version 10', () async {
      final schema = await verifier.schemaAt(9);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 10);
      const insert =
          'INSERT INTO saved_supplements (id, name, default_amount, '
          'default_unit, magnesium_mg, created_at_utc, updated_at_utc) VALUES';

      for (final refused in [
        // A name that is too long, a negative amount, a unit that is too long
        // and a negative micronutrient.
        "$insert ('a', '${'n' * 101}', NULL, NULL, NULL, 0, 0)",
        "$insert ('b', 'n', -1, NULL, NULL, 0, 0)",
        "$insert ('c', 'n', NULL, '${'u' * 21}', NULL, 0, 0)",
        "$insert ('d', 'n', NULL, NULL, -0.5, 0, 0)",
      ]) {
        await expectLater(db.customStatement(refused), throwsA(anything));
      }
      await db.customStatement("$insert ('e', 'n', 0, 'g', 0, 0, 0)");
      // The same identifier again.
      await expectLater(
        db.customStatement("$insert ('e', 'n', NULL, NULL, NULL, 0, 0)"),
        throwsA(anything),
      );
      final version = await db.customSelect('PRAGMA user_version').getSingle();

      expect(version.read<int>('user_version'), 10);
      expect(await savedNames(db), hasLength(8));
      await db.close();
    });

    test('AC-25.7 an upgrade from version 9 that fails part of the way changes '
        'nothing', () async {
      final schema = await verifier.schemaAt(9);
      schema.rawDatabase
        ..execute(
          'INSERT INTO water_intakes (id, occurred_at_utc, utc_offset_min, '
          'time_zone, local_date, created_at_utc, updated_at_utc, source, '
          "amount_ml) VALUES ('kept', 0, 0, 'Europe/London', '2026-03-10', 0, "
          "0, 'manual', 250)",
        )
        // A table of that name without the columns: the upgrade's table is not
        // made again, and adding the starter list then fails.
        ..execute('CREATE TABLE saved_supplements (id TEXT, name TEXT)');
      final db = AppDatabase(schema.newConnection());

      await expectLater(db.select(db.waterIntakes).get(), throwsA(anything));
      await db.close();

      final raw = schema.rawDatabase;
      expect(raw.select('SELECT id FROM saved_supplements'), isEmpty);
      expect(raw.select('PRAGMA user_version').single['user_version'], 9);
      expect(raw.select('SELECT id FROM water_intakes').single['id'], 'kept');
    });
  });
  group('the upgrade to version 11 (supplement micronutrients)', () {
    // 10 March 2026, 07:00 UTC.
    const eight = 1773126000000;

    /// The micronutrient columns of `supplement_intakes`, by column name.
    const columns = [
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
    ];

    Future<List<String>> intakeColumns(AppDatabase database) async => [
      for (final row
          in await database
              .customSelect('PRAGMA table_info(supplement_intakes)')
              .get())
        row.read<String>('name'),
    ];

    test('AC-25.7 AC-21.8 from version 10 keeps every record and the saved '
        'supplements, and the records have no micronutrients', () async {
      const oldWater = [
        v10.WaterIntakesData(
          id: 'synthetic-water',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Glass',
          amountMl: 250,
        ),
      ];
      // Not the default values, so that adding the defaults again would show.
      const oldSettings = [
        v10.AppSettingsData(
          id: 1,
          glucoseUnit: 'mmol_l',
          weightUnit: 'lb',
          waterUnit: 'fl_oz',
          disclaimerAccepted: 1,
          healthConnectAttempted: 1,
          notificationsRequested: 1,
        ),
      ];
      const oldSupplements = [
        v10.SupplementIntakesData(
          id: 'synthetic-supplement',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Note',
          name: 'Test supplement',
          amount: 2,
          amountUnit: 'tablet',
        ),
      ];
      const oldSaved = [
        v10.SavedSupplementsData(
          id: 'synthetic-saved',
          name: 'Test multivitamin',
          defaultAmount: 1,
          defaultUnit: 'tablet',
          magnesiumMg: 42,
          vitaminCMg: 120,
          createdAtUtc: eight,
          updatedAtUtc: eight,
        ),
        v10.SavedSupplementsData(
          id: 'synthetic-saved-plain',
          name: 'Test powder',
          createdAtUtc: eight,
          updatedAtUtc: eight,
        ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 10,
        newVersion: 11,
        createOld: v10.DatabaseAtV10.new,
        createNew: v11.DatabaseAtV11.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.waterIntakes, oldWater);
          batch.insertAll(oldDb.appSettings, oldSettings);
          batch.insertAll(oldDb.supplementIntakes, oldSupplements);
          batch.insertAll(oldDb.savedSupplements, oldSaved);
        },
        validateItems: (newDb) async {
          Future<List<Map<String, dynamic>>> rows(
            TableInfo<Table, DataClass> table,
          ) async => [
            for (final row in await newDb.select(table).get()) row.toJson(),
          ];

          expect(await rows(newDb.waterIntakes), [
            for (final row in oldWater) row.toJson(),
          ]);
          expect(await rows(newDb.appSettings), [
            for (final row in oldSettings) row.toJson(),
          ]);
          // Every old value is as it was; the new columns are empty ("not
          // recorded", not 0).
          final supplements = await rows(newDb.supplementIntakes);
          expect(supplements, hasLength(1));
          for (final MapEntry(:key, :value)
              in oldSupplements.single.toJson().entries) {
            expect(supplements.single[key], value, reason: key);
          }
          expect(supplements.single, hasLength(12 + 14));
          expect([
            for (final MapEntry(:key, :value) in supplements.single.entries)
              if (value == null) key,
          ], containsAll(['fibreG', 'magnesiumMg', 'vitaminCMg', 'folateUg']));
          expect(
            await newDb
                .customSelect(
                  'SELECT COUNT(*) AS n FROM supplement_intakes WHERE '
                  '${columns.map((column) => '$column IS NOT NULL').join(' OR ')}',
                )
                .getSingle()
                .then((row) => row.read<int>('n')),
            0,
          );
          expect(await rows(newDb.savedSupplements), [
            for (final row in oldSaved) row.toJson(),
          ]);
        },
      );
    });

    test('AC-25.7 AC-21.4 from version 1 keeps every water entry and the '
        'settings, and a record can then hold micronutrients', () async {
      final schema = await verifier.schemaAt(1);
      schema.rawDatabase
        ..execute(
          'INSERT INTO water_intakes (id, occurred_at_utc, utc_offset_min, '
          'time_zone, local_date, created_at_utc, updated_at_utc, source, '
          "amount_ml) VALUES ('kept', 0, 0, 'Europe/London', '2026-03-10', 0, "
          "0, 'manual', 250)",
        )
        ..execute(
          "INSERT INTO app_settings (id, water_unit) VALUES (1, 'fl_oz')",
        );
      final db = AppDatabase(schema.newConnection());

      await verifier.migrateAndValidate(db, 11);

      final water = await db.select(db.waterIntakes).getSingle();
      expect((water.id, water.amountMl), ('kept', 250));
      final settings = await db.select(db.appSettings).getSingle();
      expect(settings.waterUnit, 'fl_oz');
      expect(
        await db
            .customSelect('SELECT name FROM saved_supplements')
            .get()
            .then((rows) => rows.length),
        7,
      );
      expect(await intakeColumns(db), containsAll(columns));
      await db.customStatement(
        'INSERT INTO supplement_intakes (id, occurred_at_utc, utc_offset_min, '
        'time_zone, local_date, created_at_utc, updated_at_utc, source, name, '
        'amount, amount_unit, magnesium_mg) '
        "VALUES ('x', 0, 0, 'Europe/London', '2026-03-10', 0, 0, 'manual', "
        "'n', 2, 'tablet', 42)",
      );
      expect(
        (await db.select(db.supplementIntakes).getSingle()).magnesiumMg,
        42,
      );
      await db.close();
    });

    test('AC-25.7 an upgraded database refuses the same micronutrient values '
        'as a new one, and is marked as version 11', () async {
      final schema = await verifier.schemaAt(10);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 11);
      const insert =
          'INSERT INTO supplement_intakes (id, occurred_at_utc, '
          'utc_offset_min, time_zone, local_date, created_at_utc, '
          'updated_at_utc, source, name, folate_ug) VALUES';
      const rest = "0, 0, 'Europe/London', '2026-03-10', 0, 0, 'manual', 'n'";

      await expectLater(
        db.customStatement("$insert ('a', $rest, -0.5)"),
        throwsA(anything),
      );
      await db.customStatement("$insert ('b', $rest, 0)");
      await db.customStatement("$insert ('c', $rest, NULL)");
      final version = await db.customSelect('PRAGMA user_version').getSingle();

      expect(version.read<int>('user_version'), 11);
      expect(await db.select(db.supplementIntakes).get(), hasLength(2));
      await db.close();
    });

    test('AC-25.7 an upgrade from version 10 that fails part of the way '
        'changes nothing', () async {
      final schema = await verifier.schemaAt(10);
      schema.rawDatabase
        ..execute(
          'INSERT INTO water_intakes (id, occurred_at_utc, utc_offset_min, '
          'time_zone, local_date, created_at_utc, updated_at_utc, source, '
          "amount_ml) VALUES ('kept', 0, 0, 'Europe/London', '2026-03-10', 0, "
          "0, 'manual', 250)",
        )
        // In the way of the upgrade's last column, after 13 were added.
        ..execute('ALTER TABLE supplement_intakes ADD COLUMN folate_ug REAL');
      final db = AppDatabase(schema.newConnection());

      await expectLater(db.select(db.waterIntakes).get(), throwsA(anything));
      await db.close();

      final raw = schema.rawDatabase;
      final names = [
        for (final row in raw.select('PRAGMA table_info(supplement_intakes)'))
          row['name'],
      ];
      expect(names, isNot(contains('fibre_g')));
      expect(names, isNot(contains('vitamin_b12_ug')));
      expect(raw.select('PRAGMA user_version').single['user_version'], 10);
      expect(raw.select('SELECT id FROM water_intakes').single['id'], 'kept');
    });
  });

  group('the upgrade to version 12 (daily check)', () {
    // 10 March 2026, 07:00 UTC.
    const eight = 1773126000000;

    Future<Map<String, bool>> dailyChecks(GeneratedDatabase database) async => {
      for (final row
          in await database
              .customSelect('SELECT name, daily_check FROM saved_supplements')
              .get())
        row.read<String>('name'): row.read<int>('daily_check') == 1,
    };

    test('AC-25.7 AC-21.10 from version 11 keeps every record, saved '
        'supplement and setting, turns the daily check on for Creatine only, '
        'and has no reminder time', () async {
      const oldWater = [
        v11.WaterIntakesData(
          id: 'synthetic-water',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Glass',
          amountMl: 250,
        ),
      ];
      // Not the default values, so that adding the defaults again would show.
      const oldSettings = [
        v11.AppSettingsData(
          id: 1,
          glucoseUnit: 'mmol_l',
          weightUnit: 'lb',
          waterUnit: 'fl_oz',
          disclaimerAccepted: 1,
          healthConnectAttempted: 1,
          notificationsRequested: 1,
        ),
      ];
      const oldSupplements = [
        v11.SupplementIntakesData(
          id: 'synthetic-supplement',
          occurredAtUtc: eight,
          utcOffsetMin: 60,
          timeZone: 'Europe/Bratislava',
          localDate: '2026-03-10',
          createdAtUtc: eight,
          updatedAtUtc: eight,
          source: 'manual',
          notes: 'Note',
          name: 'Test supplement',
          amount: 2,
          amountUnit: 'tablet',
          magnesiumMg: 42,
        ),
      ];
      // The starter name of creatine, a name that only differs in letter case,
      // a renamed one, and one that is not a starter entry.
      const oldSaved = [
        v11.SavedSupplementsData(
          id: 'creatine',
          name: 'Creatine',
          defaultUnit: 'g',
          createdAtUtc: eight,
          updatedAtUtc: eight,
        ),
        v11.SavedSupplementsData(
          id: 'lower-case',
          name: 'creatine',
          defaultUnit: 'g',
          createdAtUtc: eight,
          updatedAtUtc: eight,
        ),
        v11.SavedSupplementsData(
          id: 'renamed',
          name: 'Creatine monohydrate',
          defaultUnit: 'g',
          createdAtUtc: eight,
          updatedAtUtc: eight,
        ),
        v11.SavedSupplementsData(
          id: 'other',
          name: 'Test multivitamin',
          defaultAmount: 1,
          defaultUnit: 'tablet',
          magnesiumMg: 42,
          createdAtUtc: eight,
          updatedAtUtc: eight,
        ),
      ];

      await verifier.testWithDataIntegrity(
        oldVersion: 11,
        newVersion: 12,
        createOld: v11.DatabaseAtV11.new,
        createNew: v12.DatabaseAtV12.new,
        openTestedDatabase: AppDatabase.new,
        createItems: (batch, oldDb) {
          batch.insertAll(oldDb.waterIntakes, oldWater);
          batch.insertAll(oldDb.appSettings, oldSettings);
          batch.insertAll(oldDb.supplementIntakes, oldSupplements);
          batch.insertAll(oldDb.savedSupplements, oldSaved);
        },
        validateItems: (newDb) async {
          Future<List<Map<String, dynamic>>> rows(
            TableInfo<Table, DataClass> table,
          ) async => [
            for (final row in await newDb.select(table).get()) row.toJson(),
          ];

          expect(await rows(newDb.waterIntakes), [
            for (final row in oldWater) row.toJson(),
          ]);
          expect(await rows(newDb.supplementIntakes), [
            for (final row in oldSupplements) row.toJson(),
          ]);
          // Every old setting is as it was, and the reminder is off.
          final settings = await rows(newDb.appSettings);
          expect(settings, hasLength(1));
          for (final MapEntry(:key, :value)
              in oldSettings.single.toJson().entries) {
            expect(settings.single[key], value, reason: key);
          }
          expect(settings.single['dailyCheckTime'], null);
          // Every old value is as it was, no entry was added, and only the
          // entry that still has the starter name has the daily check.
          final saved = await rows(newDb.savedSupplements);
          expect(saved, hasLength(oldSaved.length));
          for (final old in oldSaved) {
            final now = saved.singleWhere((row) => row['id'] == old.id);
            for (final MapEntry(:key, :value) in old.toJson().entries) {
              expect(now[key], value, reason: '${old.id} $key');
            }
          }
          expect(await dailyChecks(newDb), {
            'Creatine': true,
            'creatine': false,
            'Creatine monohydrate': false,
            'Test multivitamin': false,
          });
        },
      );
    });

    test('AC-25.7 AC-21.10 from version 9 the starter list has the daily '
        'check on for Creatine and for no other entry, as in a new '
        'database', () async {
      final schema = await verifier.schemaAt(9);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 12);

      expect(
        [
          for (final MapEntry(:key, :value) in (await dailyChecks(db)).entries)
            if (value) key,
        ],
        ['Creatine'],
      );
      expect(await dailyChecks(db), hasLength(7));
      await db.close();
    });

    test('AC-25.7 AC-21.10 an upgrade does not add Creatine again when it was '
        'deleted', () async {
      final schema = await verifier.schemaAt(11);
      schema.rawDatabase.execute(
        "INSERT INTO saved_supplements (id, name, created_at_utc, "
        "updated_at_utc) VALUES ('kept', 'Test supplement', 0, 0)",
      );
      final db = AppDatabase(schema.newConnection());

      await verifier.migrateAndValidate(db, 12);

      expect(await dailyChecks(db), {'Test supplement': false});
      await db.close();
    });

    // The oldest database an iPhone can still hold: eleven versions behind.
    test('AC-25.7 from version 1 keeps every water entry and the settings, '
        'and the new columns can be used', () async {
      final schema = await verifier.schemaAt(1);
      schema.rawDatabase
        ..execute(
          'INSERT INTO water_intakes (id, occurred_at_utc, utc_offset_min, '
          'time_zone, local_date, created_at_utc, updated_at_utc, source, '
          "amount_ml) VALUES ('kept', 0, 0, 'Europe/London', '2026-03-10', 0, "
          "0, 'manual', 250)",
        )
        ..execute(
          "INSERT INTO app_settings (id, water_unit) VALUES (1, 'fl_oz')",
        );
      final db = AppDatabase(schema.newConnection());

      await verifier.migrateAndValidate(db, 12);

      final water = await db.select(db.waterIntakes).getSingle();
      expect((water.id, water.amountMl), ('kept', 250));
      final settings = await db.select(db.appSettings).getSingle();
      expect((settings.waterUnit, settings.dailyCheckTime), ('fl_oz', null));
      await db.customStatement(
        "UPDATE app_settings SET daily_check_time = '20:00'",
      );
      expect(
        (await db.select(db.appSettings).getSingle()).dailyCheckTime,
        '20:00',
      );
      expect(await dailyChecks(db), hasLength(7));
      await db.close();
    });

    test('AC-25.7 an upgraded database refuses the same daily-check values as '
        'a new one, and is marked as version 12', () async {
      final schema = await verifier.schemaAt(11);
      final db = AppDatabase(schema.newConnection());
      await verifier.migrateAndValidate(db, 12);
      const insert =
          'INSERT INTO saved_supplements (id, name, daily_check, '
          'created_at_utc, updated_at_utc) VALUES';

      // The daily check is 0 or 1, and never empty.
      await expectLater(
        db.customStatement("$insert ('a', 'n', 2, 0, 0)"),
        throwsA(anything),
      );
      await expectLater(
        db.customStatement("$insert ('b', 'n', NULL, 0, 0)"),
        throwsA(anything),
      );
      await db.customStatement("$insert ('c', 'n', 1, 0, 0)");
      // Left out, it is off.
      await db.customStatement(
        "INSERT INTO saved_supplements (id, name, created_at_utc, "
        "updated_at_utc) VALUES ('d', 'm', 0, 0)",
      );
      final version = await db.customSelect('PRAGMA user_version').getSingle();

      expect(version.read<int>('user_version'), 12);
      final checks = await dailyChecks(db);
      expect((checks['n'], checks['m']), (true, false));
      await db.close();
    });

    test('AC-25.7 an upgrade from version 11 that fails part of the way '
        'changes nothing', () async {
      final schema = await verifier.schemaAt(11);
      schema.rawDatabase
        ..execute(
          'INSERT INTO water_intakes (id, occurred_at_utc, utc_offset_min, '
          'time_zone, local_date, created_at_utc, updated_at_utc, source, '
          "amount_ml) VALUES ('kept', 0, 0, 'Europe/London', '2026-03-10', 0, "
          "0, 'manual', 250)",
        )
        // In the way of the upgrade's second column, after the first was added.
        ..execute('ALTER TABLE app_settings ADD COLUMN daily_check_time TEXT');
      final db = AppDatabase(schema.newConnection());

      await expectLater(db.select(db.waterIntakes).get(), throwsA(anything));
      await db.close();

      final raw = schema.rawDatabase;
      final names = [
        for (final row in raw.select('PRAGMA table_info(saved_supplements)'))
          row['name'],
      ];
      expect(names, isNot(contains('daily_check')));
      expect(raw.select('PRAGMA user_version').single['user_version'], 11);
      expect(raw.select('SELECT id FROM water_intakes').single['id'], 'kept');
    });
  });
}
