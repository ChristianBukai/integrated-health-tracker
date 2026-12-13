import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_list.dart';
import 'package:integrated_health_tracker/screens/entry_forms/add_entry_chooser.dart';
import 'package:integrated_health_tracker/screens/entry_forms/sleep_form.dart';
import 'package:integrated_health_tracker/services/record_time.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_record_repositories.dart';
import '../../test_support/fixed_clock.dart';
import '../../test_support/test_app.dart';

// All times are invented test values.
void main() {
  // The clock shows 18:00 on Tuesday 10 March 2026 in Bratislava.
  const today = 'Tue, 10 Mar 2026';
  const yesterday = 'Mon, 9 Mar 2026';
  const requiredMessage = 'This field is required.';
  const notAfterMessage = 'Wake time must be after sleep time.';
  const tooLongMessage = "Sleep can't be longer than 24 hours.";
  const overlapMessage = 'This overlaps another sleep record.';

  Future<void> press(WidgetTester tester, Finder finder) async {
    // The bottom of the form is below the edge of the test screen.
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final saveButton = find.widgetWithText(FilledButton, Strings.save);
  final notesField = find.widgetWithText(TextField, Strings.notesLabel);

  /// The field of the form with this label.
  Finder field(String label) => find.widgetWithText(InputDecorator, label);

  /// What a field of the form shows: its label, its value and any message.
  List<String> shownIn(WidgetTester tester, String label) => [
    label,
    for (final text in tester.widgetList<Text>(
      find.descendant(of: field(label), matching: find.byType(Text)),
    ))
      if (text.data case final data? when data.isNotEmpty && data != label)
        data,
  ];

  Future<void> startForm(
    WidgetTester tester,
    AppServices services, {
    bool forYesterday = false,
  }) async {
    await pumpApp(tester, services);
    if (forYesterday) {
      await press(tester, find.byTooltip(Strings.previousDay));
    }
    await press(tester, find.byType(FloatingActionButton));
    await press(
      tester,
      find.descendant(
        of: find.byType(AddEntryChooser),
        matching: find.text(Strings.typeSleep),
      ),
    );
  }

  /// Sets the sleep time or the wake time through the time picker.
  Future<void> pickTime(
    WidgetTester tester,
    String label,
    String hour,
    String minute,
  ) async {
    await press(tester, field(label));
    await press(tester, find.byIcon(Icons.keyboard_outlined));
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.first, hour);
    await tester.enterText(fields.last, minute);
    await press(tester, find.text('OK'));
  }

  Future<void> pickDate(WidgetTester tester, String label, int day) async {
    await press(tester, field(label));
    await press(
      tester,
      find.descendant(
        of: find.byType(DatePickerDialog),
        matching: find.text('$day'),
      ),
    );
    await press(tester, find.text('OK'));
  }

  Future<void> sleepTime(WidgetTester tester, String hour, String minute) =>
      pickTime(tester, Strings.sleepTimeLabel, hour, minute);

  Future<void> wakeTime(WidgetTester tester, String hour, String minute) =>
      pickTime(tester, Strings.wakeTimeLabel, hour, minute);

  Future<List<SleepRecord>> stored(AppServices services) =>
      services.database.select(services.database.sleepRecords).get();

  String spanOf(SleepRecord record) {
    final start = wallTimeOf(record.occurredAtUtc, record.utcOffsetMin);
    final end = wallTimeOf(record.endUtc, record.endUtcOffsetMin);
    return '${localDateOf(start)} ${Strings.timeOfDay(start)} to '
        '${localDateOf(end)} ${Strings.timeOfDay(end)}';
  }

  testWidgets('AC-03.2 a new record from today ends today at the time now, and '
      'has no sleep time yet', (tester) async {
    final clock = FixedClock(nowUtc: DateTime.utc(2026, 3, 10, 17, 0, 42));
    await startForm(tester, testServices(clock: clock));

    expect(shownIn(tester, Strings.wakeDateLabel), ['Wake date', today]);
    expect(shownIn(tester, Strings.wakeTimeLabel), ['Wake time', '18:00']);
    expect(shownIn(tester, Strings.sleepDateLabel), ['Sleep date', yesterday]);
    expect(shownIn(tester, Strings.sleepTimeLabel), ['Sleep time']);
  });

  testWidgets('AC-17.1 AC-03.4 from 23:00 to 07:00 is saved as 8 h 0 min and '
      'shown on the wake-up day', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await wakeTime(tester, '07', '00');
    await sleepTime(tester, '23', '00');
    expect(shownIn(tester, Strings.sleepDateLabel), ['Sleep date', yesterday]);
    await press(tester, saveButton);

    final record = (await stored(services)).single;
    expect(spanOf(record), '2026-03-09 23:00 to 2026-03-10 07:00');
    expect(record.localDate, '2026-03-10');
    expect(find.byType(SleepForm), findsNothing);
    expect(textsIn<TimelineList>(tester), [
      'Sleep',
      '23:00 – 07:00 · 8 h 0 min',
      '07:00',
    ]);
  });

  testWidgets('AC-17.1 a sleep time earlier in the day than the wake time is '
      'on the same day', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await sleepTime(tester, '00', '15');
    expect(shownIn(tester, Strings.sleepDateLabel), ['Sleep date', today]);
    await wakeTime(tester, '07', '00');
    expect(shownIn(tester, Strings.sleepDateLabel), ['Sleep date', today]);
    await press(tester, saveButton);

    expect(
      spanOf((await stored(services)).single),
      '2026-03-10 00:15 to 2026-03-10 07:00',
    );
  });

  testWidgets('AC-17.1 a sleep date the user chose stays when the times are '
      'set', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    // The date already shown, confirmed.
    await pickDate(tester, Strings.sleepDateLabel, 9);
    await sleepTime(tester, '10', '00');
    await wakeTime(tester, '11', '00');
    expect(shownIn(tester, Strings.sleepDateLabel), ['Sleep date', yesterday]);
    await press(tester, saveButton);
    expect(find.text(tooLongMessage), findsOneWidget);
    expect(await stored(services), isEmpty);

    await pickDate(tester, Strings.sleepDateLabel, 10);
    await press(tester, saveButton);

    expect(
      spanOf((await stored(services)).single),
      '2026-03-10 10:00 to 2026-03-10 11:00',
    );
  });

  testWidgets('AC-17.2 a wake time that is not after the sleep time is '
      'refused', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await wakeTime(tester, '07', '00');
    await sleepTime(tester, '07', '00');
    await press(tester, saveButton);

    expect(shownIn(tester, Strings.wakeTimeLabel), [
      'Wake time',
      '07:00',
      notAfterMessage,
    ]);
    expect(find.byType(SleepForm), findsOneWidget);
    expect(await stored(services), isEmpty);

    // Changing the sleep time takes the message away.
    await sleepTime(tester, '06', '00');
    expect(find.text(notAfterMessage), findsNothing);
  });

  testWidgets('AC-17.2 a sleep longer than 24 hours is refused', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);

    await pickDate(tester, Strings.sleepDateLabel, 8);
    await sleepTime(tester, '06', '59');
    await wakeTime(tester, '07', '00');
    await press(tester, saveButton);

    expect(find.text(tooLongMessage), findsOneWidget);
    expect(await stored(services), isEmpty);
  });

  testWidgets('SPEC 10.1 a record without a sleep time is not saved', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);

    await press(tester, saveButton);

    expect(shownIn(tester, Strings.sleepTimeLabel), [
      'Sleep time',
      requiredMessage,
    ]);
    expect(await stored(services), isEmpty);

    await sleepTime(tester, '13', '00');
    expect(find.text(requiredMessage), findsNothing);
  });

  testWidgets('AC-17.4 a record that overlaps another is refused, and one that '
      'only touches it is saved', (tester) async {
    final services = testServices();
    await services.sleep.save(
      enteredStart: DateTime.utc(2026, 3, 9, 23),
      enteredEnd: DateTime.utc(2026, 3, 10, 7),
    );
    await startForm(tester, services);

    await sleepTime(tester, '06', '30');
    await wakeTime(tester, '09', '00');
    await press(tester, saveButton);

    expect(shownIn(tester, Strings.wakeTimeLabel), [
      'Wake time',
      '09:00',
      overlapMessage,
    ]);
    expect(find.byType(SleepForm), findsOneWidget);
    expect(await stored(services), hasLength(1));

    await sleepTime(tester, '07', '00');
    expect(find.text(overlapMessage), findsNothing);
    await press(tester, saveButton);

    expect(find.byType(SleepForm), findsNothing);
    expect(await stored(services), hasLength(2));
  });

  testWidgets('AC-17.5 notes are saved with the record', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await wakeTime(tester, '07', '00');
    await sleepTime(tester, '23', '00');
    await tester.enterText(notesField, 'Window open');
    await press(tester, saveButton);

    expect((await stored(services)).single.notes, 'Window open');
  });

  testWidgets('AC-17.5 notes over 500 characters are refused', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await sleepTime(tester, '23', '00');
    await tester.enterText(notesField, 'n' * 501);
    await press(tester, saveButton);

    expect(find.text('Keep notes under 500 characters.'), findsOneWidget);
    expect(await stored(services), isEmpty);
  });

  testWidgets('AC-03.3 from a past day, Save needs the wake time confirmed', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services, forYesterday: true);
    expect(shownIn(tester, Strings.wakeDateLabel), ['Wake date', yesterday]);

    await sleepTime(tester, '13', '00');
    await press(tester, saveButton);

    expect(find.text('Please confirm the time.'), findsOneWidget);
    expect(await stored(services), isEmpty);

    await wakeTime(tester, '14', '00');
    await press(tester, saveButton);

    expect(
      spanOf((await stored(services)).single),
      '2026-03-09 13:00 to 2026-03-09 14:00',
    );
    // The dashboard stays on the wake-up day.
    expect(find.text(yesterday), findsOneWidget);
  });

  testWidgets('AC-03.5 leaving a partly filled form saves nothing', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);
    await sleepTime(tester, '13', '00');

    await press(tester, find.byType(BackButton));

    expect(find.byType(SleepForm), findsNothing);
    expect(await stored(services), isEmpty);
    expect(find.text(Strings.nothingLogged), findsOneWidget);
  });

  testWidgets('AC-03.6 a wake time in the future is refused', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await sleepTime(tester, '13', '00');
    await wakeTime(tester, '18', '06');
    await press(tester, saveButton);

    expect(find.text("Time can't be in the future."), findsOneWidget);
    expect(await stored(services), isEmpty);
  });

  testWidgets('AC-25.4 the form closes and confirms only after the database '
      'reports success', (tester) async {
    late FakeSleepRepository sleep;
    final services = testServices(
      sleep: (database, clock) => sleep = FakeSleepRepository(database, clock),
    );
    await startForm(tester, services);
    sleep.hold = Completer<void>();

    await sleepTime(tester, '13', '00');
    await press(tester, saveButton);
    await press(tester, saveButton);
    await press(tester, find.byType(BackButton));
    // The fields are off while saving.
    await press(tester, field(Strings.sleepTimeLabel));

    expect(find.byType(TimePickerDialog), findsNothing);
    expect(find.byType(SleepForm), findsOneWidget);
    expect(find.text(Strings.saved), findsNothing);
    expect(sleep.saveCalls, 1);

    sleep.hold!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(SleepForm), findsNothing);
    expect(find.text(Strings.saved), findsOneWidget);
  });

  testWidgets('AC-25.5 a failed save keeps the form open with everything '
      'entered, and can be tried again', (tester) async {
    late FakeSleepRepository sleep;
    final services = testServices(
      sleep: (database, clock) => sleep = FakeSleepRepository(database, clock),
    );
    await startForm(tester, services);
    sleep.failing = true;

    await sleepTime(tester, '23', '00');
    await wakeTime(tester, '07', '00');
    await tester.enterText(notesField, 'Window open');
    await press(tester, saveButton);

    expect(find.text("Couldn't save. Please try again."), findsOneWidget);
    expect(shownIn(tester, Strings.sleepTimeLabel), ['Sleep time', '23:00']);
    expect(shownIn(tester, Strings.wakeTimeLabel), ['Wake time', '07:00']);
    expect(
      tester.widget<TextField>(notesField).controller!.text,
      'Window open',
    );
    expect(find.text(Strings.saved), findsNothing);
    expect(await stored(services), isEmpty);

    sleep.failing = false;
    await press(tester, saveButton);

    expect(find.byType(SleepForm), findsNothing);
    expect(await stored(services), hasLength(1));
  });

  group('changing a saved record', () {
    /// Opens the app and the edit form of today's only sleep.
    Future<void> startEdit(WidgetTester tester, AppServices services) async {
      await pumpApp(tester, services);
      await press(tester, find.text(Strings.typeSleep));
      await press(tester, find.widgetWithText(FilledButton, Strings.edit));
    }

    testWidgets('AC-17.4 a record does not overlap itself', (tester) async {
      final services = testServices();
      await services.sleep.save(
        enteredStart: DateTime.utc(2026, 3, 9, 23),
        enteredEnd: DateTime.utc(2026, 3, 10, 7),
      );
      await startEdit(tester, services);

      await wakeTime(tester, '07', '30');
      await press(tester, saveButton);

      expect(find.byType(SleepForm), findsNothing);
      expect(
        spanOf((await stored(services)).single),
        '2026-03-09 23:00 to 2026-03-10 07:30',
      );
    });

    testWidgets('AC-17.4 changing a record into another one is refused', (
      tester,
    ) async {
      final services = testServices();
      // On the day before, so that today has one sleep only.
      await services.sleep.save(
        enteredStart: DateTime.utc(2026, 3, 9, 13),
        enteredEnd: DateTime.utc(2026, 3, 9, 14),
      );
      await services.sleep.save(
        enteredStart: DateTime.utc(2026, 3, 9, 23),
        enteredEnd: DateTime.utc(2026, 3, 10, 7),
      );
      final before = await stored(services);
      await startEdit(tester, services);

      await sleepTime(tester, '13', '30');
      await press(tester, saveButton);

      expect(find.text(overlapMessage), findsOneWidget);
      expect(await stored(services), before);
    });

    testWidgets('AC-26.1 after travelling, unchanged times are kept and do not '
        'cause a message', (tester) async {
      final clock = FixedClock();
      final services = testServices(clock: clock);
      // 17:00 to 18:00, which is now, in Bratislava.
      final saved = await services.sleep.save(
        enteredStart: DateTime.utc(2026, 3, 10, 17),
        enteredEnd: DateTime.utc(2026, 3, 10, 18),
      );
      await pumpApp(tester, services);
      await press(tester, find.text(Strings.typeSleep));
      // In London it is only 17:00.
      clock.zone = TestZone.london;
      await press(tester, find.widgetWithText(FilledButton, Strings.edit));

      await tester.enterText(notesField, 'On the train');
      await press(tester, saveButton);

      expect(find.byType(SleepForm), findsNothing);
      final after = (await stored(services)).single;
      expect(after.notes, 'On the train');
      expect(after.occurredAtUtc, saved.occurredAtUtc);
      expect(after.endUtc, saved.endUtc);
    });
  });

  testWidgets('the form fits an iPhone 16 Pro with large text', (tester) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Anything that does not fit fails the test by itself.
    await startForm(tester, testServices());
    await press(tester, saveButton);

    expect(find.text(requiredMessage), findsOneWidget);
  });
}
