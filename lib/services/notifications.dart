import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../models/models.dart';

/// Daily local reminders (Android and iPhone; not on the web).
class Notifications {
  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  static bool get supported => !kIsWeb;

  static Future<void> init() async {
    if (!supported || _ready) return;
    tzdata.initializeTimeZones();
    try {
      final info = await FlutterTimezone.getLocalTimezone();
      tz.setLocalLocation(tz.getLocation(info.identifier));
    } catch (_) {
      // Keep UTC if the device time zone is unknown.
    }
    const settings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),
      iOS: DarwinInitializationSettings(
        requestAlertPermission: false,
        requestBadgePermission: false,
        requestSoundPermission: false,
      ),
    );
    await _plugin.initialize(settings: settings);
    _ready = true;
  }

  static Future<bool> requestPermission() async {
    if (!supported) return false;
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null) return await android.requestNotificationsPermission() ?? false;
    final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
    if (ios != null) return await ios.requestPermissions(alert: true, badge: true, sound: true) ?? false;
    return false;
  }

  static const _details = NotificationDetails(
    android: AndroidNotificationDetails(
      'daily_reminders',
      'Daily reminders',
      channelDescription: 'Hifz and muraja\'ah reminders',
      importance: Importance.high,
      priority: Priority.high,
    ),
    iOS: DarwinNotificationDetails(),
  );

  /// Shows a notification right away, to check that reminders reach the phone.
  static Future<void> showNow(String title, String body) async {
    if (!supported) return;
    await init();
    await _plugin.show(id: 1, title: title, body: body, notificationDetails: _details);
  }

  /// How many reminders are scheduled on this phone.
  static Future<int> pendingCount() async {
    if (!supported) return 0;
    await init();
    return (await _plugin.pendingNotificationRequests()).length;
  }

  /// Replaces all scheduled reminders with [reminders]. [titles] maps reminder id to its text.
  static Future<void> schedule(List<Reminder> reminders, Map<String, String> titles, String body) async {
    if (!supported) return;
    await init();
    await _plugin.cancelAll();
    const details = _details;
    for (var i = 0; i < reminders.length; i++) {
      final r = reminders[i];
      if (!r.enabled) continue;
      final now = tz.TZDateTime.now(tz.local);
      var at = tz.TZDateTime(tz.local, now.year, now.month, now.day, r.hour, r.minute);
      if (!at.isAfter(now)) at = at.add(const Duration(days: 1));
      await _plugin.zonedSchedule(
        id: 100 + i,
        scheduledDate: at,
        notificationDetails: details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        title: titles[r.id] ?? 'As Tarteel',
        body: body,
        matchDateTimeComponents: DateTimeComponents.time,
      );
    }
  }
}
