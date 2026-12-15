import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/app.dart';
import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/screens/app_shell.dart';
import 'package:integrated_health_tracker/services_scope.dart';
import 'package:integrated_health_tracker/strings.dart';

import '../test_support/test_app.dart';
import '../test_support/test_database.dart';

void main() {
  final tryAgain = find.widgetWithText(FilledButton, Strings.tryAgain);

  /// A database file that SQLite cannot read, filled with invented bytes.
  File damagedFile() {
    final file = temporaryDatabaseFile();
    file.writeAsBytesSync(List.generate(4096, (i) => i % 251));
    return file;
  }

  Future<void> pumpGate(
    WidgetTester tester,
    Future<AppServices> Function() openServices,
  ) async {
    await tester.pumpWidget(HealthTrackerApp(openServices: openServices));
    await tester.pumpAndSettle();
  }

  testWidgets('AC-25.6 when the database cannot be opened, an error with '
      '"Try again" is shown instead of the app', (tester) async {
    var attempts = 0;

    await pumpGate(tester, () async {
      attempts++;
      throw StateError('synthetic failure');
    });

    expect(find.text("Couldn't open your data."), findsOneWidget);
    expect(tryAgain, findsOneWidget);
    expect(find.byType(AppShell), findsNothing);
    expect(attempts, 1);
  });

  testWidgets('AC-25.6 "Try again" opens again, and shows the app once that '
      'works', (tester) async {
    var attempts = 0;
    final services = testServices();
    await services.settings.update(disclaimerAccepted: true);
    await pumpGate(tester, () async {
      if (++attempts < 3) throw StateError('synthetic failure');
      return services;
    });

    await tester.tap(tryAgain);
    await tester.pumpAndSettle();
    expect(find.text(Strings.openDataFailed), findsOneWidget);

    await tester.tap(tryAgain);
    await tester.pumpAndSettle();

    expect(attempts, 3);
    expect(find.text(Strings.openDataFailed), findsNothing);
    expect(find.byType(AppShell), findsOneWidget);
  });

  testWidgets('AC-25.6 a database file that cannot be read is never deleted, '
      'reset or recreated', (tester) async {
    final file = damagedFile();
    final before = file.readAsBytesSync();
    var attempts = 0;

    await pumpGate(tester, () {
      attempts++;
      return AppServices.open(() => openDatabaseFile(file));
    });
    await tester.tap(tryAgain);
    await tester.pumpAndSettle();

    expect(attempts, 2);
    expect(find.text(Strings.openDataFailed), findsOneWidget);
    expect(file.existsSync(), isTrue);
    expect(file.readAsBytesSync(), before);
  });

  // The app itself opens the file in a background isolate.
  test('AC-25.6 opening in the background fails the same way and leaves the '
      'file alone', () async {
    final file = damagedFile();
    final before = file.readAsBytesSync();

    for (var attempt = 0; attempt < 2; attempt++) {
      await expectLater(
        AppServices.open(
          () => AppDatabase(NativeDatabase.createInBackground(file)),
        ),
        throwsA(anything),
      );
    }

    expect(file.readAsBytesSync(), before);
  });

  test('opening a good database gives working services', () async {
    final file = temporaryDatabaseFile();

    final services = await AppServices.open(() => openDatabaseFile(file));
    addTearDown(services.database.close);

    expect(file.existsSync(), isTrue);
    expect((await services.settings.get()).waterUnit, 'ml');
  });
}
