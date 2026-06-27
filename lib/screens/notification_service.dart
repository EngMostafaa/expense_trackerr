// lib/services/notification_service.dart

import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  // تهيئة الإشعارات
  static Future<void> init() async {
    tz.initializeTimeZones();

    const initializationSettings = InitializationSettings(
      android: AndroidInitializationSettings('@mipmap/ic_launcher'),

      iOS: DarwinInitializationSettings(),
    );

    await _notifications.initialize(settings: initializationSettings);

    // Android 13+
    await _notifications
        .resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin
        >()
        ?.requestNotificationsPermission();
  }

  // إشعار فوري
  static Future<void> showNotification({
    required int id,
    required String title,
    required String body,
    String? payload,
  }) async {
    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'budget_channel',
        'تنبيهات الميزانية',

        channelDescription: 'إشعارات الميزانية والمصاريف',

        importance: Importance.high,

        priority: Priority.high,

        icon: '@mipmap/ic_launcher',
      ),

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

  // تنبيه الميزانية
  static Future<void> sendBudgetAlert({
    required String category,
    required double spent,
    required double budget,
    required bool isExceeded,
  }) async {
    if (budget <= 0) return;

    final percentage = (spent / budget) * 100;

    final remaining = budget - spent;

    String title;
    String body;

    if (isExceeded) {
      title = 'تجاوزت الميزانية';

      body =
          'تجاوزت ميزانية $category بمبلغ '
          '${remaining.abs().toStringAsFixed(2)} ج.م';
    } else if (percentage >= 90) {
      title = 'تنبيه الميزانية';

      body =
          'استخدمت ${percentage.toStringAsFixed(1)}% '
          'من ميزانية $category';
    } else if (percentage >= 80) {
      title = 'الميزانية قربت تخلص';

      body =
          'استخدمت ${percentage.toStringAsFixed(1)}% '
          'والمتبقي ${remaining.toStringAsFixed(2)} ج.م';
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

  // تذكير يومي
  static Future<void> scheduleDailyReminder() async {
    final prefs = await SharedPreferences.getInstance();

    final enabled = prefs.getBool('daily_reminder') ?? true;

    if (!enabled) return;

    final now = tz.TZDateTime.now(tz.local);

    var scheduledDate = tz.TZDateTime(
      tz.local,

      now.year,
      now.month,
      now.day,

      21,
      0,
    );

    if (scheduledDate.isBefore(now)) {
      scheduledDate = scheduledDate.add(const Duration(days: 1));
    }

    const details = NotificationDetails(
      android: AndroidNotificationDetails(
        'daily_reminder_channel',
        'التذكير اليومي',

        channelDescription: 'تذكير بإضافة المصروفات اليومية',

        importance: Importance.defaultImportance,

        priority: Priority.defaultPriority,

        icon: '@mipmap/ic_launcher',
      ),

      iOS: DarwinNotificationDetails(),
    );

    await _notifications.zonedSchedule(
      id: 999,

      title: 'تذكير يومي',

      body: 'هل سجلت مصاريفك اليوم؟',

      scheduledDate: scheduledDate,

      notificationDetails: details,

      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,

      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  // إلغاء التذكير
  static Future<void> cancelScheduledNotifications() async {
    await _notifications.cancel(id: 999);
  }

  // تشغيل / إيقاف التذكير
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
