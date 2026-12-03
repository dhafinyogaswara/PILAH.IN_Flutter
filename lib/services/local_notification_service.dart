import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest_all.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

class LocalNotificationService {
  LocalNotificationService._();

  static final LocalNotificationService instance = LocalNotificationService._();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _isInitialized = false;

  static const int _dailyReminderId = 1001;
  static const int _quizReminderId = 1002;
  static const int _testPopupId = 1999;

  static const AndroidNotificationDetails _androidDetails =
      AndroidNotificationDetails(
    'pilahin_reminders_channel',
    'Pengingat PILAH.IN',
    channelDescription:
        'Notifikasi pengingat pilah sampah harian dan latihan kuis PILAH.IN',
    importance: Importance.max,
    priority: Priority.high,
  );

  static const NotificationDetails _notificationDetails = NotificationDetails(
    android: _androidDetails,
  );

  Future<void> init() async {
    if (_isInitialized) return;

    tz.initializeTimeZones();
    try {
      tz.setLocalLocation(tz.getLocation('Asia/Jakarta'));
    } catch (_) {
      tz.setLocalLocation(tz.UTC);
    }

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');
    const initSettings = InitializationSettings(android: androidSettings);

    await _plugin.initialize(settings: initSettings);

    final androidPlugin = _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.requestNotificationsPermission();

    _isInitialized = true;
  }

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day,
      hour,
      minute,
    );
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  Future<void> setDailyReminder(bool enabled) async {
    await init();
    if (!enabled) {
      await _plugin.cancel(id: _dailyReminderId);
      return;
    }

    await _plugin.zonedSchedule(
      id: _dailyReminderId,
      title: 'Waktunya Pilah Sampah!',
      body: 'Yuk pisahkan sampah organik & anorganik hari ini lalu catat di PILAH.IN.',
      scheduledDate: _nextInstanceOfTime(18, 0),
      notificationDetails: _notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> setQuizReminder(bool enabled) async {
    await init();
    if (!enabled) {
      await _plugin.cancel(id: _quizReminderId);
      return;
    }

    await _plugin.zonedSchedule(
      id: _quizReminderId,
      title: 'Latihan Kuis PILAH.IN',
      body: 'Asah ketepatan pemilahan sampah kamu lewat kuis singkat hari ini.',
      scheduledDate: _nextInstanceOfTime(20, 0),
      notificationDetails: _notificationDetails,
      androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
      matchDateTimeComponents: DateTimeComponents.time,
    );
  }

  Future<void> showTestNotification({
    String title = 'Test Notifikasi PILAH.IN',
    String body = 'Notifikasi pop-up lokal berhasil muncul di HP!',
  }) async {
    await init();
    await _plugin.show(
      id: _testPopupId,
      title: title,
      body: body,
      notificationDetails: _notificationDetails,
    );
  }

  Future<void> showInstantNotification({
    required int id,
    required String title,
    required String body,
  }) async {
    await init();
    await _plugin.show(
      id: id,
      title: title,
      body: body,
      notificationDetails: _notificationDetails,
    );
  }
}