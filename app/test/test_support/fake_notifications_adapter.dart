import 'package:integrated_health_tracker/platform/notifications_adapter.dart';

/// One notification that was scheduled, as the fake keeps it. A single one has
/// its [date] (only year, month and day count); one that repeats every day has
/// none.
typedef ScheduledNotification = ({
  int minuteOfDay,
  String title,
  String body,
  DateTime? date,
});

/// Stands in for the iOS notification system: keeps what is scheduled, counts
/// the questions about permission, and answers them as iOS does. It answers
/// "no" until the first request, and keeps the answer of the first request.
class FakeNotificationsAdapter implements NotificationsAdapter {
  FakeNotificationsAdapter({this.isAvailable = true, this.userAllows = true});

  @override
  final bool isAvailable;

  /// What the user answers to the iOS permission sheet.
  bool userAllows;

  bool? _answered;

  /// How often the permission sheet was asked for, however iOS answered.
  int permissionRequests = 0;

  /// What is scheduled now, by notification id.
  final Map<int, ScheduledNotification> scheduled = {};

  /// Every call that changed something, in order: "cancel 1000-1099" and
  /// "schedule 1000 at 480".
  final List<String> log = [];

  /// Thrown by [scheduleDaily] and [scheduleOnce] while it is set.
  Object? scheduleError;

  /// The times of day (minutes after midnight) scheduled with ids from
  /// [firstId] to [lastId], in the order of their ids.
  List<int> minutesIn(int firstId, int lastId) => [
    for (final id in scheduled.keys.toList()..sort())
      if (id >= firstId && id <= lastId) scheduled[id]!.minuteOfDay,
  ];

  /// Allows or forbids notifications from outside the app, as the user can in
  /// the iPhone's Settings.
  void setAllowedInSettings(bool allowed) => _answered = allowed;

  @override
  Future<bool> requestPermission() async {
    if (!isAvailable) return false;
    permissionRequests++;
    _answered ??= userAllows;
    return _answered!;
  }

  @override
  Future<bool> hasPermission() async => isAvailable && (_answered ?? false);

  @override
  Future<void> scheduleDaily({
    required int id,
    required int minuteOfDay,
    required String title,
    required String body,
  }) async {
    if (!isAvailable) return;
    if (scheduleError case final error?) throw error;
    log.add('schedule $id at $minuteOfDay');
    scheduled[id] = (
      minuteOfDay: minuteOfDay,
      title: title,
      body: body,
      date: null,
    );
  }

  @override
  Future<void> scheduleOnce({
    required int id,
    required DateTime date,
    required int minuteOfDay,
    required String title,
    required String body,
  }) async {
    if (!isAvailable) return;
    if (scheduleError case final error?) throw error;
    log.add('schedule $id on ${_dateText(date)} at $minuteOfDay');
    scheduled[id] = (
      minuteOfDay: minuteOfDay,
      title: title,
      body: body,
      date: DateTime.utc(date.year, date.month, date.day),
    );
  }

  static String _dateText(DateTime date) =>
      '${date.year}-${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  @override
  Future<void> cancelRange(int firstId, int lastId) async {
    if (!isAvailable) return;
    log.add('cancel $firstId-$lastId');
    scheduled.removeWhere((id, _) => id >= firstId && id <= lastId);
  }
}
