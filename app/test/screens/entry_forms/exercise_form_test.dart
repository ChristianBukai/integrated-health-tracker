import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/screens/dashboard/timeline_list.dart';
import 'package:integrated_health_tracker/screens/entry_forms/add_entry_chooser.dart';
import 'package:integrated_health_tracker/screens/entry_forms/exercise_form.dart';
import 'package:integrated_health_tracker/services/record_time.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_record_repositories.dart';
import '../../test_support/test_app.dart';

// All names and times are invented test values.
void main() {
  // The clock shows 18:00 on Tuesday 10 March 2026 in Bratislava.
  const today = 'Tue, 10 Mar 2026';
  const yesterday = 'Mon, 9 Mar 2026';
  const durationMessage = 'Enter a duration between 1 and 600 minutes.';
  const requiredMessage = 'This field is required.';

  Future<void> press(WidgetTester tester, Finder finder) async {
    // The bottom of the form is below the edge of the test screen.
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  final saveButton = find.widgetWithText(FilledButton, Strings.save);
  final nameField = find.widgetWithText(TextField, Strings.customNameLabel);
  final durationField = find.widgetWithText(TextField, Strings.durationLabel);
  final notesField = find.widgetWithText(TextField, Strings.notesLabel);

  Finder chip(String name) => find.widgetWithText(ChoiceChip, name);

  bool isChosen(WidgetTester tester, String name) =>
      tester.widget<ChoiceChip>(chip(name)).selected;

  /// Opens the app on [services] and goes to the exercise form, from today or
  /// from the day before.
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
        matching: find.text(Strings.typeExercise),
      ),
    );
  }

  Finder inForm(String text) =>
      find.descendant(of: find.byType(ExerciseForm), matching: find.text(text));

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

  /// Fills in what is required.
  Future<void> fill(WidgetTester tester, {String duration = '45'}) async {
    await press(tester, chip('Cardio'));
    await tester.enterText(durationField, duration);
  }

  Future<List<ExerciseSession>> stored(AppServices services) =>
      services.database.select(services.database.exerciseSessions).get();

  String enteredTimeOf(ExerciseSession session) {
    final time = wallTimeOf(session.occurredAtUtc, session.utcOffsetMin);
    return '${session.localDate} ${Strings.timeOfDay(time)}';
  }

  testWidgets('AC-03.2 a new session from today has today\'s date and the time '
      'now, and nothing chosen', (tester) async {
    await startForm(tester, testServices());

    expect(inForm(today), findsOneWidget);
    expect(inForm('18:00'), findsOneWidget);
    expect(inForm('Start time'), findsOneWidget);
    for (final name in [...Strings.activityTypes.values, 'Low', 'High']) {
      expect(isChosen(tester, name), isFalse, reason: name);
    }
    expect(typedIn(tester, durationField), isEmpty);
  });

  testWidgets('AC-15.1 the four activity types and three intensities are '
      'offered', (tester) async {
    await startForm(tester, testServices());

    final chips = tester.widgetList<ChoiceChip>(find.byType(ChoiceChip));

    expect(
      [for (final chip in chips) (chip.label as Text).data],
      ['Gym/strength', 'Cardio', 'Walking', 'Other', 'Low', 'Moderate', 'High'],
    );
  });

  testWidgets(
    'AC-15.1 AC-03.4 a session with everything filled in is saved and '
    'shown on the timeline',
    (tester) async {
      final services = testServices();
      await startForm(tester, services);

      await pickTime(tester, '07', '15');
      await press(tester, chip('Gym/strength'));
      await tester.enterText(nameField, 'Test routine');
      await tester.enterText(durationField, '60');
      await press(tester, chip('Moderate'));
      await tester.enterText(notesField, 'Before work');
      await press(tester, saveButton);

      final session = (await stored(services)).single;
      expect(session.activityType, 'strength');
      expect(session.customName, 'Test routine');
      expect(session.durationMin, 60);
      expect(session.intensity, 'moderate');
      expect(session.notes, 'Before work');
      expect(enteredTimeOf(session), '2026-03-10 07:15');
      expect(find.byType(ExerciseForm), findsNothing);
      expect(textsIn<TimelineList>(tester), [
        'Exercise',
        'Test routine · 1 h 0 min',
        '07:15',
      ]);
    },
  );

  testWidgets('AC-15.1 name, intensity and notes are optional, and a chosen '
      'intensity can be taken away', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await fill(tester);
    await press(tester, chip('Low'));
    await press(tester, chip('High'));
    expect(isChosen(tester, 'Low'), isFalse);
    expect(isChosen(tester, 'High'), isTrue);
    await press(tester, chip('High'));
    expect(isChosen(tester, 'High'), isFalse);
    // The required choice stays when tapped again.
    await press(tester, chip('Cardio'));
    expect(isChosen(tester, 'Cardio'), isTrue);
    await press(tester, saveButton);

    final session = (await stored(services)).single;
    expect(session.activityType, 'cardio');
    expect(session.durationMin, 45);
    expect(session.customName, isNull);
    expect(session.intensity, isNull);
    expect(session.notes, isNull);
  });

  testWidgets('AC-15.1 a session without an activity type is not saved', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);

    await tester.enterText(durationField, '45');
    await press(tester, saveButton);

    expect(inForm(requiredMessage), findsOneWidget);
    expect(await stored(services), isEmpty);

    await press(tester, chip('Walking'));
    expect(inForm(requiredMessage), findsNothing);
  });

  for (final duration in ['1', '600']) {
    testWidgets('AC-15.2 a duration of $duration minutes is accepted', (
      tester,
    ) async {
      final services = testServices();
      await startForm(tester, services);

      await fill(tester, duration: duration);
      await press(tester, saveButton);

      expect((await stored(services)).single.durationMin, int.parse(duration));
    });
  }

  for (final duration in ['0', '601', '-5', '30.5']) {
    testWidgets('AC-15.2 a duration of "$duration" shows the range message and '
        'saves nothing', (tester) async {
      final services = testServices();
      await startForm(tester, services);

      await fill(tester, duration: duration);
      await press(tester, saveButton);

      expect(inForm(durationMessage), findsOneWidget);
      expect(await stored(services), isEmpty);
      expect(find.byType(ExerciseForm), findsOneWidget);
    });
  }

  testWidgets('SPEC 10.1 an empty duration is required', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await press(tester, chip('Cardio'));
    await press(tester, saveButton);

    expect(inForm(requiredMessage), findsOneWidget);
    expect(await stored(services), isEmpty);
  });

  testWidgets('SPEC 10.1 a name over 100 characters is refused', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services);

    await fill(tester);
    await tester.enterText(nameField, 'n' * 101);
    await press(tester, saveButton);

    expect(find.text('Keep it under 100 characters.'), findsOneWidget);
    expect(await stored(services), isEmpty);
  });

  testWidgets('AC-03.3 from a past day, Save needs the time confirmed', (
    tester,
  ) async {
    final services = testServices();
    await startForm(tester, services, forYesterday: true);
    expect(inForm(yesterday), findsOneWidget);

    await fill(tester);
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
    await fill(tester);

    await press(tester, find.byType(BackButton));

    expect(find.byType(ExerciseForm), findsNothing);
    expect(await stored(services), isEmpty);
    expect(find.text(Strings.nothingLogged), findsOneWidget);
  });

  testWidgets('AC-03.6 a start time in the future is refused', (tester) async {
    final services = testServices();
    await startForm(tester, services);

    await pickTime(tester, '18', '06');
    await fill(tester);
    await press(tester, saveButton);

    expect(find.text("Time can't be in the future."), findsOneWidget);
    expect(await stored(services), isEmpty);
  });

  testWidgets('AC-25.4 the form closes and confirms only after the database '
      'reports success', (tester) async {
    late FakeExerciseRepository exercise;
    final services = testServices(
      exercise: (database, clock) =>
          exercise = FakeExerciseRepository(database, clock),
    );
    await startForm(tester, services);
    exercise.hold = Completer<void>();

    await fill(tester);
    await press(tester, saveButton);
    await press(tester, saveButton);
    await press(tester, find.byType(BackButton));
    // The choices are off while saving.
    await press(tester, chip('Walking'));

    expect(find.byType(ExerciseForm), findsOneWidget);
    expect(isChosen(tester, 'Cardio'), isTrue);
    expect(find.text(Strings.saved), findsNothing);
    expect(exercise.saveCalls, 1);

    exercise.hold!.complete();
    await tester.pumpAndSettle();

    expect(find.byType(ExerciseForm), findsNothing);
    expect(find.text(Strings.saved), findsOneWidget);
  });

  testWidgets('AC-25.5 a failed save keeps the form open with everything '
      'entered, and can be tried again', (tester) async {
    late FakeExerciseRepository exercise;
    final services = testServices(
      exercise: (database, clock) =>
          exercise = FakeExerciseRepository(database, clock),
    );
    await startForm(tester, services);
    exercise.failing = true;

    await fill(tester);
    await tester.enterText(nameField, 'Test activity');
    await press(tester, chip('High'));
    await tester.enterText(notesField, 'Before work');
    await press(tester, saveButton);

    expect(find.text("Couldn't save. Please try again."), findsOneWidget);
    expect(isChosen(tester, 'Cardio'), isTrue);
    expect(isChosen(tester, 'High'), isTrue);
    expect(typedIn(tester, nameField), 'Test activity');
    expect(typedIn(tester, durationField), '45');
    expect(typedIn(tester, notesField), 'Before work');
    expect(find.text(Strings.saved), findsNothing);
    expect(await stored(services), isEmpty);

    exercise.failing = false;
    await press(tester, saveButton);

    expect(find.byType(ExerciseForm), findsNothing);
    expect((await stored(services)).single.durationMin, 45);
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

    expect(find.text(requiredMessage), findsNWidgets(2));
  });
}
