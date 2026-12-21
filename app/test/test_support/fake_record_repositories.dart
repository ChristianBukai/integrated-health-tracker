import 'dart:async';

import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/exercise_repository.dart';
import 'package:integrated_health_tracker/data/repositories/insulin_repository.dart';
import 'package:integrated_health_tracker/data/repositories/meal_repository.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/repositories/saved_meal_repository.dart';
import 'package:integrated_health_tracker/data/repositories/saved_supplement_repository.dart';
import 'package:integrated_health_tracker/data/repositories/sleep_repository.dart';
import 'package:integrated_health_tracker/data/repositories/supplement_repository.dart';
import 'package:integrated_health_tracker/data/repositories/target_repository.dart';
import 'package:integrated_health_tracker/data/repositories/weight_repository.dart';
import 'package:integrated_health_tracker/models/nutrient_totals.dart';

/// Lets a test hold back a fake repository's writes or make them fail.
mixin ControlledWrites {
  /// While true, every write fails as the real one does when the database
  /// cannot be written.
  bool failing = false;

  /// While set, a write waits for it, as if the database were slow.
  Completer<void>? hold;

  int saveCalls = 0;
  int updateCalls = 0;
  int deleteCalls = 0;

  Future<void> beforeWrite() async {
    await hold?.future;
    if (failing) throw const SaveFailed();
  }
}

/// The real insulin repository, with [ControlledWrites].
class FakeInsulinRepository extends InsulinRepository with ControlledWrites {
  FakeInsulinRepository(super.database, super.clock);

  @override
  Future<InsulinEvent> save({
    required DateTime enteredTime,
    required double units,
    String? insulinType,
    String? notes,
  }) async {
    saveCalls++;
    await beforeWrite();
    return super.save(
      enteredTime: enteredTime,
      units: units,
      insulinType: insulinType,
      notes: notes,
    );
  }

  @override
  Future<InsulinEvent> update(
    String id, {
    required DateTime enteredTime,
    required double units,
    String? insulinType,
    String? notes,
  }) async {
    updateCalls++;
    await beforeWrite();
    return super.update(
      id,
      enteredTime: enteredTime,
      units: units,
      insulinType: insulinType,
      notes: notes,
    );
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls++;
    await beforeWrite();
    return super.delete(id);
  }
}

/// The real exercise repository, with [ControlledWrites].
class FakeExerciseRepository extends ExerciseRepository with ControlledWrites {
  FakeExerciseRepository(super.database, super.clock);

  @override
  Future<ExerciseSession> save({
    required DateTime enteredTime,
    required String activityType,
    required int durationMin,
    String? customName,
    String? intensity,
    String? notes,
  }) async {
    saveCalls++;
    await beforeWrite();
    return super.save(
      enteredTime: enteredTime,
      activityType: activityType,
      durationMin: durationMin,
      customName: customName,
      intensity: intensity,
      notes: notes,
    );
  }

  @override
  Future<ExerciseSession> update(
    String id, {
    required DateTime enteredTime,
    required String activityType,
    required int durationMin,
    String? customName,
    String? intensity,
    String? notes,
  }) async {
    updateCalls++;
    await beforeWrite();
    return super.update(
      id,
      enteredTime: enteredTime,
      activityType: activityType,
      durationMin: durationMin,
      customName: customName,
      intensity: intensity,
      notes: notes,
    );
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls++;
    await beforeWrite();
    return super.delete(id);
  }
}

/// The real sleep repository, with [ControlledWrites].
class FakeSleepRepository extends SleepRepository with ControlledWrites {
  FakeSleepRepository(super.database, super.clock);

  @override
  Future<SleepRecord> save({
    required DateTime enteredStart,
    required DateTime enteredEnd,
    String? notes,
  }) async {
    saveCalls++;
    await beforeWrite();
    return super.save(
      enteredStart: enteredStart,
      enteredEnd: enteredEnd,
      notes: notes,
    );
  }

  @override
  Future<SleepRecord> update(
    String id, {
    required DateTime enteredStart,
    required DateTime enteredEnd,
    String? notes,
  }) async {
    updateCalls++;
    await beforeWrite();
    return super.update(
      id,
      enteredStart: enteredStart,
      enteredEnd: enteredEnd,
      notes: notes,
    );
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls++;
    await beforeWrite();
    return super.delete(id);
  }
}

/// The real weight repository, with [ControlledWrites].
class FakeWeightRepository extends WeightRepository with ControlledWrites {
  FakeWeightRepository(super.database, super.clock);

  @override
  Future<WeightMeasurement> save({
    required DateTime enteredTime,
    required double weightKg,
    String? notes,
  }) async {
    saveCalls++;
    await beforeWrite();
    return super.save(
      enteredTime: enteredTime,
      weightKg: weightKg,
      notes: notes,
    );
  }

