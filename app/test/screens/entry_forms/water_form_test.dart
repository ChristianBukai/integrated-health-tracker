import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/screens/entry_forms/add_entry_chooser.dart';
import 'package:integrated_health_tracker/screens/entry_forms/water_form.dart';
import 'package:integrated_health_tracker/services/record_time.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_water_repository.dart';
import '../../test_support/fixed_clock.dart';
import '../../test_support/test_app.dart';

void main() {
  // The clock shows 18:00 on Tuesday 10 March 2026 in Bratislava.
  const today = 'Tue, 10 Mar 2026';
  const yesterday = 'Mon, 9 Mar 2026';
  const amountMessage = 'Enter an amount between 0 and 5,000 ml.';
  const futureMessage = "Time can't be in the future.";
  const confirmMessage = 'Please confirm the time.';
  const failedMessage = "Couldn't save. Please try again.";

  Future<void> press(WidgetTester tester, Finder finder) async {
    // The bottom of the form is below the edge of the test screen.
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final addButton = find.byType(FloatingActionButton);
  final saveButton = find.widgetWithText(FilledButton, Strings.save);
  final amountField = find.widgetWithText(TextField, Strings.waterOtherAmount);
  final notesField = find.widgetWithText(TextField, Strings.notesLabel);

  Finder quickButton(String amount) =>
      find.widgetWithText(FilledButton, amount);

  Future<void> openForm(WidgetTester tester) async {
    await press(tester, addButton);
    await press(
      tester,
      find.descendant(
        of: find.byType(AddEntryChooser),
        matching: find.text(Strings.typeWater),
      ),
    );
  }

  /// Opens the app on [services] and goes to the water form, from today or from
  /// the day before.
  Future<void> startForm(
    WidgetTester tester,
    AppServices services, {
    bool forYesterday = false,
  }) async {
    await pumpApp(tester, services);
    if (forYesterday) {
      await press(tester, find.byTooltip(Strings.previousDay));
    }
    await openForm(tester);
  }

  /// What the date or time field shows.
  Finder inForm(String text) =>
      find.descendant(of: find.byType(WaterForm), matching: find.text(text));

  /// Picks a time in the time picker, by typing it.
  Future<void> pickTime(WidgetTester tester, String hour, String minute) async {
    await press(tester, find.byIcon(Icons.schedule));
    await press(tester, find.byIcon(Icons.keyboard_outlined));
    final fields = find.descendant(
      of: find.byType(TimePickerDialog),
      matching: find.byType(TextField),
    );
    await tester.enterText(fields.first, hour);
    await tester.enterText(fields.last, minute);
    await press(tester, find.text('OK'));
  }

  Future<List<WaterIntake>> stored(AppServices services) =>
      services.database.select(services.database.waterIntakes).get();

  /// Date and time of an entry, as the user entered them.
  String enteredTimeOf(WaterIntake entry) {
    final time = wallTimeOf(entry.occurredAtUtc, entry.utcOffsetMin);
    return '${entry.localDate} ${Strings.timeOfDay(time)}';
  }

  testWidgets('AC-03.2 a new entry from today has today\'s date and the time '
      'now', (tester) async {
    await startForm(tester, testServices());

    expect(inForm(today), findsOneWidget);
    expect(inForm('18:00'), findsOneWidget);
  });

  testWidgets('AC-03.3 from a past day the date is that day, and Save needs '
      'the time confirmed', (tester) async {
    final services = testServices();
    await startForm(tester, services, forYesterday: true);
    expect(inForm(yesterday), findsOneWidget);

    await tester.enterText(amountField, '300');
    await press(tester, saveButton);

    expect(find.text(confirmMessage), findsOneWidget);
    expect(await stored(services), isEmpty);
    expect(find.byType(WaterForm), findsOneWidget);
  });

  testWidgets('AC-03.3 a quick amount on a past day needs the time confirmed '
      'too', (tester) async {
    final services = testServices();
    await startForm(tester, services, forYesterday: true);

    await press(tester, quickButton('250 ml'));

    expect(find.text(confirmMessage), findsOneWidget);
    expect(await stored(services), isEmpty);
  });

  testWidgets('AC-03.3 confirming the time with OK lets the entry be saved', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services, forYesterday: true);
    await press(tester, quickButton('250 ml'));

    await press(tester, find.byIcon(Icons.schedule));
    await press(tester, find.text('OK'));
    expect(find.text(confirmMessage), findsNothing);
    await press(tester, quickButton('250 ml'));

    expect(enteredTimeOf((await stored(services)).single), '2026-03-09 18:00');
    expect(find.byType(WaterForm), findsNothing);
  });

  testWidgets('AC-03.3 a time the user set is the one saved', (tester) async {
    final services = testServices();
    await startForm(tester, services, forYesterday: true);

    await pickTime(tester, '07', '30');
    await tester.enterText(amountField, '300');
    await press(tester, saveButton);

    expect(enteredTimeOf((await stored(services)).single), '2026-03-09 07:30');
  });

  testWidgets('AC-03.3 cancelling the time picker confirms nothing', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services, forYesterday: true);

    await press(tester, find.byIcon(Icons.schedule));
    await press(tester, find.text('Cancel'));
    await press(tester, quickButton('250 ml'));

    expect(find.text(confirmMessage), findsOneWidget);
    expect(await stored(services), isEmpty);
  });

  testWidgets('AC-03.3 a date changed away from today needs the time confirmed '
      'as well', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await press(tester, find.byIcon(Icons.calendar_today_outlined).last);
    await press(tester, find.text('9'));
    await press(tester, find.text('OK'));
    expect(inForm(yesterday), findsOneWidget);
    await press(tester, quickButton('500 ml'));

    expect(find.text(confirmMessage), findsOneWidget);
    expect(await stored(services), isEmpty);
  });

  testWidgets('AC-03.5 leaving a partly filled form saves nothing', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);
    await tester.enterText(amountField, '300');
    await pickTime(tester, '07', '30');

    await press(tester, find.byType(BackButton));

    expect(find.byType(WaterForm), findsNothing);
    expect(await stored(services), isEmpty);
    expect(find.text(Strings.nothingLogged), findsOneWidget);
    expect(find.text(Strings.saved), findsNothing);
  });

  testWidgets('AC-03.6 a time in the future is refused with a message next to '
      'the time', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await pickTime(tester, '18', '06');
    await tester.enterText(amountField, '300');
    await press(tester, saveButton);

    final timeField = find.ancestor(
      of: find.text(Strings.timeLabel),
      matching: find.byType(InputDecorator),
    );
    expect(
      find.descendant(of: timeField, matching: find.text(futureMessage)),
      findsOneWidget,
    );
    expect(await stored(services), isEmpty);
    expect(find.byType(WaterForm), findsOneWidget);
  });

  testWidgets('AC-03.6 a quick amount with a future time is refused too', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);

    await pickTime(tester, '19', '00');
    await press(tester, quickButton('250 ml'));

    expect(find.text(futureMessage), findsOneWidget);
    expect(await stored(services), isEmpty);
  });

  testWidgets('AC-03.6 five minutes ahead is still accepted', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await pickTime(tester, '18', '05');
    await press(tester, quickButton('250 ml'));

    expect(enteredTimeOf((await stored(services)).single), '2026-03-10 18:05');
  });

  for (final amount in [250, 500]) {
    testWidgets('AC-16.1 one tap on $amount ml saves it at once', (
      tester,
    ) async {
      final clock = FixedClock();
      final services = testServices(clock: clock);
      await startForm(tester, services);

      await press(tester, quickButton('$amount ml'));

      final entry = (await stored(services)).single;
      expect(entry.amountMl, amount);
      expect(entry.occurredAtUtc, clock.nowUtc.millisecondsSinceEpoch);
      expect(entry.localDate, '2026-03-10');
      expect(find.byType(WaterForm), findsNothing);
    });
  }

  testWidgets('AC-16.1 a quick amount gets the time of the tap, not the time '
      'the form was opened', (tester) async {
    final clock = FixedClock();
    final services = testServices(clock: clock);
    await startForm(tester, services);

    clock.nowUtc = DateTime.utc(2026, 3, 10, 17, 12);
    await press(tester, quickButton('250 ml'));

    expect(enteredTimeOf((await stored(services)).single), '2026-03-10 18:12');
  });

  testWidgets('AC-16.2 a typed amount is saved, at the time shown', (
    tester,
  ) async {
    final clock = FixedClock();
    final services = testServices(clock: clock);
    await startForm(tester, services);

    clock.nowUtc = DateTime.utc(2026, 3, 10, 17, 12);
    await tester.enterText(amountField, '330');
    await press(tester, saveButton);

    final entry = (await stored(services)).single;
    expect(entry.amountMl, 330);
    expect(enteredTimeOf(entry), '2026-03-10 18:00');
    expect(find.byType(WaterForm), findsNothing);
  });

  for (final (text, amountMl) in [('5000', 5000), ('1', 1), ('250,5', 251)]) {
    testWidgets('AC-16.2 "$text" is saved as $amountMl ml', (tester) async {
      final services = testServices();
      await startForm(tester, services);

      await tester.enterText(amountField, text);
      await press(tester, saveButton);

      expect((await stored(services)).single.amountMl, amountMl);
    });
  }

  for (final text in ['0', '5001', '-250']) {
    testWidgets('AC-16.2 "$text" shows the range message and saves nothing', (
      tester,
    ) async {
      final services = testServices();
      await startForm(tester, services);

      await tester.enterText(amountField, text);
      await press(tester, saveButton);

      expect(find.text(amountMessage), findsOneWidget);
      expect(await stored(services), isEmpty);
      expect(find.byType(WaterForm), findsOneWidget);
    });
  }

  testWidgets('AC-16.2 an empty amount is required, and the message goes when '
      'the user types', (tester) async {
    await startForm(tester, testServices());

    await press(tester, saveButton);
    expect(find.text('This field is required.'), findsOneWidget);

    await tester.enterText(amountField, '3');
    await tester.pumpAndSettle();
    expect(find.text('This field is required.'), findsNothing);
  });

  testWidgets('SPEC 9.1 notes are saved with a typed amount, trimmed', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);

    await tester.enterText(amountField, '330');
    await tester.enterText(notesField, '  After a walk  ');
    await press(tester, saveButton);

    expect((await stored(services)).single.notes, 'After a walk');
  });

  testWidgets('SPEC 9.1 notes typed before a quick amount are saved with it', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);

    await tester.enterText(notesField, 'With lunch');
    await press(tester, quickButton('250 ml'));

    final entry = (await stored(services)).single;
    expect(entry.amountMl, 250);
    expect(entry.notes, 'With lunch');
  });

  testWidgets('SPEC 9.1 notes are optional: blank text is stored as none', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);

    await tester.enterText(notesField, '   ');
    await press(tester, quickButton('250 ml'));

    expect((await stored(services)).single.notes, isNull);
  });

  testWidgets('SPEC 10.1 notes over 500 characters are refused, also for a '
      'quick amount', (tester) async {
    const message = 'Keep notes under 500 characters.';
    final services = testServices();
    await startForm(tester, services);

    await tester.enterText(notesField, 'n' * 501);
    await press(tester, quickButton('250 ml'));
    expect(find.text(message), findsOneWidget);
    await tester.enterText(amountField, '330');
    await press(tester, saveButton);
    expect(find.text(message), findsOneWidget);
    expect(await stored(services), isEmpty);
    expect(find.byType(WaterForm), findsOneWidget);

    await tester.enterText(notesField, 'n' * 500);
    await tester.pumpAndSettle();
    expect(find.text(message), findsNothing);
    await press(tester, saveButton);
    expect((await stored(services)).single.notes, 'n' * 500);
  });

  testWidgets('AC-25.4 the form closes and confirms only after the database '
      'reports success', (tester) async {
    late FakeWaterRepository water;
    final services = testServices(
      water: (database, clock) => water = FakeWaterRepository(database, clock),
    );
    await startForm(tester, services);
    water.hold = Completer<void>();

    await tester.enterText(amountField, '330');
    await press(tester, saveButton);

    // The database has not answered yet.
    expect(find.byType(WaterForm), findsOneWidget);
    expect(find.text(Strings.saved), findsNothing);
    // Neither another tap nor "back" gets in the way.
    await press(tester, saveButton);
    await press(tester, quickButton('250 ml'));
    await press(tester, find.byType(BackButton));
    expect(find.byType(WaterForm), findsOneWidget);
    expect(water.saveCalls, 1);

    water.hold!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(WaterForm), findsNothing);
    expect(find.text(Strings.saved), findsOneWidget);
    expect((await stored(services)).single.amountMl, 330);
  });

  testWidgets(
    'AC-25.5 a failed save keeps the form open with everything typed, '
    'and can be tried again',
    (tester) async {
      late FakeWaterRepository water;
      final services = testServices(
        water: (database, clock) =>
            water = FakeWaterRepository(database, clock),
      );
      await startForm(tester, services, forYesterday: true);
      water.failing = true;

      await pickTime(tester, '07', '30');
      await tester.enterText(amountField, '330');
      await tester.enterText(notesField, 'After a walk');
      await press(tester, saveButton);

      expect(find.text(failedMessage), findsOneWidget);
      expect(find.byType(WaterForm), findsOneWidget);
      expect(inForm(yesterday), findsOneWidget);
      expect(inForm('07:30'), findsOneWidget);
      expect(inForm('330'), findsOneWidget);
      expect(inForm('After a walk'), findsOneWidget);
      expect(find.text(Strings.saved), findsNothing);
      expect(await stored(services), isEmpty);

      water.failing = false;
      await press(tester, saveButton);

      expect(find.byType(WaterForm), findsNothing);
      expect(
        enteredTimeOf((await stored(services)).single),
        '2026-03-09 07:30',
      );
    },
  );

  group('in fl oz', () {
    Future<AppServices> ounceServices() async {
      final services = testServices();
      await services.settings.update(waterUnit: 'fl_oz');
      return services;
    }

    String typedIn(WidgetTester tester, Finder field) =>
        tester.widget<TextField>(field).controller!.text;

    /// Saves [amountMl], opens the app and opens that entry in its form.
    Future<AppServices> editEntry(WidgetTester tester, int amountMl) async {
      final services = await ounceServices();
      await services.water.save(
        enteredTime: DateTime.utc(2026, 3, 10, 8),
        amountMl: amountMl,
      );
      await pumpApp(tester, services);
      await press(tester, find.text('08:00'));
      await press(tester, find.text(Strings.edit));
      return services;
    }

    testWidgets('AC-28.4 the quick amounts are labelled in fl oz and still '
        'store 250 ml and 500 ml', (tester) async {
      final services = await ounceServices();
      await startForm(tester, services);
      expect(quickButton('8.5 fl oz'), findsOneWidget);
      expect(inForm('fl oz'), findsOneWidget);

      await press(tester, quickButton('16.9 fl oz'));

      expect((await stored(services)).single.amountMl, 500);
    });

    testWidgets('AC-28.4 a typed amount is stored as whole ml', (tester) async {
      final services = await ounceServices();
      await startForm(tester, services);

      await tester.enterText(amountField, '8,5');
      await press(tester, saveButton);

      // 8.5 × 29.5735295625 = 251.37…
      expect((await stored(services)).single.amountMl, 251);
    });

    testWidgets('AC-16.2 the limit of 5,000 ml is checked after converting '
        'from fl oz', (tester) async {
      final services = await ounceServices();
      await startForm(tester, services);

      // 169.1 fl oz are 5,001 ml.
      await tester.enterText(amountField, '169.1');
      await press(tester, saveButton);

      expect(inForm(amountMessage), findsOneWidget);
      expect(await stored(services), isEmpty);

      await tester.enterText(amountField, '169');
      await press(tester, saveButton);

      expect((await stored(services)).single.amountMl, 4998);
    });

    // 250 ml reads as 8.5 fl oz, which would convert back to 251 ml. 1 ml
    // reads as 0.0 fl oz, and 5,000 ml as 169.1 fl oz, which are over the
    // limit when converted back.
    for (final (amountMl, shown) in [(250, '8.5'), (1, '0'), (5000, '169.1')]) {
      testWidgets('AC-28.4 editing $amountMl ml and saving it unchanged keeps '
          'the stored amount', (tester) async {
        final services = await editEntry(tester, amountMl);
        final field = find.widgetWithText(TextField, Strings.amountLabel);
        expect(typedIn(tester, field), shown);

        await tester.enterText(notesField, 'With lunch');
        await press(tester, saveButton);

        final entry = (await stored(services)).single;
        expect(entry.amountMl, amountMl);
        expect(entry.notes, 'With lunch');
      });
    }

    testWidgets('AC-28.4 an amount changed while editing is converted from fl '
        'oz', (tester) async {
      final services = await editEntry(tester, 250);

      await tester.enterText(
        find.widgetWithText(TextField, Strings.amountLabel),
        '10',
      );
      await press(tester, saveButton);

      // 10 × 29.5735295625 = 295.7…
      expect((await stored(services)).single.amountMl, 296);
    });
  });

  testWidgets('the form fits an iPhone 16 Pro with large text', (tester) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    final services = testServices();

    // Anything that does not fit fails the test by itself.
    await startForm(tester, services, forYesterday: true);
    await press(tester, quickButton('250 ml'));

    expect(find.text(confirmMessage), findsOneWidget);
  });
}
