import 'dart:io';

import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/data/database.dart';

/// A fresh database that lives in memory and is closed after the test.
AppDatabase inMemoryDatabase() {
  final database = AppDatabase(NativeDatabase.memory());
  addTearDown(database.close);
  return database;
}

/// A file in a new temporary folder, deleted after the test.
///
/// Call this before opening databases on it: clean-up runs in reverse order,
/// so they are closed before the folder is removed.
File temporaryDatabaseFile() {
  final folder = Directory.systemTemp.createTempSync('iht_test_');
  addTearDown(() => folder.deleteSync(recursive: true));
  return File('${folder.path}${Platform.pathSeparator}iht.sqlite');
}

/// Opens the database stored in [file]. The test closes it itself.
AppDatabase openDatabaseFile(File file) => AppDatabase(NativeDatabase(file));
