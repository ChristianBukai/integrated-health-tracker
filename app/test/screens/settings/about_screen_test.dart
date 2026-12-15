import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/screens/settings/about_screen.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../../test_support/test_app.dart';

void main() {
  testWidgets('AC-29.3 Settings → About shows the same statement as the '
      'welcome screen', (tester) async {
    await pumpApp(tester, testServices());
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text(Strings.tabSettings),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text(Strings.aboutTitle));
    await tester.pumpAndSettle();

    expect(find.byType(AboutScreen), findsOneWidget);
    expect(find.text(Strings.disclaimerText), findsOneWidget);
    expect(find.textContaining('personal tracking tool'), findsOneWidget);
    expect(
      find.textContaining('does not provide medical advice'),
      findsOneWidget,
    );
    expect(
      find.textContaining('does not replace the Dexcom app'),
      findsOneWidget,
    );
  });
}
