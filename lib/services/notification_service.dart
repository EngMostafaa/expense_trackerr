// lib/services/notification_service.dart

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;
import 'package:shared_preferences/shared_preferences.dart';

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> init() async {
    tz.initializeTimeZones();

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');

    const ios = DarwinInitializationSettings();

    const settings = InitializationSettings(android: android, iOS: ios);

    await _notifications.initialize(settings: settings);

    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const androidDetails = AndroidNotificationDetails(
      'budget_channel',
      'تنبيهات الميزانية',
      channelDescription: 'تنبيهات المصاريف',

      importance: Importance.high,
      priority: Priority.high,

      icon: '@mipmap/ic_launcher',
    );

    const details = NotificationDetails(
      android: androidDetails,
      iOS: DarwinNotificationDetails(),
    );

    await _notifications.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: details,
      payload: payload,
    );
  }

  static Future<void> sendBudgetAlert({
    required String category,
    required double spent,
    required double budget,
    required bool isExceeded,
  }) async {
    if (budget <= 0) return;

    final percent = (spent / budget) * 100;

    final remaining = budget - spent;

    String title;
    String body;

    if (isExceeded) {
      title = 'تجاوزت الميزانية';

      body =
          'تجاوزت ميزانية $category بمبلغ '
          '${remaining.abs().toStringAsFixed(2)} ج.م';
    } else if (percent >= 90) {
      title = 'تنبيه الميزانية';

      body =
          'استخدمت ${percent.toStringAsFixed(1)}% '
          'والمتبقي ${remaining.toStringAsFixed(2)} ج.م';
    } else if (percent >= 80) {
      title = 'الميزانية قربت تخلص';

      body = 'استخدمت ${percent.toStringAsFixed(1)}%';
    } else {
      return;
    }

    await showNotification(
      id: DateTime.now().millisecondsSinceEpoch % 100000,

      title: title,
      body: body,
      payload: 'budget_alert',
    );
  }

  static Future<void> scheduleDailyReminder() async {
    final prefs = await SharedPreferences.getInstance();

    final enabled = prefs.getBool('daily_reminder') ?? true;

    if (!enabled) return;

    final now = tz.TZDateTime.now(tz.local);

    var time = tz.TZDateTime(tz.local, now.year, now.month, now.day, 21, 0);

    if (time.isBefore(now)) {
      time = time.add(const Duration(days: 1));
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_channel',
        'تذكير يومي',

        channelDescription: 'تذكير تسجيل المصاريف',

        importance: Importance.low,

        priority: Priority.low,

        icon: '@mipmap/ic_launcher',
      ),

      iOS: DarwinNotificationDetails(),
    );

    await _notifications.zonedSchedule(
      id: 999,

      title: 'تذكير يومي',

      body: 'هل سجلت مصاريفك اليوم؟',

      scheduledDate: time,

      notificationDetails: details,

      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,

      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  static Future<void> cancelScheduledNotifications() async {
    await _notifications.cancel(id: 999);
  }

  static Future<void> toggleDailyReminder(bool enabled) async {
    final prefs = await SharedPreferences.getInstance();

    await prefs.setBool('daily_reminder', enabled);

    if (enabled) {
      await scheduleDailyReminder();
    } else {
      await cancelScheduledNotifications();
    }
  }
}
