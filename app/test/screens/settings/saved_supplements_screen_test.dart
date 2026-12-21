import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/screens/settings/saved_supplements_screen.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/test_app.dart';

// All names, amounts and times are invented test values, except the starter
// list of DESIGN §6.8.
void main() {
  Future<void> press(WidgetTester tester, Finder finder) async {
    // A field that was just typed in scrolls itself into view first; let it
    // finish.
    await tester.pumpAndSettle();
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder field(String label) => find.widgetWithText(TextField, label);
  final saveButton = find.widgetWithText(FilledButton, Strings.save);
  final addButton = find.widgetWithText(
    OutlinedButton,
    Strings.addSavedSupplement,
  );
  Finder dialogButton(String text) => find.widgetWithText(TextButton, text);

  String typedIn(WidgetTester tester, String label) =>
      tester.widget<TextField>(field(label)).controller!.text;

  /// A tall screen, so that the whole starter list is on it.
  void useTallScreen(WidgetTester tester) {
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    addTearDown(tester.view.reset);
  }

  /// Opens Settings → Saved supplements.
  Future<void> openList(WidgetTester tester, AppServices services) async {
    await pumpApp(tester, services);
    await press(tester, find.text(Strings.tabSettings));
    await press(tester, find.text('Saved supplements'));
  }

  Future<List<SavedSupplement>> stored(AppServices services) =>
      services.database.select(services.database.savedSupplements).get();

  Future<void> deleteAll(AppServices services) =>
      services.database.delete(services.database.savedSupplements).go();

  testWidgets('AC-21.4 Settings → Saved supplements lists the starter list '
      'with its amounts and units, by name', (tester) async {
    useTallScreen(tester);
    await openList(tester, testServices());

    expect(textsIn<SavedSupplementList>(tester), [
      'Ashwagandha 500 mg (GymBeam)',
      '1 capsule',
      'Creatine',
      'g',
      'Magnesium bisglycinate (GymBeam)',
      '1 capsule',
      "Men's Essentials (GymBeam)",
      '1 tablet',
      'Omega 3 (GymBeam)',
      '1 capsule',
      'Vitality Complex (GymBeam)',
      '1 tablet',
      'Vitamin D3 Plus 5600 IU (My Power Way)',
      '1 capsule',
    ]);
  });

  testWidgets('AC-21.1 a saved supplement with its usual amount and unit is '
      'added and appears in the list', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    await openList(tester, services);

    await press(tester, addButton);
    expect(find.text('New saved supplement'), findsOneWidget);
    await tester.enterText(field('Name'), 'Test supplement');
    await tester.enterText(field('Usual amount (optional)'), '2');
    await tester.enterText(field('Unit (optional)'), 'tablet');
    await press(tester, saveButton);

    expect(find.byType(SavedSupplementForm), findsNothing);
    expect(find.text(Strings.saved), findsOneWidget);
    final row = (await stored(services))
        .singleWhere((row) => row.name == 'Test supplement');
    expect((row.defaultAmount, row.defaultUnit), (2, 'tablet'));
    expect(find.text('Test supplement'), findsOneWidget);
    expect(find.text('2 tablets'), findsOneWidget);
  });

  testWidgets('AC-21.1 a name alone is enough, and the unit is free text', (
    tester,
  ) async {
    useTallScreen(tester);
    final services = testServices();
    await openList(tester, services);

    await press(tester, addButton);
    await tester.enterText(field('Name'), 'Test powder');
    await press(tester, saveButton);

    final row = (await stored(services))
        .singleWhere((row) => row.name == 'Test powder');
    expect((row.defaultAmount, row.defaultUnit), (null, null));
    expect(find.text('Test powder'), findsOneWidget);
  });

  for (final (label, text, message) in [
    ('Name', '', 'Please enter a name.'),
    ('Name', '   ', 'Please enter a name.'),
    ('Name', 'n' * 101, 'Keep it under 100 characters.'),
    ('Usual amount (optional)', '-1', 'Enter a number of 0 or more.'),
    ('Usual amount (optional)', 'two', 'Enter a number of 0 or more.'),
    ('Unit (optional)', 'u' * 21, 'Keep it under 20 characters.'),
  ]) {
    testWidgets('AC-21.1 "$text" in "$label" shows "$message" and saves '
        'nothing', (tester) async {
      useTallScreen(tester);
      final services = testServices();
      await openList(tester, services);
      await press(tester, addButton);

      await tester.enterText(field('Name'), 'Test supplement');
      await tester.enterText(field(label), text);
      await press(tester, saveButton);

      expect(
        find.descendant(
          of: find.byType(SavedSupplementForm),
          matching: find.text(message),
        ),
        findsOneWidget,
      );
      expect(await stored(services), hasLength(7));
    });
  }

  testWidgets('AC-21.1 a saved supplement can be changed: the form shows what '
      'is saved, and nothing is stored before Save', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    await openList(tester, services);

    await press(tester, find.text('Creatine'));
    expect(typedIn(tester, 'Name'), 'Creatine');
    expect(typedIn(tester, 'Usual amount (optional)'), '');
    expect(typedIn(tester, 'Unit (optional)'), 'g');
    await tester.enterText(field('Name'), 'Creatine powder');
    await tester.enterText(field('Usual amount (optional)'), '5');
    expect(
      (await stored(services)).any((row) => row.name == 'Creatine powder'),
      isFalse,
    );
    await press(tester, saveButton);

    expect(find.byType(SavedSupplementForm), findsNothing);
    expect(find.text('Creatine powder'), findsOneWidget);
    expect(find.text('5 g'), findsOneWidget);
    expect(find.text('Creatine'), findsNothing);
    expect(await stored(services), hasLength(7));
  });

  testWidgets('AC-21.1 leaving the form without Save stores nothing', (
    tester,
  ) async {
    useTallScreen(tester);
    final services = testServices();
    final before = await stored(services);
    await openList(tester, services);

    await press(tester, addButton);
    await tester.enterText(field('Name'), 'Test supplement');
    await press(tester, find.byType(BackButton));

    expect(find.byType(SavedSupplementForm), findsNothing);
    expect(await stored(services), before);
  });

  testWidgets('AC-21.5 a deleted starter entry is gone after "Delete" and '
      'does not come back when the screen is opened again', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    await openList(tester, services);

    await press(tester, find.byTooltip('Delete saved supplement').at(1));
    // Nothing is deleted before the dialog is answered.
    expect(find.text('Delete this saved supplement?'), findsOneWidget);
    expect(
      find.text('Supplements already logged from it are kept.'),
      findsOneWidget,
    );
    await press(tester, dialogButton('Cancel'));
    expect(await stored(services), hasLength(7));
    expect(find.text('Creatine'), findsOneWidget);

    await press(tester, find.byTooltip('Delete saved supplement').at(1));
    await press(tester, dialogButton('Delete'));

    expect(find.text('Creatine'), findsNothing);
    expect(await stored(services), hasLength(6));

    await press(tester, find.byType(BackButton));
    await press(tester, find.text('Saved supplements'));
    expect(find.text('Creatine'), findsNothing);
    expect(find.text('Ashwagandha 500 mg (GymBeam)'), findsOneWidget);
    expect(await stored(services), hasLength(6));
  });

  testWidgets('AC-21.5 an edited starter entry is kept when the screen is '
      'opened again', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    await openList(tester, services);
    await press(tester, find.text('Omega 3 (GymBeam)'));
    await tester.enterText(field('Name'), 'Test fish oil');
    await press(tester, saveButton);

    await press(tester, find.byType(BackButton));
    await press(tester, find.text('Saved supplements'));

    expect(find.text('Test fish oil'), findsOneWidget);
    expect(find.text('Omega 3 (GymBeam)'), findsNothing);
    expect(await stored(services), hasLength(7));
  });

  testWidgets('AC-21.3 changing or deleting a saved supplement leaves a '
      'supplement logged from it as it was', (tester) async {
    useTallScreen(tester);
    final services = testServices();
    final logged = await services.supplement.save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      name: "Men's Essentials (GymBeam)",
      amount: 2,
      amountUnit: 'tablet',
    );
    await openList(tester, services);

    await press(tester, find.text("Men's Essentials (GymBeam)"));
    await tester.enterText(field('Name'), 'Test multivitamin');
    await tester.enterText(field('Unit (optional)'), 'capsule');
    await press(tester, saveButton);
    await press(tester, find.byTooltip('Delete saved supplement').at(4));
    await press(tester, dialogButton('Delete'));

    expect(find.text('Test multivitamin'), findsNothing);
    expect(
      await services.database.select(services.database.supplementIntakes).get(),
      [logged],
    );
  });

  testWidgets('AC-21.5 with no saved supplements the screen says how to add '
      'one', (tester) async {
    final services = testServices();
    await deleteAll(services);

    await openList(tester, services);

    expect(
      find.text('No saved supplements yet. "Add saved supplement" adds one.'),
      findsOneWidget,
    );
    expect(addButton, findsOneWidget);
  });

  testWidgets('AC-21.1 the list says what a piece is and recommends nothing', (
    tester,
  ) async {
    useTallScreen(tester);
    await openList(tester, testServices());

    // Only the explanation, the button and the list itself.
    expect(
      find.text(
        'Each entry is one piece, for example one tablet or one capsule. When '
        'you log one, you only say how many pieces you took.',
      ),
      findsOneWidget,
    );
    expect(textsIn<SavedSupplementsScreen>(tester).toSet(), {
      'Saved supplements',
      Strings.savedSupplementsHelp,
      Strings.addSavedSupplement,
      'Ashwagandha 500 mg (GymBeam)',
      'Creatine',
      'Magnesium bisglycinate (GymBeam)',
      "Men's Essentials (GymBeam)",
      'Omega 3 (GymBeam)',
      'Vitality Complex (GymBeam)',
      'Vitamin D3 Plus 5600 IU (My Power Way)',
      '1 capsule',
      '1 tablet',
      'g',
    });
  });

  testWidgets('the saved supplements fit an iPhone 16 Pro with large text', (
    tester,
  ) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Anything that does not fit fails the test by itself.
    await openList(tester, testServices());
    await press(tester, addButton);
    await press(tester, saveButton);

    expect(find.text('Please enter a name.'), findsOneWidget);
  });
}
