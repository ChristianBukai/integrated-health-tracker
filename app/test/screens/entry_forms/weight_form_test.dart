import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_list.dart';
import 'package:integrated_health_tracker/screens/entry_forms/add_entry_chooser.dart';
import 'package:integrated_health_tracker/screens/entry_forms/weight_form.dart';
import 'package:integrated_health_tracker/services/record_time.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_record_repositories.dart';
import '../../test_support/test_app.dart';

// All weights and times are invented test values.
void main() {
  // The clock shows 18:00 on Tuesday 10 March 2026 in Bratislava.
  const today = 'Tue, 10 Mar 2026';
  const yesterday = 'Mon, 9 Mar 2026';
  const rangeMessage = 'Enter a weight between 20 and 400 kg.';

  Future<void> press(WidgetTester tester, Finder finder) async {
    // The bottom of the form is below the edge of the test screen.
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final saveButton = find.widgetWithText(FilledButton, Strings.save);
  final weightField = find.widgetWithText(TextField, Strings.weightLabel);
  final notesField = find.widgetWithText(TextField, Strings.notesLabel);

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
        matching: find.text(Strings.typeWeight),
      ),
    );
  }

  Finder inForm(String text) =>
      find.descendant(of: find.byType(WeightForm), matching: find.text(text));

  String typedIn(WidgetTester tester, Finder field) =>
      tester.widget<TextField>(field).controller!.text;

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

  Future<List<WeightMeasurement>> stored(AppServices services) =>
      services.database.select(services.database.weightMeasurements).get();

  String enteredTimeOf(WeightMeasurement measurement) {
    final time = wallTimeOf(
      measurement.occurredAtUtc,
      measurement.utcOffsetMin,
    );
    return '${measurement.localDate} ${Strings.timeOfDay(time)}';
  }

  testWidgets('AC-03.2 a new weight from today has today\'s date and the time '
      'now, and an empty value in kg', (tester) async {
    await startForm(tester, testServices());

    expect(inForm(today), findsOneWidget);
    expect(inForm('18:00'), findsOneWidget);
    expect(typedIn(tester, weightField), isEmpty);
    expect(inForm('kg'), findsOneWidget);
  });

  testWidgets('AC-18.1 AC-03.4 a weight with a time and notes is saved and '
      'shown on the timeline', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await pickTime(tester, '07', '00');
    await tester.enterText(weightField, '80,4');
    await tester.enterText(notesField, 'Before breakfast');
    await press(tester, saveButton);

    final measurement = (await stored(services)).single;
    expect(measurement.weightKg, 80.4);
    expect(measurement.notes, 'Before breakfast');
    expect(enteredTimeOf(measurement), '2026-03-10 07:00');
    expect(find.byType(WeightForm), findsNothing);
    expect(textsIn<TimelineList>(tester), ['Weight', '80.4 kg', '07:00']);
  });

  for (final typed in ['20', '400']) {
    testWidgets('AC-18.2 a weight of $typed kg is accepted', (tester) async {
      final services = testServices();
      await startForm(tester, services);

      await tester.enterText(weightField, typed);
      await press(tester, saveButton);

      expect((await stored(services)).single.weightKg, double.parse(typed));
    });
  }

  for (final (typed, message) in [
    ('19.9', rangeMessage),
    ('400.1', rangeMessage),
    ('-80', rangeMessage),
    ('', 'This field is required.'),
    ('eighty', 'Enter a number of 0 or more.'),
  ]) {
    testWidgets('AC-18.2 a weight of "$typed" shows a message and saves '
        'nothing', (tester) async {
      final services = testServices();
      await startForm(tester, services);

      await tester.enterText(weightField, typed);
      await press(tester, saveButton);

      expect(inForm(message), findsOneWidget);
      expect(await stored(services), isEmpty);
      expect(find.byType(WeightForm), findsOneWidget);
    });
  }

  testWidgets('AC-03.3 from a past day, Save needs the time confirmed', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services, forYesterday: true);
    expect(inForm(yesterday), findsOneWidget);

    await tester.enterText(weightField, '80');
    await press(tester, saveButton);
    expect(find.text('Please confirm the time.'), findsOneWidget);
    expect(await stored(services), isEmpty);

    await pickTime(tester, '07', '30');
    await press(tester, saveButton);
    expect(enteredTimeOf((await stored(services)).single), '2026-03-09 07:30');
  });

  testWidgets('AC-03.5 leaving a partly filled form saves nothing', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);
    await tester.enterText(weightField, '80');

    await press(tester, find.byType(BackButton));

    expect(find.byType(WeightForm), findsNothing);
    expect(await stored(services), isEmpty);
    expect(find.text(Strings.nothingLogged), findsOneWidget);
  });

  testWidgets('AC-03.6 a time in the future is refused', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await pickTime(tester, '18', '06');
    await tester.enterText(weightField, '80');
    await press(tester, saveButton);

    expect(find.text("Time can't be in the future."), findsOneWidget);
    expect(await stored(services), isEmpty);
  });

  testWidgets('AC-25.4 the form closes and confirms only after the database '
      'reports success', (tester) async {
    late FakeWeightRepository weight;
    final services = testServices(
      weight: (database, clock) =>
          weight = FakeWeightRepository(database, clock),
    );
    await startForm(tester, services);
    weight.hold = Completer<void>();

    await tester.enterText(weightField, '80');
    await press(tester, saveButton);
    await press(tester, saveButton);
    await press(tester, find.byType(BackButton));

    expect(find.byType(WeightForm), findsOneWidget);
    expect(find.text(Strings.saved), findsNothing);
    expect(weight.saveCalls, 1);

    weight.hold!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(WeightForm), findsNothing);
    expect(find.text(Strings.saved), findsOneWidget);
  });

  testWidgets('AC-25.5 a failed save keeps the form open with everything '
      'entered, and can be tried again', (tester) async {
    late FakeWeightRepository weight;
    final services = testServices(
      weight: (database, clock) =>
          weight = FakeWeightRepository(database, clock),
    );
    await startForm(tester, services);
    weight.failing = true;

    await tester.enterText(weightField, '80');
    await tester.enterText(notesField, 'Before breakfast');
    await press(tester, saveButton);

    expect(find.text("Couldn't save. Please try again."), findsOneWidget);
    expect(typedIn(tester, weightField), '80');
    expect(typedIn(tester, notesField), 'Before breakfast');
    expect(find.text(Strings.saved), findsNothing);
    expect(await stored(services), isEmpty);

    weight.failing = false;
    await press(tester, saveButton);

    expect(find.byType(WeightForm), findsNothing);
    expect((await stored(services)).single.weightKg, 80);
  });

  group('in lb', () {
    Future<AppServices> poundServices() async {
      final services = testServices();
      await services.settings.update(weightUnit: 'lb');
      return services;
    }

    /// Opens the only weight on the timeline in its form.
    Future<void> edit(WidgetTester tester) async {
      await press(tester, find.text(Strings.typeWeight));
      await press(tester, find.text(Strings.edit));
    }

    testWidgets('AC-28.3 AC-18.1 176.4 lb is stored as 80.01 kg and shown as '
        '176.4 lb', (tester) async {
      final services = await poundServices();
      await startForm(tester, services);
      expect(inForm('lb'), findsOneWidget);
      expect(inForm('kg'), findsNothing);

      await tester.enterText(weightField, '176.4');
      await press(tester, saveButton);

      expect((await stored(services)).single.weightKg, 80.01);
      expect(textsIn<TimelineList>(tester), ['Weight', '176.4 lb', '18:00']);
    });

    for (final (typed, kg) in [('44.1', 20.0), ('881.8', 399.98)]) {
      testWidgets('AC-18.2 a weight of $typed lb is accepted', (tester) async {
        final services = await poundServices();
        await startForm(tester, services);

        await tester.enterText(weightField, typed);
        await press(tester, saveButton);

        expect((await stored(services)).single.weightKg, kg);
      });
    }

    for (final typed in ['44', '881.9', '-176.4']) {
      testWidgets('AC-18.2 a weight of $typed lb shows the limits in lb and '
          'saves nothing', (tester) async {
        final services = await poundServices();
        await startForm(tester, services);

        await tester.enterText(weightField, typed);
        await press(tester, saveButton);

        expect(
          inForm('Enter a weight between 44.1 and 881.8 lb.'),
          findsOneWidget,
        );
        expect(await stored(services), isEmpty);
      });
    }

    testWidgets('AC-28.2 editing shows a stored 80 kg in lb, and saving it '
        'unchanged keeps exactly 80 kg', (tester) async {
      final services = await poundServices();
      await services.weight.save(
        enteredTime: DateTime.utc(2026, 3, 10, 7),
        weightKg: 80,
      );
      await pumpApp(tester, services);
      await edit(tester);
      expect(typedIn(tester, weightField), '176.4');

      await tester.enterText(notesField, 'Before breakfast');
      await press(tester, saveButton);

      final measurement = (await stored(services)).single;
      expect(measurement.weightKg, 80);
      expect(measurement.notes, 'Before breakfast');
    });

    testWidgets('AC-28.3 a weight changed while editing is converted from '
        'lb', (tester) async {
      final services = await poundServices();
      await services.weight.save(
        enteredTime: DateTime.utc(2026, 3, 10, 7),
        weightKg: 80,
      );
      await pumpApp(tester, services);
      await edit(tester);

      await tester.enterText(weightField, '175');
      await press(tester, saveButton);

      // 175 ÷ 2.20462262 = 79.3787…
      expect((await stored(services)).single.weightKg, 79.38);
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

    expect(find.text('This field is required.'), findsOneWidget);
  });
}
