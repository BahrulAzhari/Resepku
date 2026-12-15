import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:flutter_timezone/flutter_timezone.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class NotificationService {
  static final NotificationService instance =
  NotificationService._internal();

  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
  FlutterLocalNotificationsPlugin();

  // Inisialisasi notifikasi dan zona waktu
  Future<void> init() async {
    tz.initializeTimeZones();

    final timezoneInfo =
    await FlutterTimezone.getLocalTimezone();

    tz.setLocalLocation(
      tz.getLocation(timezoneInfo.identifier),
    );

    const androidSettings =
    AndroidInitializationSettings('@mipmap/ic_launcher');

    const initializationSettings = InitializationSettings(
      android: androidSettings,
    );

    await _notifications.initialize(
      settings: initializationSettings,
    );

    // Meminta izin notifikasi Android
    await _notifications
        .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  // Menjadwalkan notifikasi
  Future<void> scheduleNotification({
    required int id,
    required String mealName,
    required String planDate,
    required String planTime,
  }) async {
    final dateParts = planDate.split('-');
    final timeParts = planTime.split(':');

    final scheduledDate = tz.TZDateTime(
      tz.local,
      int.parse(dateParts[0]),
      int.parse(dateParts[1]),
      int.parse(dateParts[2]),
      int.parse(timeParts[0]),
      int.parse(timeParts[1]),
    );

    // Jangan menjadwalkan waktu yang sudah lewat
    if (!scheduledDate.isAfter(tz.TZDateTime.now(tz.local))) {
      return;
    }

    const androidDetails = AndroidNotificationDetails(
      'meal_planner_channel',
      'Meal Planner',
      channelDescription: 'Pengingat jadwal memasak ResepKu',
      importance: Importance.max,
      priority: Priority.high,
    );

    const notificationDetails = NotificationDetails(
      android: androidDetails,
    );

    await _notifications.zonedSchedule(
      id: id,
      title: 'Waktunya Memasak!',
      body: 'Jangan lupa memasak $mealName sesuai jadwal.',
      scheduledDate: scheduledDate,
      notificationDetails: notificationDetails,
      androidScheduleMode:
      AndroidScheduleMode.inexactAllowWhileIdle,
    );
  }

  // Membatalkan notifikasi
  Future<void> cancelNotification(int id) async {
    await _notifications.cancel(id: id);
  }
}
