import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';
import 'package:integrated_health_tracker/screens/dashboard/daily_checks.dart';
import 'package:integrated_health_tracker/screens/dashboard/overview_panel.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_item_tile.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_notifications_adapter.dart';
import '../../test_support/fake_record_repositories.dart';
import '../../test_support/fixed_clock.dart';
import '../../test_support/test_app.dart';

// All names and amounts are invented test values, except Creatine, the starter
// entry that has the daily check on in a new database (DESIGN §8.5).
void main() {
  // The clock shows 18:00 on Tuesday 10 March 2026 in Bratislava.
  final sixPm = DateTime.utc(2026, 3, 10, 17).millisecondsSinceEpoch;

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder box(String name) => find.widgetWithText(CheckboxListTile, name);

  bool ticked(WidgetTester tester, String name) =>
      tester.widget<CheckboxListTile>(box(name)).value!;

  Future<List<SupplementIntake>> stored(AppServices services) =>
      services.database.select(services.database.supplementIntakes).get();

  /// A record of a supplement that was logged with the form, on [day].
  Future<SupplementIntake> logged(
    AppServices services,
    String name, {
    int day = 10,
    int hour = 8,
  }) => services.supplement.save(
    enteredTime: DateTime.utc(2026, 3, day, hour),
    name: name,
    amount: 1,
    amountUnit: 'g',
  );

  final dialogDelete = find.descendant(
    of: find.byType(AlertDialog),
    matching: find.widgetWithText(TextButton, Strings.delete),
  );
  final dialogCancel = find.descendant(
    of: find.byType(AlertDialog),
    matching: find.widgetWithText(TextButton, Strings.cancel),
  );

  group('what is shown', () {
    testWidgets('AC-21.10 a new installation shows Creatine with an empty '
        'tick box and no amount, below the overview', (tester) async {
      final services = testServices();

      await pumpApp(tester, services);

      expect(find.text(Strings.dailyChecksTitle), findsOneWidget);
      expect(box('Creatine'), findsOneWidget);
      expect(ticked(tester, 'Creatine'), isFalse);
      // Only the other starter entries could be listed, and they are not.
      expect(find.byType(CheckboxListTile), findsOneWidget);
      expect(textsIn<DailyChecks>(tester), [
        Strings.dailyChecksTitle,
        'Creatine',
      ], reason: 'the name and the box, no amount');
      expect(
        tester.getBottomLeft(find.byType(OverviewPanel)).dy,
        lessThanOrEqualTo(tester.getTopLeft(find.byType(DailyChecks)).dy),
      );
      // Nothing is logged by showing it.
      expect(await stored(services), isEmpty);
    });

    testWidgets('AC-21.10 without a daily check nothing is shown', (
      tester,
    ) async {
      final services = testServices();
      await turnOffDailyChecks(services);

      await pumpApp(tester, services);

      expect(find.byType(CheckboxListTile), findsNothing);
      expect(find.text(Strings.dailyChecksTitle), findsNothing);
    });

    testWidgets('AC-21.10 turning the daily check of a saved supplement on or '
        'off shows or hides it on the dashboard at once', (tester) async {
      final services = testServices();
      await pumpApp(tester, services);
      expect(find.byType(CheckboxListTile), findsOneWidget);

      final saved = await services.savedSupplement.save(
        name: 'Test powder',
        unit: 'g',
        dailyCheck: true,
      );
      await tester.pumpAndSettle();

      // By name, ignoring case: the list is sorted so that Creatine is first.
      expect(
        [
          for (final tile in tester.widgetList<CheckboxListTile>(
            find.byType(CheckboxListTile),
          ))
            (tile.title as Text).data,
        ],
        ['Creatine', 'Test powder'],
      );

      await services.savedSupplement.update(
        saved.id,
        name: 'Test powder',
        unit: 'g',
        dailyCheck: false,
      );
      await tester.pumpAndSettle();
      expect(box('Test powder'), findsNothing);
      expect(box('Creatine'), findsOneWidget);
    });
  });

  group('ticking', () {
    testWidgets('AC-21.11 ticking a daily check without an amount saves a '
        'record with the time now, its name and unit, and puts it on the '
        'timeline', (tester) async {
      final services = testServices();
      await pumpApp(tester, services);

      await press(tester, box('Creatine'));

      final [record] = await stored(services);
      expect(
        (record.name, record.amount, record.amountUnit),
        ('Creatine', null, 'g'),
      );
      expect(record.occurredAtUtc, sixPm);
      expect(record.localDate, '2026-03-10');
      expect(record.source, 'manual');
      expect(ticked(tester, 'Creatine'), isTrue);
      expect(find.byType(TimelineItemTile), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(TimelineItemTile),
          matching: find.text('Supplement'),
        ),
        findsOneWidget,
      );
      expect(find.text('18:00'), findsOneWidget);
    });

    testWidgets('AC-21.11 ticking one with a usual amount and micronutrients '
        'copies them, as picking a saved supplement does', (tester) async {
      final services = testServices();
      await services.savedSupplement.save(
        name: 'Test multivitamin',
        amount: 1,
        unit: 'tablet',
        nutrients: {Nutrient.magnesium: 42, Nutrient.vitaminC: 120},
        dailyCheck: true,
      );
      await pumpApp(tester, services);

      await press(tester, box('Test multivitamin'));

      final [record] = await stored(services);
      expect(
        (record.name, record.amount, record.amountUnit),
        ('Test multivitamin', 1.0, 'tablet'),
      );
      expect(PieceNutrients.ofIntake(record), {
        Nutrient.magnesium: 42.0,
        Nutrient.vitaminC: 120.0,
      });
      expect(ticked(tester, 'Test multivitamin'), isTrue);
      expect(ticked(tester, 'Creatine'), isFalse);
      expect(find.textContaining('Test multivitamin · 1 tablet'), findsOne);
    });

    testWidgets('AC-21.11 a tick that cannot be saved shows the usual message '
        'and leaves the box empty, and ticking again works', (tester) async {
      late FakeSupplementRepository repository;
      final services = testServices(
        supplement: (database, clock) =>
            repository = FakeSupplementRepository(database, clock),
      );
      await pumpApp(tester, services);
      repository.failing = true;

      await press(tester, box('Creatine'));

      expect(find.text("Couldn't save. Please try again."), findsOneWidget);
      expect(ticked(tester, 'Creatine'), isFalse);
      expect(await stored(services), isEmpty);

      repository.failing = false;
      await press(tester, box('Creatine'));

      expect(find.text("Couldn't save. Please try again."), findsNothing);
      expect(ticked(tester, 'Creatine'), isTrue);
      expect(await stored(services), hasLength(1));
    });

    testWidgets('AC-21.11 a second tap while the first is being saved saves '
        'nothing twice', (tester) async {
      late FakeSupplementRepository repository;
      final services = testServices(
        supplement: (database, clock) =>
            repository = FakeSupplementRepository(database, clock),
      );
      await pumpApp(tester, services);
      repository.hold = Completer();

      await tester.tap(box('Creatine'));
      await tester.pump();
      await tester.tap(box('Creatine'), warnIfMissed: false);
      await tester.pump();
      repository.hold!.complete();
      await tester.pumpAndSettle();

      expect(repository.saveCalls, 1);
      expect(await stored(services), hasLength(1));
    });
  });

  group('unticking', () {
    testWidgets('AC-21.12 unticking asks first, and after Delete the record is '
        'gone and the box is empty', (tester) async {
      final services = testServices();
      await pumpApp(tester, services);
      await press(tester, box('Creatine'));
      expect(ticked(tester, 'Creatine'), isTrue);

      await press(tester, box('Creatine'));

      expect(find.text(Strings.deleteConfirmTitle), findsOneWidget);
      // Nothing is deleted before the answer.
      expect(await stored(services), hasLength(1));

      await press(tester, dialogDelete);

      expect(await stored(services), isEmpty);
      expect(ticked(tester, 'Creatine'), isFalse);
      expect(find.byType(TimelineItemTile), findsNothing);
    });

    testWidgets('AC-21.12 cancelling the question changes nothing', (
      tester,
    ) async {
      final services = testServices();
      await pumpApp(tester, services);
      await press(tester, box('Creatine'));
      final before = await stored(services);

      await press(tester, box('Creatine'));
      await press(tester, dialogCancel);

      expect(find.byType(AlertDialog), findsNothing);
      expect(await stored(services), before);
      expect(ticked(tester, 'Creatine'), isTrue);
    });

    testWidgets('AC-21.12 with two records of that name today only the latest '
        'is deleted, and the box stays ticked', (tester) async {
      final services = testServices();
      final early = await logged(services, 'Creatine', hour: 7);
      final later = await logged(services, 'creatine', hour: 9);
      await pumpApp(tester, services);
      expect(ticked(tester, 'Creatine'), isTrue);

      await press(tester, box('Creatine'));
      await press(tester, dialogDelete);

      expect([for (final row in await stored(services)) row.id], [early.id]);
      expect(later.id, isNot(early.id));
      expect(ticked(tester, 'Creatine'), isTrue);

      await press(tester, box('Creatine'));
      await press(tester, dialogDelete);

      expect(await stored(services), isEmpty);
      expect(ticked(tester, 'Creatine'), isFalse);
    });

    testWidgets('AC-21.12 a delete that fails shows the usual message and the '
        'box stays ticked', (tester) async {
      late FakeSupplementRepository repository;
      final services = testServices(
        supplement: (database, clock) =>
            repository = FakeSupplementRepository(database, clock),
      );
      await pumpApp(tester, services);
      await press(tester, box('Creatine'));
      repository.failing = true;

      await press(tester, box('Creatine'));
      await press(tester, dialogDelete);

      expect(find.text("Couldn't delete. Please try again."), findsOneWidget);
      expect(ticked(tester, 'Creatine'), isTrue);
      expect(await stored(services), hasLength(1));
    });
  });

  group('which day', () {
    testWidgets('AC-21.13 the box is ticked when a supplement with the same '
        'name is logged today in any other way, ignoring letter case', (
      tester,
    ) async {
      final services = testServices();
      await pumpApp(tester, services);
      expect(ticked(tester, 'Creatine'), isFalse);

      await logged(services, '  creatine ');
      await tester.pumpAndSettle();

      expect(ticked(tester, 'Creatine'), isTrue);
    });

    testWidgets('AC-21.13 another name, or the same name on another day, does '
        'not tick it', (tester) async {
      final services = testServices();
      await logged(services, 'Creatine monohydrate');
      await logged(services, 'Creatine', day: 9);
      await logged(services, 'Creatine', day: 11);

      await pumpApp(tester, services);

      expect(ticked(tester, 'Creatine'), isFalse);
    });

    testWidgets('AC-21.13 on another day no daily checks are shown, and they '
        'are back on today', (tester) async {
      final services = testServices();
      await pumpApp(tester, services);
      expect(find.byType(DailyChecks), findsOneWidget);

      await press(tester, find.byTooltip(Strings.previousDay));
      expect(find.byType(DailyChecks), findsNothing);
      expect(find.byType(CheckboxListTile), findsNothing);

      await press(tester, find.byTooltip(Strings.nextDay));
      expect(find.byType(CheckboxListTile), findsOneWidget);
      await press(tester, find.byTooltip(Strings.nextDay));
      expect(find.byType(CheckboxListTile), findsNothing);
    });

    testWidgets('AC-21.13 when a new day starts the box is empty again', (
      tester,
    ) async {
      final clock = FixedClock();
      final services = testServices(clock: clock);
      await pumpApp(tester, services);
      await press(tester, box('Creatine'));
      expect(ticked(tester, 'Creatine'), isTrue);

      // The next morning the app is opened again.
      clock.nowUtc = DateTime.utc(2026, 3, 11, 7);
      await tester.pumpWidget(const SizedBox());
      await pumpApp(tester, services);

      expect(ticked(tester, 'Creatine'), isFalse);
      // The record of the day before is still there.
      expect(await stored(services), hasLength(1));
    });
  });

  group('a new day starts while the app is running', () {
    // The next morning, 11 March 2026, 08:00 in Bratislava.
    final nextMorning = DateTime.utc(2026, 3, 11, 7);

    Future<void> leaveAndReturn(WidgetTester tester) async {
      for (final state in const [
        AppLifecycleState.inactive,
        AppLifecycleState.hidden,
        AppLifecycleState.paused,
        AppLifecycleState.hidden,
        AppLifecycleState.inactive,
        AppLifecycleState.resumed,
      ]) {
        tester.binding.handleAppLifecycleStateChanged(state);
      }
      await tester.pumpAndSettle();
    }

    testWidgets('AC-21.13 coming back the next day, a box that was ticked is '
        'empty, one tap adds one record of the new day and the record of the '
        'day before stays', (tester) async {
      final clock = FixedClock();
      final services = testServices(clock: clock);
      await pumpApp(tester, services);
      await press(tester, box('Creatine'));
      expect(ticked(tester, 'Creatine'), isTrue);
      final [yesterday] = await stored(services);

      clock.nowUtc = nextMorning;
      await leaveAndReturn(tester);

      expect(ticked(tester, 'Creatine'), isFalse);
      expect(find.text(Strings.day(DateTime.utc(2026, 3, 11))), findsOne);
      expect(find.byType(TimelineItemTile), findsNothing);

      await press(tester, box('Creatine'));

      expect(find.byType(AlertDialog), findsNothing);
      final rows = await stored(services);
      expect(
        [for (final row in rows) row.localDate],
        ['2026-03-10', '2026-03-11'],
      );
      expect(rows.first.id, yesterday.id);
      expect(rows.first.occurredAtUtc, yesterday.occurredAtUtc);
      expect(ticked(tester, 'Creatine'), isTrue);
      expect(find.byType(TimelineItemTile), findsOneWidget);
      expect(find.text('08:00'), findsOneWidget);
    });

    testWidgets('AC-21.13 coming back the next day, a box that was not ticked '
        'shows the ticked box after the first tap, and a second tap asks '
        'before it deletes only that record', (tester) async {
      final clock = FixedClock();
      final services = testServices(clock: clock);
      await pumpApp(tester, services);
      expect(ticked(tester, 'Creatine'), isFalse);

      clock.nowUtc = nextMorning;
      await leaveAndReturn(tester);
      await press(tester, box('Creatine'));

      expect(await stored(services), hasLength(1));
      expect(ticked(tester, 'Creatine'), isTrue);

      await press(tester, box('Creatine'));
      expect(find.text(Strings.deleteConfirmTitle), findsOneWidget);
      await press(tester, dialogDelete);

      expect(await stored(services), isEmpty);
      expect(ticked(tester, 'Creatine'), isFalse);
    });

    testWidgets('AC-21.13 untick after the return the next day deletes '
        'nothing of the day before', (tester) async {
      final clock = FixedClock();
      final services = testServices(clock: clock);
      await logged(services, 'Creatine');
      await pumpApp(tester, services);
      expect(ticked(tester, 'Creatine'), isTrue);

      clock.nowUtc = nextMorning;
      await leaveAndReturn(tester);
      expect(ticked(tester, 'Creatine'), isFalse);
      await press(tester, box('Creatine'));

      // The tap ticked the new day; nothing was asked, nothing deleted.
      expect(find.byType(AlertDialog), findsNothing);
      expect(await stored(services), hasLength(2));
    });

    testWidgets('AC-21.13 with the app open past midnight the box is empty '
        'and the dashboard shows the new day', (tester) async {
      final clock = FixedClock();
      final services = testServices(clock: clock);
      await pumpApp(tester, services);
      await press(tester, box('Creatine'));
      expect(find.byType(TimelineItemTile), findsOneWidget);

      // A quarter to midnight, then ten minutes pass.
      clock.nowUtc = DateTime.utc(2026, 3, 10, 22, 55);
      await tester.pump(const Duration(minutes: 1));
      expect(ticked(tester, 'Creatine'), isTrue);
      clock.nowUtc = DateTime.utc(2026, 3, 10, 23, 5);
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();

      expect(find.text(Strings.day(DateTime.utc(2026, 3, 11))), findsOne);
      expect(ticked(tester, 'Creatine'), isFalse);
      expect(find.byType(TimelineItemTile), findsNothing);

      await press(tester, box('Creatine'));
      expect(
        [for (final row in await stored(services)) row.localDate],
        ['2026-03-10', '2026-03-11'],
      );
    });

    testWidgets('AC-21.13 a tap right after midnight, before the screen has '
        'caught up, saves nothing and shows the new day', (tester) async {
      final clock = FixedClock();
      final services = testServices(clock: clock);
      await pumpApp(tester, services);

      clock.nowUtc = nextMorning;
      await press(tester, box('Creatine'));

      expect(await stored(services), isEmpty);
      expect(ticked(tester, 'Creatine'), isFalse);
      expect(find.text(Strings.day(DateTime.utc(2026, 3, 11))), findsOne);
    });

    testWidgets('AC-21.13 an untick right after midnight asks nothing and '
        'deletes nothing', (tester) async {
      final clock = FixedClock();
      final services = testServices(clock: clock);
      await pumpApp(tester, services);
      await press(tester, box('Creatine'));

      clock.nowUtc = nextMorning;
      await press(tester, box('Creatine'));

      expect(find.byType(AlertDialog), findsNothing);
      expect(await stored(services), hasLength(1));
      expect(ticked(tester, 'Creatine'), isFalse);
    });

    testWidgets('AC-21.13 midnight passing while the delete question is open '
        'keeps the record of the day before', (tester) async {
      final clock = FixedClock();
      final services = testServices(clock: clock);
      await pumpApp(tester, services);
      await press(tester, box('Creatine'));
      await press(tester, box('Creatine'));
      expect(find.text(Strings.deleteConfirmTitle), findsOneWidget);

      clock.nowUtc = nextMorning;
      await press(tester, dialogDelete);

      expect(await stored(services), hasLength(1));
      expect(ticked(tester, 'Creatine'), isFalse);
    });

    testWidgets('AC-21.13 midnight passing while the delete question is open '
        'and the screen has caught up keeps the record too', (tester) async {
      final clock = FixedClock();
      final services = testServices(clock: clock);
      await pumpApp(tester, services);
      await press(tester, box('Creatine'));
      await press(tester, box('Creatine'));

      clock.nowUtc = nextMorning;
      await tester.pump(const Duration(minutes: 1));
      await press(tester, dialogDelete);

      expect(await stored(services), hasLength(1));
      expect(ticked(tester, 'Creatine'), isFalse);
    });

    testWidgets('AC-21.13 a day chosen earlier stays where it is, without '
        'daily checks, and Today shows the new day', (tester) async {
      final clock = FixedClock();
      final services = testServices(clock: clock);
      await pumpApp(tester, services);
      await press(tester, find.byTooltip(Strings.previousDay));
      expect(find.byType(DailyChecks), findsNothing);

      clock.nowUtc = nextMorning;
      await leaveAndReturn(tester);

      expect(find.text(Strings.day(DateTime.utc(2026, 3, 9))), findsOne);
      expect(find.byType(DailyChecks), findsNothing);

      await press(
        tester,
        find.widgetWithText(TextButton, Strings.goToToday).first,
      );

      expect(find.text(Strings.day(DateTime.utc(2026, 3, 11))), findsOne);
      expect(ticked(tester, 'Creatine'), isFalse);
    });

    testWidgets('AC-21.13 yesterday, chosen by hand after the new day began, '
        'has no daily checks', (tester) async {
      final clock = FixedClock();
      final services = testServices(clock: clock);
      await pumpApp(tester, services);
      await press(tester, box('Creatine'));

      clock.nowUtc = nextMorning;
      await leaveAndReturn(tester);
      await press(tester, find.byTooltip(Strings.previousDay));

      expect(find.text(Strings.day(DateTime.utc(2026, 3, 10))), findsOne);
      expect(find.byType(DailyChecks), findsNothing);
      expect(find.byType(TimelineItemTile), findsOneWidget);
    });

    testWidgets('AC-21.13 a time-zone change that moves the date shows the '
        'new date after the return', (tester) async {
      // 23:30 UTC: still the 10th in London, already the 11th in Bratislava.
      final clock = FixedClock(
        nowUtc: DateTime.utc(2026, 3, 10, 23, 30),
        zone: TestZone.london,
      );
      final services = testServices(clock: clock);
      await pumpApp(tester, services);
      await press(tester, box('Creatine'));
      expect(ticked(tester, 'Creatine'), isTrue);

      clock.zone = TestZone.bratislava;
      await leaveAndReturn(tester);

      expect(find.text(Strings.day(DateTime.utc(2026, 3, 11))), findsOne);
      expect(ticked(tester, 'Creatine'), isFalse);
      await press(tester, box('Creatine'));
      expect(
        [for (final row in await stored(services)) row.localDate],
        ['2026-03-10', '2026-03-11'],
      );
    });

    testWidgets('AC-21.13 a time-zone change with the app open moves the '
        'date, and back again', (tester) async {
      final clock = FixedClock(
        nowUtc: DateTime.utc(2026, 3, 10, 23, 30),
        zone: TestZone.london,
      );
      final services = testServices(clock: clock);
      await pumpApp(tester, services);
      await press(tester, box('Creatine'));

      clock.zone = TestZone.bratislava;
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      expect(ticked(tester, 'Creatine'), isFalse);
      expect(find.text(Strings.day(DateTime.utc(2026, 3, 11))), findsOne);

      clock.zone = TestZone.london;
      await tester.pump(const Duration(minutes: 1));
      await tester.pumpAndSettle();
      // Back on the 10th: the dashboard was on today, so it follows.
      expect(find.text(Strings.day(DateTime.utc(2026, 3, 10))), findsOne);
      expect(ticked(tester, 'Creatine'), isTrue);
    });
  });

  group('the reminder', () {
    testWidgets('AC-27.11 ticking the last open daily check removes today\'s '
        'reminder, unticking brings it back, and the other days stay', (
      tester,
    ) async {
      final adapter = FakeNotificationsAdapter();
      final services = testServices(notifications: adapter);
      await services.settings.setDailyCheckTime(20 * 60);
      await pumpApp(tester, services);
      Iterable<int> ids() => adapter.scheduled.keys.where((id) => id >= 3000);
      expect(ids(), [3000, 3001, 3002, 3003, 3004, 3005, 3006]);

      await press(tester, box('Creatine'));

      expect(ids(), [3001, 3002, 3003, 3004, 3005, 3006]);

      await press(tester, box('Creatine'));
      await press(tester, dialogDelete);

      expect(ids(), [3000, 3001, 3002, 3003, 3004, 3005, 3006]);
      expect(
        adapter.scheduled[3000]!.body,
        'Did you take your Creatine today?',
      );
    });
  });

  testWidgets('the daily checks fit an iPhone 16 Pro with large text', (
    tester,
  ) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = testServices();
    await services.savedSupplement.save(
      name: 'A supplement with a very long name ' * 2,
      dailyCheck: true,
    );

    // Anything that does not fit fails the test by itself.
    await pumpApp(tester, services);

    expect(find.byType(CheckboxListTile), findsNWidgets(2));
    await press(tester, box('Creatine'));
    expect(ticked(tester, 'Creatine'), isTrue);
  });
}
