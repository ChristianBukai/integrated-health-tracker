import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/screens/settings/units_screen.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/fake_settings_repository.dart';
import '../../test_support/test_app.dart';

// All amounts are invented test values.
void main() {
  Future<void> press(WidgetTester tester, Finder finder) async {
    await tester.ensureVisible(finder);
    await tester.pumpAndSettle();
    await tester.tap(finder);
    await tester.pumpAndSettle();
  }

  Finder choice(String name) => find.widgetWithText(ChoiceChip, name);

  /// A tab of the bottom bar. Its name can also stand elsewhere on the screen.
  Finder tab(String name) => find.widgetWithText(NavigationDestination, name);

  /// Opens Settings → Units.
  Future<void> openUnits(WidgetTester tester, AppServices services) async {
    await pumpApp(tester, services);
    await press(tester, find.text(Strings.tabSettings));
    await press(tester, find.text('Units'));
  }

  /// The names of the units that are chosen on the screen, top to bottom.
  List<String> chosen(WidgetTester tester) => [
    for (final chip in tester.widgetList<ChoiceChip>(find.byType(ChoiceChip)))
      if (chip.selected) (chip.label as Text).data!,
  ];

  Future<(String, String, String)> stored(AppServices services) async {
    final settings = await services.settings.get();
    return (settings.glucoseUnit, settings.weightUnit, settings.waterUnit);
  }

  testWidgets('AC-28.1 on a fresh installation glucose is mg/dL, weight kg '
      'and water ml, with mmol/L, lb and fl oz (US) to choose', (tester) async {
    await openUnits(tester, testServices());

    expect(
      [
        for (final chip in tester.widgetList<ChoiceChip>(
          find.byType(ChoiceChip),
        ))
          (chip.label as Text).data,
      ],
      ['mg/dL', 'mmol/L', 'kg', 'lb', 'ml', 'fl oz (US)'],
    );
    expect(chosen(tester), ['mg/dL', 'kg', 'ml']);
    expect(find.text('Glucose'), findsOneWidget);
    expect(find.text('Weight'), findsOneWidget);
    expect(find.text('Water'), findsOneWidget);
  });

  testWidgets('AC-28.1 a tapped unit is stored at once and is still chosen '
      'when the screen is opened again', (tester) async {
    final services = testServices();
    await openUnits(tester, services);

    await press(tester, choice('mmol/L'));
    await press(tester, choice('lb'));
    await press(tester, choice('fl oz (US)'));

    expect(await stored(services), ('mmol_l', 'lb', 'fl_oz'));
    expect(chosen(tester), ['mmol/L', 'lb', 'fl oz (US)']);

    await press(tester, find.byType(BackButton));
    await press(tester, find.text('Units'));

    expect(chosen(tester), ['mmol/L', 'lb', 'fl oz (US)']);
  });

  testWidgets('AC-28.1 tapping the chosen unit again keeps it', (tester) async {
    final services = testServices();
    await openUnits(tester, services);

    await press(tester, choice('kg'));

    expect(await stored(services), ('mg_dl', 'kg', 'ml'));
    expect(chosen(tester), ['mg/dL', 'kg', 'ml']);
  });

  testWidgets('a unit that cannot be stored shows a message and leaves the '
      'choice as it was', (tester) async {
    late FakeSettingsRepository settings;
    final services = testServices(
      settings: (database) => settings = FakeSettingsRepository(database),
    );
    await openUnits(tester, services);
    settings.failing = true;

    await press(tester, choice('lb'));

    expect(find.text("Couldn't save. Please try again."), findsOneWidget);
    expect(chosen(tester), ['mg/dL', 'kg', 'ml']);
    expect(await stored(services), ('mg_dl', 'kg', 'ml'));

    settings.failing = false;
    await press(tester, choice('lb'));

    expect(find.text("Couldn't save. Please try again."), findsNothing);
    expect(chosen(tester), ['mg/dL', 'lb', 'ml']);
  });

  testWidgets('AC-28.2 AC-28.4 switching to lb and fl oz changes every screen '
      'that shows weight or water, and no stored value', (tester) async {
    final services = testServices();
    await services.water.save(
      enteredTime: DateTime.utc(2026, 3, 10, 8),
      amountMl: 750,
    );
    await services.weight.save(
      enteredTime: DateTime.utc(2026, 3, 10, 7),
      weightKg: 80,
    );
    await services.targets.setTargets(
      nutrition: {},
      water: (dailyAmountMl: 2000),
      effectiveFrom: '2026-03-01',
    );
    Future<(int, double)> values() async => (
      (await services.database.select(services.database.waterIntakes).get())
          .single
          .amountMl,
      (await services.database
              .select(services.database.weightMeasurements)
              .get())
          .single
          .weightKg,
    );

    /// Changes both units on the Units screen and goes back to the dashboard.
    Future<void> switchTo(String weight, String water) async {
      await press(tester, tab(Strings.tabSettings));
      await press(tester, find.text('Units'));
      await press(tester, choice(weight));
      await press(tester, choice(water));
      await press(tester, find.byType(BackButton));
    }

    /// Looks at the dashboard, both detail views and the weight history.
    Future<void> expectShown({
      required String weight,
      required String water,
      required String progress,
    }) async {
      await press(tester, tab(Strings.tabToday));
      expect(find.text(progress), findsOneWidget);
      expect(find.text(weight), findsOneWidget);
      expect(find.text(water), findsOneWidget);

      await press(tester, find.text('07:00'));
      expect(find.text(weight), findsOneWidget);
      await press(tester, find.byType(BackButton));
      await press(tester, find.text('08:00'));
      expect(find.text(water), findsOneWidget);
      await press(tester, find.byType(BackButton));

      await press(tester, tab(Strings.tabSettings));
      await press(tester, find.text('Weight history'));
      expect(find.text(weight), findsOneWidget);
      await press(tester, find.byType(BackButton));
    }

    await pumpApp(tester, services);
    await expectShown(
      weight: '80.0 kg',
      water: '750 ml',
      progress: '750 / 2,000 ml',
    );

    await switchTo('lb', 'fl oz (US)');
    await expectShown(
      weight: '176.4 lb',
      water: '25.4 fl oz',
      progress: '25.4 / 67.6 fl oz',
    );
    expect(await values(), (750, 80.0));

    await switchTo('kg', 'ml');
    await expectShown(
      weight: '80.0 kg',
      water: '750 ml',
      progress: '750 / 2,000 ml',
    );
    expect(await values(), (750, 80.0));
  });

  testWidgets('the screen fits an iPhone 16 Pro with large text', (
    tester,
  ) async {
    // 393 x 852 points at 3 pixels per point, text twice the normal size.
    tester.view.physicalSize = const Size(1179, 2556);
    tester.view.devicePixelRatio = 3;
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);

    // Anything that does not fit fails the test by itself.
    await openUnits(tester, testServices());

    expect(find.byType(UnitsScreen), findsOneWidget);
  });
}
