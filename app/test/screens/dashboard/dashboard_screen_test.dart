import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/screens/dashboard/dashboard_screen.dart';
import 'package:integrated_health_tracker/screens/dashboard/date_header.dart';
import 'package:integrated_health_tracker/screens/dashboard/overview_panel.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_item_tile.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_list.dart';
import 'package:integrated_health_tracker/screens/entry_detail/entry_detail_screen.dart';
import 'package:integrated_health_tracker/screens/entry_forms/add_entry_chooser.dart';
import 'package:integrated_health_tracker/screens/glucose/glucose_day_chart.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_healthkit_adapter.dart';
import '../../test_support/fixed_clock.dart';
import '../../test_support/test_app.dart';

void main() {
  /// The clock shows 18:00 on Tuesday 10 March 2026 in Bratislava.
  const monday = 'Mon, 9 Mar 2026';
  const today = 'Tue, 10 Mar 2026';
  const wednesday = 'Wed, 11 Mar 2026';

  Future<void> drink(AppServices services, int day, int hour, int amountMl) =>
      services.water.save(
        enteredTime: DateTime.utc(2026, 3, day, hour),
        amountMl: amountMl,
      );

  /// Yesterday, today and tomorrow each get their own amount.
  Future<AppServices> threeDays() async {
    final services = testServices();
    await drink(services, 9, 8, 200);
    await drink(services, 10, 8, 250);
    await drink(services, 11, 8, 300);
    return services;
  }

  /// Narrows [finder] to the timeline: the overview above it has figures too.
  Finder onTimeline(Finder finder) =>
      find.descendant(of: find.byType(TimelineList), matching: finder);

  /// Checks the date in the header and which of [threeDays] is listed.
  void expectDay(String date, String amount) {
    expect(
      find.descendant(of: find.byType(DateHeader), matching: find.text(date)),
      findsOneWidget,
    );
    expect(onTimeline(find.text(amount)), findsOneWidget);
    expect(onTimeline(find.textContaining(' ml')), findsOneWidget);
  }

  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Future<void> previousDay(WidgetTester tester) =>
      press(tester, find.byTooltip(Strings.previousDay));

  Future<void> nextDay(WidgetTester tester) =>
      press(tester, find.byTooltip(Strings.nextDay));

  Future<void> goToToday(WidgetTester tester) =>
      press(tester, find.widgetWithText(TextButton, Strings.goToToday));

  testWidgets('AC-01.1 opening the app shows today\'s date and today\'s '
      'records', (tester) async {
    await pumpApp(tester, await threeDays());

    expectDay(today, '250 ml');
  });

  testWidgets('AC-01.1 "today" is the date on the phone, not the date in UTC', (
    tester,
  ) async {
    // 23:30 on the 10th in UTC is 00:30 on the 11th in Bratislava.
    final services = testServices(
      clock: FixedClock(nowUtc: DateTime.utc(2026, 3, 10, 23, 30)),
    );

    await pumpApp(tester, services);

    expect(find.text(wednesday), findsOneWidget);
  });

  testWidgets('AC-01.5 previous day and next day show that day', (
    tester,
  ) async {
    await pumpApp(tester, await threeDays());

    await previousDay(tester);
    expectDay(monday, '200 ml');

    await nextDay(tester);
    expectDay(today, '250 ml');

    await nextDay(tester);
    expectDay(wednesday, '300 ml');
  });

  testWidgets('AC-01.5 "Today" takes one tap from any day', (tester) async {
    await pumpApp(tester, await threeDays());
    for (var i = 0; i < 12; i++) {
      await previousDay(tester);
    }
    expect(find.text('Thu, 26 Feb 2026'), findsOneWidget);

    await goToToday(tester);

    expectDay(today, '250 ml');
  });

  testWidgets('AC-01.5 "Today" means the date at the moment of the tap', (
    tester,
  ) async {
    final clock = FixedClock();
    await pumpApp(tester, testServices(clock: clock));

    // Midnight passes while the app is open.
    clock.nowUtc = DateTime.utc(2026, 3, 11, 9);
    await goToToday(tester);

    expect(find.text(wednesday), findsOneWidget);
  });

  testWidgets('AC-01.5 a date from the date picker shows that day', (
    tester,
  ) async {
    await pumpApp(tester, await threeDays());

    await press(tester, find.text(today));
    expect(find.byType(DatePickerDialog), findsOneWidget);
    await press(tester, find.text('9'));
    await press(tester, find.text('OK'));

    expect(find.byType(DatePickerDialog), findsNothing);
    expectDay(monday, '200 ml');
  });

  testWidgets('closing the date picker keeps the day', (tester) async {
    await pumpApp(tester, await threeDays());

    await press(tester, find.text(today));
    await press(tester, find.text('9'));
    await press(tester, find.text('Cancel'));

    expectDay(today, '250 ml');
  });

  /// Adds water through the chooser, from the button [add].
  Future<void> openWaterForm(WidgetTester tester, Finder add) async {
    await press(tester, add);
    // The timeline behind the chooser says "Water" too.
    await press(
      tester,
      find.descendant(
        of: find.byType(AddEntryChooser),
        matching: find.text(Strings.typeWater),
      ),
    );
  }

  testWidgets('AC-01.6 an empty day says "Nothing logged" and has a button '
      'that opens the chooser', (tester) async {
    await pumpApp(tester, testServices());

    expect(find.text(Strings.nothingLogged), findsOneWidget);
    await press(
      tester,
      find.descendant(
        of: find.byType(TimelineList),
        matching: find.text(Strings.add),
      ),
    );

    expect(find.byType(AddEntryChooser), findsOneWidget);
    expect(find.widgetWithText(ListTile, Strings.typeWater), findsOneWidget);
  });

  testWidgets('AC-01.6 a day with records has no such button in the list', (
    tester,
  ) async {
    await pumpApp(tester, await threeDays());

    expect(find.text(Strings.nothingLogged), findsNothing);
    expect(
      find.descendant(
        of: find.byType(TimelineList),
        matching: find.text(Strings.add),
      ),
      findsNothing,
    );
  });

  testWidgets(
    'AC-03.4 a saved entry is on the dashboard, at its place in time',
    (tester) async {
      final services = testServices();
      await drink(services, 10, 7, 200);
      await drink(services, 10, 19, 300);
      await pumpApp(tester, services);

      await openWaterForm(tester, find.byType(FloatingActionButton));
      await press(tester, find.widgetWithText(FilledButton, '500 ml'));

      expect(find.byType(DashboardScreen), findsOneWidget);
      expect(textsIn<TimelineList>(tester), [
        'Water',
        '200 ml',
        '07:00',
        'Water',
        '500 ml',
        '18:00',
        'Water',
        '300 ml',
        '19:00',
      ]);
    },
  );

  testWidgets('AC-03.4 an entry given another date is shown on that day', (
    tester,
  ) async {
    await pumpApp(tester, testServices());
    await openWaterForm(tester, find.byType(FloatingActionButton));

    // Change the form's date to yesterday, and confirm the time.
    await press(tester, find.byIcon(Icons.calendar_today_outlined).last);
    await press(tester, find.text('9'));
    await press(tester, find.text('OK'));
    await press(tester, find.byIcon(Icons.schedule));
    await press(tester, find.text('OK'));
    await press(tester, find.widgetWithText(FilledButton, '250 ml'));

    expectDay(monday, '250 ml');
  });

  testWidgets(
    'AC-01.7 tapping a timeline item opens that item\'s detail view',
    (tester) async {
      final services = testServices();
      await drink(services, 10, 7, 200);
      await drink(services, 10, 12, 500);
      await pumpApp(tester, services);

      await press(tester, onTimeline(find.text('500 ml')));

      expect(find.byType(EntryDetailScreen), findsOneWidget);
      expect(
        textsIn<EntryDetailScreen>(tester),
        containsAllInOrder(['12:00', '500 ml']),
      );
      expect(textsIn<EntryDetailScreen>(tester), isNot(contains('200 ml')));

      await press(tester, find.byType(BackButton));
      expect(find.byType(EntryDetailScreen), findsNothing);
      expect(find.text(today), findsOneWidget);
    },
  );

  testWidgets('a day with no records says "Nothing logged"', (tester) async {
    final services = testServices();
    await drink(services, 10, 8, 250);
    await pumpApp(tester, services);
    expect(find.text(Strings.nothingLogged), findsNothing);

    await previousDay(tester);

    expect(find.text(Strings.nothingLogged), findsOneWidget);
    expect(find.text('250 ml'), findsNothing);
  });

  testWidgets('another day never shows the previous day\'s records', (
    tester,
  ) async {
    await pumpApp(tester, await threeDays());

    await tester.tap(find.byTooltip(Strings.previousDay));
    // The first frame of the new day, before its records have arrived.
    await tester.pump();

    expect(find.text(monday), findsOneWidget);
    expect(find.text('250 ml'), findsNothing);
    await tester.pumpAndSettle();
  });

  testWidgets('AC-02.5 the overview figures follow an entry that is added, '
      'changed and deleted on the dashboard', (tester) async {
    final services = testServices();
    await services.targets.setWaterTarget(2000, effectiveFrom: '2026-03-01');
    await pumpApp(tester, services);
    Finder overview(String figures) => find.descendant(
      of: find.byType(OverviewPanel),
      matching: find.text(figures),
    );
    expect(overview('0 / 2,000 ml'), findsOneWidget);

    await openWaterForm(tester, find.byType(FloatingActionButton));
    await press(tester, find.widgetWithText(FilledButton, '500 ml'));
    expect(overview('500 / 2,000 ml'), findsOneWidget);

    await press(tester, onTimeline(find.text('500 ml')));
    await press(tester, find.widgetWithText(FilledButton, Strings.edit));
    await tester.enterText(
      find.widgetWithText(TextField, Strings.amountLabel),
      '330',
    );
    await tester.pumpAndSettle();
    await press(tester, find.widgetWithText(FilledButton, Strings.save));
    await press(tester, find.byType(BackButton));
    expect(overview('330 / 2,000 ml'), findsOneWidget);

    await press(tester, onTimeline(find.text('330 ml')));
    await press(tester, find.widgetWithText(OutlinedButton, Strings.delete));
    await press(
      tester,
      find.descendant(
        of: find.byType(AlertDialog),
        matching: find.text(Strings.delete),
      ),
    );
    expect(overview('0 / 2,000 ml'), findsOneWidget);
    expect(find.text(Strings.nothingLogged), findsOneWidget);
  });

  testWidgets('the timeline is in time order and follows changes', (
    tester,
  ) async {
    final services = testServices();
    await pumpApp(tester, services);
    expect(find.text(Strings.nothingLogged), findsOneWidget);

    await drink(services, 10, 12, 500);
    await drink(services, 10, 7, 330);
    await tester.pumpAndSettle();

    expect(textsIn<TimelineList>(tester), [
      'Water',
      '330 ml',
      '07:00',
      'Water',
      '500 ml',
      '12:00',
    ]);
  });

  testWidgets('AC-01.8 glucose is a graph above the timeline, marked as '
      'imported in words, not one row per reading', (tester) async {
    final services = testServices();
    await turnOffDailyChecks(services);
    // Three invented readings of this morning, and one record by hand.
    await services.glucose.importReadings([
      for (final minute in [0, 5, 10])
        fakeSample('r-$minute', DateTime.utc(2026, 3, 10, 7, minute)),
    ]);
    await drink(services, 10, 8, 250);

    await pumpApp(tester, services);

    final graph = find.byType(GlucoseDayChart);
    expect(graph, findsOneWidget);
    expect(
      find.descendant(
        of: graph,
        matching: find.text('Imported from Apple Health'),
      ),
      findsOneWidget,
    );
    expect(
      tester.getBottomLeft(graph).dy,
      lessThanOrEqualTo(tester.getTopLeft(find.byType(TimelineItemTile)).dy),
    );
    expect(textsIn<TimelineList>(tester), ['Water', '250 ml', '08:00']);
  });

  testWidgets('AC-01.8 the graph follows the day shown, and a day without '
      'readings has none', (tester) async {
    final services = testServices();
    await services.glucose.importReadings([
      fakeSample('yesterday', DateTime.utc(2026, 3, 9, 7)),
    ]);

    await pumpApp(tester, services);
    expect(find.byType(GlucoseDayChart), findsNothing);
    // Readings are not records: the timeline is still empty.
    expect(find.text(Strings.nothingLogged), findsOneWidget);

    await previousDay(tester);

    expect(find.byType(GlucoseDayChart), findsOneWidget);
    expect(find.text(Strings.nothingLogged), findsOneWidget);
  });

  testWidgets('the dashboard fits an iPhone 16 Pro with large text', (
    tester,
  ) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = testServices();
    await turnOffDailyChecks(services);
    await drink(services, 10, 8, 250);

    // Anything that does not fit fails the test by itself.
    await pumpApp(tester, services);

    expect(find.text(today), findsOneWidget);
    expect(onTimeline(find.text('250 ml')), findsOneWidget);
  });
}
