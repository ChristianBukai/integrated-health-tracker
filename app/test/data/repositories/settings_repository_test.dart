import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/repositories/settings_repository.dart';
import 'package:integrated_health_tracker/services/units_formatter.dart';

import '../../test_support/test_database.dart';

void main() {
  late AppDatabase database;
  late SettingsRepository repository;

  setUp(() {
    database = inMemoryDatabase();
    repository = SettingsRepository(database);
  });

  test('a new database has the default settings', () async {
    final settings = await repository.get();

    expect(settings.glucoseUnit, 'mg_dl');
    expect(settings.weightUnit, 'kg');
    expect(settings.waterUnit, 'ml');
    expect(settings.disclaimerAccepted, isFalse);
    expect(settings.healthConnectAttempted, isFalse);
    expect(settings.notificationsRequested, isFalse);
  });

  test('AC-28.1 a new installation uses mg/dL, kg and ml', () async {
    final units = Units.fromSettings(await repository.get());

    expect(units.glucose, GlucoseUnit.mgDl);
    expect(units.weight, WeightUnit.kg);
    expect(units.water, WaterUnit.ml);
    expect(units, const Units());
  });

  test('AC-28.1 the alternatives mmol/L, lb and fl oz are stored and read '
      'back', () async {
    final settings = await repository.update(
      glucoseUnit: GlucoseUnit.mmolL.code,
      weightUnit: WeightUnit.lb.code,
      waterUnit: WaterUnit.flOz.code,
    );

    expect(
      Units.fromSettings(settings),
      const Units(
        glucose: GlucoseUnit.mmolL,
        weight: WeightUnit.lb,
        water: WaterUnit.flOz,
      ),
    );
  });

  test('AC-28.1 the chosen units are kept when the database is closed and '
      'opened again', () async {
    final file = temporaryDatabaseFile();
    final first = openDatabaseFile(file);
    await SettingsRepository(first)
        .update(weightUnit: 'lb', waterUnit: 'fl_oz');
    await first.close();

    final second = openDatabaseFile(file);
    addTearDown(second.close);
    final settings = await SettingsRepository(second).get();

    expect(settings.weightUnit, 'lb');
    expect(settings.waterUnit, 'fl_oz');
  });

  test('update changes only what is given, in the one row', () async {
    await repository.update(weightUnit: 'lb', disclaimerAccepted: true);
    final settings = await repository.update(glucoseUnit: 'mmol_l');

    expect(settings.glucoseUnit, 'mmol_l');
    expect(settings.weightUnit, 'lb');
    expect(settings.waterUnit, 'ml');
    expect(settings.disclaimerAccepted, isTrue);
    expect(settings.healthConnectAttempted, isFalse);
    expect(await database.select(database.appSettings).get(), [settings]);
  });

  test('update with nothing given changes nothing', () async {
    final before = await repository.get();

    expect(await repository.update(), before);
  });

  test('watch sends the settings again after a change', () async {
    final expectation = expectLater(
      repository.watch().map((settings) => settings.waterUnit),
      emitsInOrder(['ml', 'fl_oz']),
    );
    await pumpEventQueue();

    await repository.update(waterUnit: 'fl_oz');

    await expectation;
  });

  test('an unknown unit throws SaveFailed and changes nothing', () async {
    final before = await repository.get();

    for (final write in [
      () => repository.update(glucoseUnit: 'g_l'),
      () => repository.update(weightUnit: 'stone'),
      () => repository.update(waterUnit: 'cup', disclaimerAccepted: true),
    ]) {
      await expectLater(write(), throwsA(isA<SaveFailed>()));
    }

    expect(await repository.get(), before);
  });

  test('AC-27.9 the daily-check reminder is off at first, and its time is '
      'stored and read back, or removed to switch it off', () async {
    final first = await repository.get();
    expect(first.dailyCheckTime, null);
    expect(SettingsRepository.dailyCheckMinute(first), null);

    final on = await repository.setDailyCheckTime(20 * 60 + 5);
    expect(on.dailyCheckTime, '20:05');
    expect(SettingsRepository.dailyCheckMinute(on), 20 * 60 + 5);
    expect(await repository.get(), on);

    final off = await repository.setDailyCheckTime(null);
    expect(off.dailyCheckTime, null);
    // The other settings are not touched.
    expect(off, first);
  });

  test('AC-27.9 a database that cannot write refuses the time with '
      'SaveFailed', () async {
    await database.customStatement('PRAGMA query_only = ON');

    await expectLater(
      repository.setDailyCheckTime(600),
      throwsA(isA<SaveFailed>()),
    );
  });
}
