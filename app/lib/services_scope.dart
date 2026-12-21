import 'package:flutter/widgets.dart';

import 'data/database.dart';
import 'data/repositories/exercise_repository.dart';
import 'data/repositories/glucose_repository.dart';
import 'data/repositories/insulin_repository.dart';
import 'data/repositories/meal_repository.dart';
import 'data/repositories/reminder_settings_repository.dart';
import 'data/repositories/saved_meal_repository.dart';
import 'data/repositories/saved_supplement_repository.dart';
import 'data/repositories/settings_repository.dart';
import 'data/repositories/sleep_repository.dart';
import 'data/repositories/supplement_repository.dart';
import 'data/repositories/target_repository.dart';
import 'data/repositories/water_repository.dart';
import 'data/repositories/weight_repository.dart';
import 'platform/healthkit_adapter.dart';
import 'platform/notifications_adapter.dart';
import 'services/clock.dart';
import 'services/glucose_sync_service.dart';
import 'services/reminder_service.dart';
import 'services/summary_service.dart';
import 'services/targets_service.dart';
import 'services/timeline_service.dart';
import 'services/units_formatter.dart';

/// Everything the screens work with: the database, the repositories, the
/// services and the platform adapters (DESIGN §2.1).
class AppServices {
  AppServices({
    required this.database,
    this.clock = const SystemClock(),
    HealthKitAdapter? healthKit,
    NotificationsAdapter? notifications,
    this._settings,
    this._water,
    this._insulin,
    this._exercise,
    this._sleep,
    this._weight,
    this._supplement,
    this._meal,
    this._savedMeal,
    this._savedSupplement,
    this._target,
  }) : healthKit = healthKit ?? HealthKitAdapter(),
       notifications = notifications ?? NotificationsAdapter();

  /// Repositories a test passes in, for example ones that fail to save.
  final SettingsRepository? _settings;
  final WaterRepository? _water;
  final InsulinRepository? _insulin;
  final ExerciseRepository? _exercise;
  final SleepRepository? _sleep;
  final WeightRepository? _weight;
  final SupplementRepository? _supplement;
  final MealRepository? _meal;
  final SavedMealRepository? _savedMeal;
  final SavedSupplementRepository? _savedSupplement;
  final TargetRepository? _target;

  /// Opens the database and builds the services around it.
  ///
  /// If the database cannot be opened, the error is passed on. The file is
  /// only closed: it is never deleted, reset or recreated (DESIGN §9.2).
  static Future<AppServices> open(
    AppDatabase Function() createDatabase, {
    Clock clock = const SystemClock(),
    HealthKitAdapter? healthKit,
    NotificationsAdapter? notifications,
  }) async {
    final database = createDatabase();
    final services = AppServices(
      database: database,
      clock: clock,
      healthKit: healthKit,
      notifications: notifications,
    );
    try {
      // drift opens the file only on the first query, so make one now.
      await services.settings.get();
    } catch (_) {
      try {
        await database.close();
      } catch (_) {
        // Closing what never opened can fail again with the same error.
      }
      rethrow;
    }
    return services;
  }

  final AppDatabase database;
  final Clock clock;
  final HealthKitAdapter healthKit;
  final NotificationsAdapter notifications;

  late final SettingsRepository settings =
      _settings ?? SettingsRepository(database);
  late final WaterRepository water = _water ?? WaterRepository(database, clock);
  late final InsulinRepository insulin =
      _insulin ?? InsulinRepository(database, clock);
  late final ExerciseRepository exercise =
      _exercise ?? ExerciseRepository(database, clock);
  late final SleepRepository sleep = _sleep ?? SleepRepository(database, clock);
  late final WeightRepository weight =
      _weight ?? WeightRepository(database, clock);
  late final SupplementRepository supplement =
      _supplement ?? SupplementRepository(database, clock);
  late final MealRepository meal = _meal ?? MealRepository(database, clock);
  late final SavedMealRepository savedMeal =
      _savedMeal ?? SavedMealRepository(database, clock);
  late final SavedSupplementRepository savedSupplement =
      _savedSupplement ?? SavedSupplementRepository(database, clock);
  late final TargetRepository target =
      _target ?? TargetRepository(database, clock);
  late final TargetsService targets = TargetsService(target);
  late final GlucoseRepository glucose = GlucoseRepository(database, clock);
  late final GlucoseSyncService glucoseSync = GlucoseSyncService(
    healthKit,
    glucose,
    clock,
  );
  late final ReminderSettingsRepository reminderSettings =
      ReminderSettingsRepository(database, clock);
  late final ReminderService reminders = ReminderService(
    notifications,
    reminderSettings,
    settings,
    savedSupplement,
    supplement,
    clock,
  );
  late final SummaryService summaries = SummaryService(
    meal,
    water,
    exercise,
    sleep,
    weight,
    supplement,
    glucose,
  );
  late final TimelineService timeline = TimelineService(
    water,
    insulin,
    exercise,
    sleep,
    weight,
    supplement,
    meal,
  );
}

/// Makes the chosen units available to every screen below it. A screen that
/// shows or takes glucose, weight or water reads them here, and is redrawn when
/// one of them is changed (FR-55).
class UnitsScope extends InheritedWidget {
  const UnitsScope({super.key, required this.units, required super.child});

  final Units units;

  static Units of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<UnitsScope>()!.units;

  @override
  bool updateShouldNotify(UnitsScope oldWidget) => units != oldWidget.units;
}

/// Makes the [AppServices] available to every screen below it.
class ServicesScope extends InheritedWidget {
  const ServicesScope({
    super.key,
    required this.services,
    required super.child,
  });

  final AppServices services;

  static AppServices of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<ServicesScope>()!.services;

  @override
  bool updateShouldNotify(ServicesScope oldWidget) =>
      services != oldWidget.services;
}
