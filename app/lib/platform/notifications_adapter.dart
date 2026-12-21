import 'dart:io' show Platform;

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
// The whole database, with the names that are only links to another zone, such
// as Europe/Bratislava, which a phone can report.
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

/// A thin wrapper around `flutter_local_notifications` (DESIGN §3).
///
/// It schedules notifications that repeat every day at a fixed time, and single
/// ones for one day (DESIGN §8.5), and cancels them again. On any platform other than iOS it is "not available": it
/// asks for nothing and schedules nothing.
class NotificationsAdapter {
  NotificationsAdapter({
    bool? isIOS,
    FlutterLocalNotificationsPlugin? plugin,
    Future<String> Function()? timeZoneName,
  }) : isAvailable = isIOS ?? Platform.isIOS,
       _injectedPlugin = plugin,
       _timeZoneName = timeZoneName ?? _deviceTimeZoneName;

  /// Whether notifications can be used on this device.
  final bool isAvailable;

  final FlutterLocalNotificationsPlugin? _injectedPlugin;
  final Future<String> Function() _timeZoneName;

  // Created on first use, so nothing of the plug-in is touched off iOS.
  late final FlutterLocalNotificationsPlugin _plugin =
      _injectedPlugin ?? FlutterLocalNotificationsPlugin();
  bool _ready = false;

  static Future<String> _deviceTimeZoneName() async =>
      (await FlutterTimezone.getLocalTimezone()).identifier;

  Future<void> _prepare() async {
    if (!_ready) {
      tz_data.initializeTimeZones();
      await _plugin.initialize(
        settings: const InitializationSettings(
          // Nothing is asked for here: iOS is asked only by
          // [requestPermission], when the first reminder is switched on.
          iOS: DarwinInitializationSettings(
            requestAlertPermission: false,
            requestBadgePermission: false,
            requestSoundPermission: false,
          ),
        ),
      );
      _ready = true;
    }
    // Asked every time, because the phone's time zone can change while the app
    // is open.
    tz.setLocalLocation(tz.getLocation(await _timeZoneName()));
  }

  IOSFlutterLocalNotificationsPlugin? get _ios => _plugin
      .resolvePlatformSpecificImplementation<
        IOSFlutterLocalNotificationsPlugin
      >();

  /// Shows the iOS permission sheet, if iOS still needs an answer. True if
  /// notifications are allowed afterwards. False if they are not, or are not
  /// available.
  Future<bool> requestPermission() async {
    if (!isAvailable) return false;
    await _prepare();
    final granted = await _ios?.requestPermissions(alert: true, sound: true);
    return granted ?? false;
  }

  /// Whether notifications are allowed now. It never asks.
  Future<bool> hasPermission() async {
    if (!isAvailable) return false;
    await _prepare();
    final options = await _ios?.checkPermissions();
    return options?.isEnabled ?? false;
  }

  /// Schedules a notification at [minuteOfDay] (minutes after midnight, local
  /// time) that repeats every day. A notification with the same [id] is
  /// replaced.
  Future<void> scheduleDaily({
    required int id,
    required int minuteOfDay,
    required String title,
    required String body,
  }) async {
    if (!isAvailable) return;
    await _prepare();
    final now = tz.TZDateTime.now(tz.local);
    var first = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      minuteOfDay ~/ 60,
      minuteOfDay % 60,
    );
    if (!first.isAfter(now)) {
      first = tz.TZDateTime(
        tz.local,
        now.year,
        now.month,
        now.day + 1,
        minuteOfDay ~/ 60,
        minuteOfDay % 60,
      );
    }
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: first,
      notificationDetails: const NotificationDetails(
        iOS: DarwinNotificationDetails(),
      ),
      // Only used on Android, which the app does not run on.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      // Repeat every day at this time of day.
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  /// Schedules one notification, once, at [minuteOfDay] (minutes after midnight,
  /// local time) on the day [date] (only its year, month and day count). A
  /// notification with the same [id] is replaced. A moment that has already
  /// passed schedules nothing.
  Future<void> scheduleOnce({
    required int id,
    required DateTime date,
    required int minuteOfDay,
    required String title,
    required String body,
  }) async {
    if (!isAvailable) return;
    await _prepare();
    final at = tz.TZDateTime(
      tz.local,
      date.year,
      date.month,
      date.day,
      minuteOfDay ~/ 60,
      minuteOfDay % 60,
    );
    if (!at.isAfter(tz.TZDateTime.now(tz.local))) return;
    await _plugin.zonedSchedule(
      id: id,
      title: title,
      body: body,
      scheduledDate: at,
      notificationDetails: const NotificationDetails(
        iOS: DarwinNotificationDetails(),
      ),
      // Only used on Android, which the app does not run on.
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  /// Cancels every scheduled notification whose id is from [firstId] to
  /// [lastId], both included.
  Future<void> cancelRange(int firstId, int lastId) async {
    if (!isAvailable) return;
    await _prepare();
    final pending = await _plugin.pendingNotificationRequests();
    for (final request in pending) {
      if (request.id >= firstId && request.id <= lastId) {
        await _plugin.cancel(id: request.id);
      }
    }
  }
}
