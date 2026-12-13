import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/screens/dashboard/dashboard_screen.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../test_support/test_app.dart';

void main() {
  /// The title in the top bar of the tab that is currently visible. Hidden tabs
  /// are not found, because finders skip off-stage widgets.
  Finder screenTitle(String title) => find.widgetWithText(AppBar, title);

  NavigationBar navigationBar(WidgetTester tester) =>
      tester.widget<NavigationBar>(find.byType(NavigationBar));

  Future<void> tapTab(WidgetTester tester, String label) async {
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(label),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('shows the tabs Today, Summaries and Settings, in that order', (
    tester,
  ) async {
    await pumpApp(tester, testServices());

    final labels = navigationBar(tester).destinations
        .map((destination) => (destination as NavigationDestination).label)
        .toList();

    expect(labels, ['Today', 'Summaries', 'Settings']);
  });

  testWidgets('opens on the Today tab', (tester) async {
    await pumpApp(tester, testServices());

    expect(navigationBar(tester).selectedIndex, 0);
    expect(find.byType(DashboardScreen), findsOneWidget);
    expect(find.text(Strings.summariesPlaceholder), findsNothing);
    expect(find.text(Strings.settingsPlaceholder), findsNothing);
  });

  testWidgets('tapping a tab shows its screen', (tester) async {
    await pumpApp(tester, testServices());

    await tapTab(tester, Strings.tabSummaries);
    expect(screenTitle(Strings.tabSummaries), findsOneWidget);
    expect(find.text(Strings.summariesPlaceholder), findsOneWidget);
    expect(find.byType(DashboardScreen), findsNothing);

    await tapTab(tester, Strings.tabSettings);
    expect(screenTitle(Strings.tabSettings), findsOneWidget);
    expect(find.text(Strings.settingsPlaceholder), findsOneWidget);
    expect(find.text(Strings.summariesPlaceholder), findsNothing);

    await tapTab(tester, Strings.tabToday);
    expect(find.byType(DashboardScreen), findsOneWidget);
  });
}