  @override
  Future<WeightMeasurement> update(
    String id, {
    required DateTime enteredTime,
    required double weightKg,
    String? notes,
  }) async {
    updateCalls++;
    await beforeWrite();
    return super.update(
      id,
      enteredTime: enteredTime,
      weightKg: weightKg,
      notes: notes,
    );
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls++;
    await beforeWrite();
    return super.delete(id);
  }
}

/// The real supplement repository, with [ControlledWrites].
class FakeSupplementRepository extends SupplementRepository
    with ControlledWrites {
  FakeSupplementRepository(super.database, super.clock);

  @override
  Future<SupplementIntake> save({
    required DateTime enteredTime,
    required String name,
    double? amount,
    String? amountUnit,
    Map<Nutrient, double> nutrients = const {},
    String? notes,
  }) async {
    saveCalls++;
    await beforeWrite();
    return super.save(
      enteredTime: enteredTime,
      name: name,
      amount: amount,
      amountUnit: amountUnit,
      nutrients: nutrients,
      notes: notes,
    );
  }

  @override
  Future<SupplementIntake> update(
    String id, {
    required DateTime enteredTime,
    required String name,
    double? amount,
    String? amountUnit,
    Map<Nutrient, double>? nutrients,
    String? notes,
  }) async {
    updateCalls++;
    await beforeWrite();
    return super.update(
      id,
      enteredTime: enteredTime,
      name: name,
      amount: amount,
      amountUnit: amountUnit,
      nutrients: nutrients,
      notes: notes,
    );
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls++;
    await beforeWrite();
    return super.delete(id);
  }
}

/// The real meal repository, with [ControlledWrites].
class FakeMealRepository extends MealRepository with ControlledWrites {
  FakeMealRepository(super.database, super.clock);

  @override
  Future<MealWithItems> save({
    required DateTime enteredTime,
    required List<FoodItem> items,
    String? mealType,
    String? name,
    String? notes,
  }) async {
    saveCalls++;
    await beforeWrite();
    return super.save(
      enteredTime: enteredTime,
      items: items,
      mealType: mealType,
      name: name,
      notes: notes,
    );
  }

  @override
  Future<MealWithItems> update(
    String id, {
    required DateTime enteredTime,
    required List<FoodItem> items,
    String? mealType,
    String? name,
    String? notes,
  }) async {
    updateCalls++;
    await beforeWrite();
    return super.update(
      id,
      enteredTime: enteredTime,
      items: items,
      mealType: mealType,
      name: name,
      notes: notes,
    );
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls++;
    await beforeWrite();
    return super.delete(id);
  }
}

/// The real target repository, with [ControlledWrites] for saving several
/// targets at once, as the Targets screen does.
class FakeTargetRepository extends TargetRepository with ControlledWrites {
  FakeTargetRepository(super.database, super.clock);

  @override
  Future<void> setAll({
    Map<Nutrient, double?> nutrition = const {},
    ({int? dailyAmountMl})? water,
    required String effectiveFrom,
  }) async {
    saveCalls++;
    await beforeWrite();
    return super.setAll(
      nutrition: nutrition,
      water: water,
      effectiveFrom: effectiveFrom,
    );
  }
}

/// The real saved meal repository, with [ControlledWrites].
class FakeSavedMealRepository extends SavedMealRepository
    with ControlledWrites {
  FakeSavedMealRepository(super.database, super.clock);

  @override
  Future<SavedMealWithItems> save({
    required String name,
    required List<FoodItem> items,
  }) async {
    saveCalls++;
    await beforeWrite();
    return super.save(name: name, items: items);
  }

  @override
  Future<SavedMealWithItems> update(
    String id, {
    required String name,
    required List<FoodItem> items,
  }) async {
    updateCalls++;
    await beforeWrite();
    return super.update(id, name: name, items: items);
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls++;
    await beforeWrite();
    return super.delete(id);
  }
}

/// The real saved supplement repository, with [ControlledWrites].
class FakeSavedSupplementRepository extends SavedSupplementRepository
    with ControlledWrites {
  FakeSavedSupplementRepository(super.database, super.clock);

  @override
  Future<SavedSupplement> save({
    required String name,
    double? amount,
    String? unit,
    Map<Nutrient, double> nutrients = const {},
    bool dailyCheck = false,
  }) async {
    saveCalls++;
    await beforeWrite();
    return super.save(
      name: name,
      amount: amount,
      unit: unit,
      nutrients: nutrients,
      dailyCheck: dailyCheck,
    );
  }

  @override
  Future<SavedSupplement> update(
    String id, {
    required String name,
    double? amount,
    String? unit,
    Map<Nutrient, double>? nutrients,
    bool? dailyCheck,
  }) async {
    updateCalls++;
    await beforeWrite();
    return super.update(
      id,
      name: name,
      amount: amount,
      unit: unit,
      nutrients: nutrients,
      dailyCheck: dailyCheck,
    );
  }

  @override
  Future<void> delete(String id) async {
    deleteCalls++;
    await beforeWrite();
    return super.delete(id);
  }
}
