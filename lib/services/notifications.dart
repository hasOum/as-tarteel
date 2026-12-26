import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;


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

  /// The adhan plays to the end, or until the notification is opened or swiped away. As with any notification,
  /// it stays quiet when the phone is on silent.
  static NotificationDetails _adhan(String sound) => NotificationDetails(
        android: AndroidNotificationDetails(
          sound,
          sound == 'adhan_fajr' ? 'Fajr adhan · أذان الفجر' : 'Adhan · الأذان',
          channelDescription: 'The adhan at prayer time · الأذان عند دخول وقت الصلاة',
          importance: Importance.high,
          priority: Priority.high,
          sound: RawResourceAndroidNotificationSound(sound),
        ),
        iOS: const DarwinNotificationDetails(),
      );

  /// Android 12 and later ask the user to allow alarms at an exact time; without it the adhan can come some
  /// minutes late. Opens that phone setting if needed.
  static Future<void> requestExactTime() async {
    if (!supported) return;
    await init();
    final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    if (android != null && await android.canScheduleExactNotifications() == false) await android.requestExactAlarmsPermission();
  }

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

  /// Replaces all scheduled reminders with [notes].
  static Future<void> schedule(List<PlannedNote> notes) async {
    if (!supported) return;
    await init();
    await _plugin.cancelAll();
    final now = tz.TZDateTime.now(tz.local);
    final exact = await _plugin
            .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
            ?.canScheduleExactNotifications() ??
        false;
    for (final n in notes) {
      final tz.TZDateTime at;
      if (n.at != null) {
        at = tz.TZDateTime.from(n.at!, tz.local);
        if (!at.isAfter(now)) continue;
      } else {
        var d = tz.TZDateTime(tz.local, now.year, now.month, now.day, n.hour, n.minute);
        if (!d.isAfter(now)) d = d.add(const Duration(days: 1));
        at = d;
      }
      await _plugin.zonedSchedule(
        id: n.id,
        scheduledDate: at,
        notificationDetails: n.adhan == null ? _details : _adhan(n.adhan!),
        androidScheduleMode: exact && n.exact ? AndroidScheduleMode.exactAllowWhileIdle : AndroidScheduleMode.inexactAllowWhileIdle,
        title: n.title,
        body: n.body,
        matchDateTimeComponents: n.at == null ? DateTimeComponents.time : null,
      );
    }
  }
}

/// One notification: every day at [hour]:[minute], or once at [at].
class PlannedNote {
  const PlannedNote.daily(this.id, this.title, this.body, this.hour, this.minute)
      : at = null,
        exact = false,
        adhan = null;
  const PlannedNote.once(this.id, this.title, this.body, DateTime this.at, {this.exact = false, this.adhan})
      : hour = 0,
        minute = 0;
  final int id;
  final String title;
  final String body;
  final int hour;
  final int minute;
  final DateTime? at;

  /// At a prayer time, so it should not come late.
  final bool exact;

  /// The adhan to play, 'adhan' or 'adhan_fajr', or null for the phone's usual sound.
  final String? adhan;
}
