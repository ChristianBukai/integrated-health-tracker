import 'dart:async';

import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/repositories/water_repository.dart';

/// A water repository whose writing a test can hold back or make fail.
/// Otherwise it is the real one.
class FakeWaterRepository extends WaterRepository {
  FakeWaterRepository(super.database, super.clock);

  /// While true, [save], [update] and [delete] fail as the real ones do when
  /// the database cannot be written.
  bool failing = false;

  /// While set, a write waits for it, as if the database were slow.
  Completer<void>? hold;

  int saveCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;

  Future<void> _write() async {
    await hold?.future;
    if (failing) throw const SaveFailed();
  }

  @override
  Future<WaterIntake> save({
    required DateTime enteredTime,
    required int amountMl,
    String? notes,
  }) async {
    saveCalls++;
    await _write();
    return super.save(
      enteredTime: enteredTime,
      amountMl: amountMl,
      notes: notes,
    );
  }

  @override
  Future<WaterIntake> update(
    String id, {
    required DateTime enteredTime,
    required int amountMl,
    String? notes,
  }) async {
    updateCalls++;
    await _write();
    return super.update(
      id,
      enteredTime: enteredTime,
      amountMl: amountMl,
      notes: notes,
    );
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls++;
    await _write();
    return super.delete(id);
  }
}
