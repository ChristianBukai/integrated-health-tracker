import 'dart:async';

import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/repositories/water_repository.dart';

/// A water repository whose saving a test can hold back or make fail.
/// Otherwise it is the real one.
class FakeWaterRepository extends WaterRepository {
  FakeWaterRepository(super.database, super.clock);

  /// While true, [save] fails as the real one does when the database cannot be
  /// written.
  bool failing = false;

  /// While set, [save] waits for it, as if the database were slow.
  Completer<void>? hold;

  int saveCalls = 0;

  @override
  Future<WaterIntake> save({
    required DateTime enteredTime,
    required int amountMl,
    String? notes,
  }) async {
    saveCalls++;
    await hold?.future;
    if (failing) throw const SaveFailed();
    return super.save(
      enteredTime: enteredTime,
      amountMl: amountMl,
      notes: notes,
    );
  }
}
