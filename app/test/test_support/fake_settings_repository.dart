import 'package:integrated_health_tracker/data/database.dart';
import 'package:integrated_health_tracker/data/repositories/repository_support.dart';
import 'package:integrated_health_tracker/data/repositories/settings_repository.dart';

/// A settings repository whose writing a test can make fail. Otherwise it is
/// the real one.
class FakeSettingsRepository extends SettingsRepository {
  FakeSettingsRepository(super.database);

  /// While true, [update] fails as the real one does when the database cannot
  /// be written.
  bool failing = false;

  @override
  Future<AppSettingsRow> update({
    String? glucoseUnit,
    String? weightUnit,
    String? waterUnit,
    bool? disclaimerAccepted,
    bool? healthConnectAttempted,
    bool? notificationsRequested,
  }) async {
    if (failing) throw const SaveFailed();
    return super.update(
      glucoseUnit: glucoseUnit,
      weightUnit: weightUnit,
      waterUnit: waterUnit,
      disclaimerAccepted: disclaimerAccepted,
      healthConnectAttempted: healthConnectAttempted,
      notificationsRequested: notificationsRequested,
    );
  }

  @override
  Future<AppSettingsRow> setDailyCheckTime(int? minuteOfDay) async {
    if (failing) throw const SaveFailed();
    return super.setDailyCheckTime(minuteOfDay);
  }
}
