import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integrated_health_tracker/platform/notifications_adapter.dart';
import 'package:timezone/timezone.dart' as tz;

/// Stands in for the plug-in. It records the calls the adapter makes and
/// answers like an iPhone with two notifications pending.
class _FakePlugin extends Fake implements FlutterLocalNotificationsPlugin {
  final List<String> calls = [];
  InitializationSettings? initializedWith;
  final List<
    ({
      int id,
      String? title,
      String? body,
      tz.TZDateTime date,
      NotificationDetails details,
      DateTimeComponents? repeat,
    })
  >
  scheduled = [];
  final List<int> cancelled = [];
  List<int> pendingIds = [999, 1000, 1005, 1099, 1100, 2000];

  @override
  Future<bool?> initialize({
    required InitializationSettings settings,
    DidReceiveNotificationResponseCallback? onDidReceiveNotificationResponse,
    DidReceiveBackgroundNotificationResponseCallback?
    onDidReceiveBackgroundNotificationResponse,
  }) async {
    calls.add('initialize');
    initializedWith = settings;
    return true;
  }

  @override
  Future<void> zonedSchedule({
    required int id,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails notificationDetails,
    required AndroidScheduleMode androidScheduleMode,
    String? title,
    String? body,
    String? payload,
    DateTimeComponents? matchDateTimeComponents,
  }) async {
    calls.add('zonedSchedule');
    scheduled.add((
      id: id,
      title: title,
      body: body,
      date: scheduledDate,
      details: notificationDetails,
      repeat: matchDateTimeComponents,
    ));
  }

  @override
  Future<List<PendingNotificationRequest>> pendingNotificationRequests() async {
    calls.add('pendingNotificationRequests');
    return [
      for (final id in pendingIds)
        PendingNotificationRequest(id, null, null, null),
    ];
  }

  @override
  Future<void> cancel({required int id, String? tag}) async {
    calls.add('cancel');
    cancelled.add(id);
  }

  @override
  T? resolvePlatformSpecificImplementation<
    T extends FlutterLocalNotificationsPlatform
  >() => null;
}

void main() {
  group('off iOS', () {
    test(
      'reports "not available", asks for nothing and schedules nothing',
      () async {
        // Any call on this plug-in is recorded, so an empty record proves that
        // the adapter never touched it.
        final plugin = _FakePlugin();
        final adapter = NotificationsAdapter(isIOS: false, plugin: plugin);

        expect(adapter.isAvailable, isFalse);
        expect(await adapter.requestPermission(), isFalse);
        expect(await adapter.hasPermission(), isFalse);
        await adapter.scheduleDaily(
          id: 1000,
          minuteOfDay: 480,
          title: 'Title',
          body: 'Body',
        );
        await adapter.cancelRange(1000, 1099);
        expect(plugin.calls, isEmpty);
      },
    );

    test('is what a test run on the PC gets by default', () {
      expect(NotificationsAdapter().isAvailable, isFalse);
    });
  });

  group('on iOS', () {
    NotificationsAdapter adapterFor(_FakePlugin plugin) => NotificationsAdapter(
      isIOS: true,
      plugin: plugin,
      timeZoneName: () async => 'Europe/Bratislava',
    );

    test('AC-27.3 setting up the plug-in asks for no permission', () async {
      final plugin = _FakePlugin();

      await adapterFor(
        plugin,
      ).scheduleDaily(id: 1000, minuteOfDay: 480, title: 'Title', body: 'Body');

      final ios = plugin.initializedWith!.iOS!;
      expect(ios.requestAlertPermission, isFalse);
      expect(ios.requestSoundPermission, isFalse);
      expect(ios.requestBadgePermission, isFalse);
    });

    test('AC-27.1 AC-27.2 a notification repeats every day at its time of day, '
        'the next time that time comes', () async {
      final plugin = _FakePlugin();
      final adapter = adapterFor(plugin);

      await adapter.scheduleDaily(
        id: 1003,
        minuteOfDay: 13 * 60 + 5,
        title: 'The title',
        body: 'The body',
      );
      await adapter.scheduleDaily(
        id: 2000,
        minuteOfDay: 0,
        title: 'The title',
        body: 'The body',
      );

      expect(plugin.calls.where((call) => call == 'initialize'), hasLength(1));
      final [first, second] = plugin.scheduled;
      expect(
        (first.id, first.title, first.body),
        (1003, 'The title', 'The body'),
      );
      expect(first.repeat, DateTimeComponents.time);
      expect(first.details.iOS, isNotNull);
      expect(first.date.location.name, 'Europe/Bratislava');
      expect((first.date.hour, first.date.minute), (13, 5));
      expect((second.date.hour, second.date.minute), (0, 0));
      final now = tz.TZDateTime.now(tz.local);
      for (final date in [first.date, second.date]) {
        expect(date.isAfter(now), isTrue);
        expect(
          date.difference(now) <= const Duration(days: 1, hours: 1),
          isTrue,
        );
      }
    });

    test('AC-27.7 cancelling a range cancels the pending notifications in it, '
        'both ends included, and no others', () async {
      final plugin = _FakePlugin();

      await adapterFor(plugin).cancelRange(1000, 1099);

      expect(plugin.cancelled, [1000, 1005, 1099]);
    });

    test('permission is not granted when the plug-in says nothing', () async {
      final adapter = adapterFor(_FakePlugin());

      expect(await adapter.requestPermission(), isFalse);
      expect(await adapter.hasPermission(), isFalse);
    });
  });
}
