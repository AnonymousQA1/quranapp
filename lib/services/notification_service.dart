import 'dart:io';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:quran_app/services/prayer_time_service.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:android_intent_plus/android_intent.dart';
import 'package:android_intent_plus/flag.dart';

class NotificationService {
  static final _notifications = FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tzdata.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const ios = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );
    const settings = InitializationSettings(android: android, iOS: ios);

    await _notifications.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
    );

    await _notifications
        .resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>()
        ?.requestPermissions(alert: true, badge: true, sound: true);
  }

  static Future<void> requestExactAlarmPermission() async {
    if (Platform.isAndroid) {
      final androidPlugin = _notifications.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidPlugin?.requestExactAlarmsPermission() ?? false;

      if (!granted) {
        const intent = AndroidIntent(
          action: 'android.settings.REQUEST_SCHEDULE_EXACT_ALARM',
          flags: <int>[Flag.FLAG_ACTIVITY_NEW_TASK],
        );
        await intent.launch();
      }
    }
  }

  static Future<void> scheduleAllTodayPrayersFromAPI() async {
    await requestExactAlarmPermission();

    final pt = await fetchPrayerTimesFromAPI();

    final prayers = {
      1: {'title': 'Bomdod', 'time': pt.fajr},
      2: {'title': 'Peshin', 'time': pt.dhuhr},
      3: {'title': 'Asr', 'time': pt.asr},
      4: {'title': 'Shom', 'time': pt.maghrib},
      5: {'title': 'Xufton', 'time': pt.isha},
    };

    for (var entry in prayers.entries) {
      final time = tz.TZDateTime.from(entry.value['time'] as DateTime, tz.local);

      await _notifications.zonedSchedule(
        entry.key,
        '${entry.value['title']} vaqti!',
        'Namozga shoshiling! Najotga shoshiling!',
        time,
        NotificationDetails(
          android: AndroidNotificationDetails(
            'prayer_channel',
            'Namoz Vaqtlari',
            channelDescription: 'Prayer times notifications',
            importance: Importance.max,
            priority: Priority.high,
          ),
          iOS: DarwinNotificationDetails(),
        ),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,  // new param replacing androidAllowWhileIdle
        matchDateTimeComponents: DateTimeComponents.time,
      );

    }
  }

  static Future<void> showTestNotification() async {
    final now = tz.TZDateTime.now(tz.local).add(const Duration(seconds: 5)); // 5s later

    await _notifications.zonedSchedule(
      999,
      'Test Notification',
      'Namozga shoshiling! Najotga shoshiling!',
      now,
      const NotificationDetails(
        android: AndroidNotificationDetails(
          'test_channel',
          'Test Notifications',
          channelDescription: 'Testing setup',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ), androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
    );

    print('✅ Test notification scheduled for 5 seconds later');
  }
}

@pragma('vm:entry-point')
void _onDidReceiveLocalNotification(
    int id,
    String? title,
    String? body,
    String? payload,
    ) {
  print('📲 iOS <10 Notification: $title | $body');
}

@pragma('vm:entry-point')
void _onNotificationResponse(NotificationResponse details) {
  print('✅ Notification tapped! Payload: ${details.payload}');
}
