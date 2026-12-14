import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/glucose_repository.dart';
import 'package:integrated_health_tracker/services/glucose_sync_service.dart';
import 'package:integrated_health_tracker/services_scope.dart';

import '../test_support/fake_healthkit_adapter.dart';
import '../test_support/fixed_clock.dart';
import '../test_support/test_database.dart';

void main() {
  // All readings are invented. The clock stands at 10 March 2026, 17:00 UTC.
  final now = DateTime.utc(2026, 3, 10, 17);
  DateTime ago(Duration duration) => now.subtract(duration);

  late AppDatabase database;
  late FixedClock clock;
  late GlucoseRepository repository;
  late FakeHealthKitAdapter health;
  late GlucoseSyncService service;

  setUp(() {
    database = inMemoryDatabase();
    clock = FixedClock(nowUtc: now);
    repository = GlucoseRepository(database, clock);
    health = FakeHealthKitAdapter();
    service = GlucoseSyncService(health, repository, clock);
  });

  Future<List<String>> storedIds() async => [
    for (final reading
        in await repository.watchInRange('2000-01-01', '2100-01-01').first)
      reading.healthkitUuid,
  ];

  /// One reading a day at 12:00 UTC, "day-89" (oldest) to "day-0".
  void fillNinetyDays() => health.samples.addAll([
    for (var day = 89; day >= 0; day--)
      fakeSample('day-$day', ago(Duration(days: day, hours: 5))),
  ]);

  /// The ranges follow on from each other, none longer than 7 days.
  void expectBatches(DateTime start, DateTime end) {
    expect(health.reads.first.start, start);
    expect(health.reads.last.end, end);
    for (final (index, read) in health.reads.indexed) {
      expect(
        read.end.difference(read.start),
        lessThanOrEqualTo(const Duration(days: 7)),
      );
      if (index > 0) expect(read.start, health.reads[index - 1].end);
    }
  }

  group('first import', () {
    test('AC-06.1 reads the last 90 days, oldest first, in 7-day '
        'batches', () async {
      fillNinetyDays();
      health.samples.add(fakeSample('too old', ago(const Duration(days: 91))));

      expect(await service.initialImport(), 90);

      expectBatches(ago(const Duration(days: 90)), now);
      expect(health.reads, hasLength(13));
      expect(await storedIds(), [
        for (var day = 89; day >= 0; day--) 'day-$day',
      ]);
      final status = await repository.getStatus();
      expect(status.lastAttemptAtUtc, now.millisecondsSinceEpoch);
      expect(status.lastSuccessAtUtc, now.millisecondsSinceEpoch);
      expect(
        status.newestReadingAtUtc,
        ago(const Duration(hours: 5)).millisecondsSinceEpoch,
      );
      expect(status.lastError, isNull);
    });

    test('AC-06.1 is what a refresh does while no reading is stored', () async {
      fillNinetyDays();

      await service.refresh();

      expectBatches(ago(const Duration(days: 90)), now);
      expect(await storedIds(), hasLength(90));
    });

    test('AC-06.3 importing the same period again adds nothing', () async {
      fillNinetyDays();
      await service.initialImport();
      final before = await storedIds();

      expect(await service.initialImport(), 0);

      expect(await storedIds(), before);
    });

    test('keeps only the readings that Dexcom G6 wrote', () async {
      health.samples.addAll([
        fakeSample('dexcom', ago(const Duration(hours: 2))),
        fakeSample(
          'other',
          ago(const Duration(hours: 1)),
          sourceName: 'Another source',
        ),
      ]);

      expect(await service.initialImport(), 1);

      expect(await storedIds(), ['dexcom']);
    });

    test('AC-06.7 keeps the batches saved before a failure, and a new try '
        'imports the rest without duplicates', () async {
      fillNinetyDays();
      // The fifth batch starts 62 days ago.
      health.failFromRead = 5;

      await expectLater(service.initialImport(), throwsA(isA<Exception>()));

      final kept = await storedIds();
      expect(kept, [for (var day = 89; day >= 62; day--) 'day-$day']);
      var status = await repository.getStatus();
      expect(status.lastError, contains('synthetic Apple Health failure'));
      expect(status.lastSuccessAtUtc, isNull);

      health.failFromRead = null;
      expect(await service.initialImport(), 90 - kept.length);

      expect(await storedIds(), [
        for (var day = 89; day >= 0; day--) 'day-$day',
      ]);
      status = await repository.getStatus();
      expect(status.lastError, isNull);
      expect(status.lastSuccessAtUtc, now.millisecondsSinceEpoch);
    });

    test('AC-06.7 a refresh after a failed import fetches the rest', () async {
      fillNinetyDays();
      health.failFromRead = 5;
      await expectLater(service.initialImport(), throwsA(isA<Exception>()));

      health.failFromRead = null;
      final status = await service.refresh();

      expect(status.lastError, isNull);
      expect(await storedIds(), [
        for (var day = 89; day >= 0; day--) 'day-$day',
      ]);
    });
  });

  group('refresh', () {
    final newest = now.subtract(const Duration(hours: 3));

    /// One reading stored by an earlier update, then the reads are forgotten.
    Future<void> alreadyImported() async {
      health.samples.add(fakeSample('newest', newest));
      await service.initialImport();
      health.reads.clear();
    }

    test('AC-07.5 imports a reading that reached Apple Health late, up to 48 '
        'hours older than the newest stored one', () async {
      await alreadyImported();
      health.samples.addAll([
        fakeSample('late', newest.subtract(const Duration(hours: 48))),
        fakeSample('too late', newest.subtract(const Duration(hours: 49))),
        fakeSample('new', ago(const Duration(hours: 1))),
      ]);

      await service.refresh();

      expect(health.reads, [
        (start: newest.subtract(const Duration(hours: 48)), end: now),
      ]);
      expect(await storedIds(), ['late', 'newest', 'new']);
    });

    test('after weeks away goes back to the newest reading, in 7-day '
        'batches', () async {
      await alreadyImported();
      clock.nowUtc = now.add(const Duration(days: 20));
      health.samples.add(
        fakeSample('meanwhile', now.add(const Duration(days: 4))),
      );

      await service.refresh();

      expectBatches(newest.subtract(const Duration(hours: 48)), clock.nowUtc);
      expect(await storedIds(), ['newest', 'meanwhile']);
    });

    test('still asks for something after the phone clock was set '
        'back', () async {
      await alreadyImported();
      clock.nowUtc = now.subtract(const Duration(days: 5));

      await service.refresh();

      expect(health.reads, [
        (
          start: clock.nowUtc.subtract(const Duration(hours: 48)),
          end: clock.nowUtc,
        ),
      ]);
    });

    test('that finds nothing still counts as a good update', () async {
      final status = await service.refresh();

      expect(status.lastSuccessAtUtc, now.millisecondsSinceEpoch);
      expect(status.newestReadingAtUtc, isNull);
      expect(status.lastError, isNull);
      expect(await storedIds(), isEmpty);
    });

    test('AC-06.6 a failed update keeps every stored reading and the last good '
        'time, and reports the error', () async {
      await alreadyImported();
      final before = await repository
          .watchInRange('2000-01-01', '2100-01-01')
          .first;
      clock.nowUtc = now.add(const Duration(hours: 2));
      health.failFromRead = 1;

      final status = await service.refresh();

      expect(status.lastError, contains('synthetic Apple Health failure'));
      expect(status.lastAttemptAtUtc, clock.nowUtc.millisecondsSinceEpoch);
      expect(status.lastSuccessAtUtc, now.millisecondsSinceEpoch);
      expect(status.newestReadingAtUtc, newest.millisecondsSinceEpoch);
      expect((await repository.getStatus()).lastError, status.lastError);
      expect(
        await repository.watchInRange('2000-01-01', '2100-01-01').first,
        before,
      );
    });

    test('AC-06.6 a reading that cannot be saved is reported in the same '
        'way', () async {
      await alreadyImported();
      health.samples.add(fakeSample('new', ago(const Duration(hours: 1))));
      await database.customStatement(
        'CREATE TRIGGER no_readings BEFORE INSERT ON glucose_readings '
        "BEGIN SELECT RAISE(ABORT, 'synthetic'); END",
      );

      final status = await service.refresh();

      expect(status.lastError, 'SaveFailed');
      expect(await storedIds(), ['newest']);
    });
  });

  test('never runs two updates at once', () async {
    fillNinetyDays();
    final release = Completer<void>();
    health.hold = release.future;

    final first = service.initialImport();
    final second = service.refresh();
    await pumpEventQueue();
    // The refresh waits for the import: only its first batch has been read.
    expect(health.reads, hasLength(1));

    release.complete();
    expect(await first, 90);
    await second;
    // It then saw the stored readings and asked for the last 48 hours only.
    expect(health.reads, hasLength(14));
    expect(await storedIds(), hasLength(90));
  });

  test('a failed update does not block the next one', () async {
    health.failFromRead = 1;
    final failed = service.refresh();
    final failedImport = expectLater(
      service.initialImport(),
      throwsA(isA<Exception>()),
    );
    expect((await failed).lastError, isNotNull);
    await failedImport;

    health.failFromRead = null;
    expect((await service.refresh()).lastError, isNull);
  });

  test('the app builds it around its own database, clock and Apple Health '
      'adapter', () async {
    health.samples.add(fakeSample('one', ago(const Duration(hours: 1))));
    final services = AppServices(
      database: database,
      clock: clock,
      healthKit: health,
    );

    await services.glucoseSync.refresh();

    expect(health.reads, isNotEmpty);
    expect(await storedIds(), ['one']);
  });

  test('access is asked for only when requested, never by an update', () async {
    await service.initialImport();
    await service.refresh();
    expect(health.accessRequests, 0);

    expect(service.isAvailable, isTrue);
    expect(await service.requestReadAccess(), isTrue);
    expect(health.accessRequests, 1);
  });

  test('does nothing where there is no Apple Health', () async {
    health = FakeHealthKitAdapter(isAvailable: false);
    service = GlucoseSyncService(health, repository, clock);

    expect(await service.initialImport(), 0);
    final status = await service.refresh();

    expect(health.reads, isEmpty);
    expect(status.lastAttemptAtUtc, isNull);
    expect(status.lastSuccessAtUtc, isNull);
    expect(status.lastError, isNull);
  });
}
