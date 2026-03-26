import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance = NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _notifications =
      FlutterLocalNotificationsPlugin();

  static const int _weeklyReminderId = 1001;
  static const int _cleanNowId = 1002;
  static const int _storageWarningId = 1003;

  static const String _weeklyChannelId = 'weekly_reminder';
  static const String _successChannelId = 'clean_success';
  static const String _warningChannelId = 'storage_warning';

  Future<void> initialize() async {
    tz.initializeTimeZones();

    const androidSettings =
        AndroidInitializationSettings('@mipmap/ic_launcher');

    const iosSettings = DarwinInitializationSettings(
      requestAlertPermission: true,
      requestBadgePermission: true,
      requestSoundPermission: true,
    );

    const initSettings =
        InitializationSettings(android: androidSettings, iOS: iosSettings);

    await _notifications.initialize(
      initSettings,
      onDidReceiveNotificationResponse: _onNotificationResponse,
      onDidReceiveBackgroundNotificationResponse:
          _onBackgroundNotificationResponse,
    );

    await _requestPermissions();
  }

  Future<void> _requestPermissions() async {
    final androidPlugin = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    try {
      await androidPlugin?.requestNotificationsPermission();
      await androidPlugin?.requestExactAlarmsPermission();
    } catch (e) {
      debugPrint('Notification permission error: $e');
    }
  }

  void _onNotificationResponse(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.id}');
  }

  @pragma('vm:entry-point')
  static void _onBackgroundNotificationResponse(NotificationResponse response) {
    debugPrint('Background notification tapped: ${response.id}');
  }

  Future<void> scheduleWeeklyCleanReminder() async {
    final androidDetails = AndroidNotificationDetails(
      _weeklyChannelId,
      'Weekly Clean Reminder',
      channelDescription: 'Reminds you to clean your phone storage weekly',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: const Color(0xFF2ECC71),
      largeIcon: const DrawableResourceAndroidBitmap('@mipmap/ic_launcher'),
      styleInformation: const BigTextStyleInformation(
        '🧹 Your phone storage might be getting full! Tap to scan and free up space now.',
        contentTitle: 'Time to Clean!',
        summaryText: 'Storage Cleaner',
      ),
      enableVibration: true,
      playSound: true,
    );

    // FIX: day+7 can overflow the month; use Duration instead.
    final now = tz.TZDateTime.now(tz.local);
    final scheduledDate = now.add(const Duration(days: 7));
    // Normalise to 10:00 AM on that day
    final targetDate = tz.TZDateTime(
      tz.local,
      scheduledDate.year,
      scheduledDate.month,
      scheduledDate.day,
      10,
    );

    try {
      await _notifications.zonedSchedule(
        _weeklyReminderId,
        '🧹 Time to Clean Your Phone!',
        'Your phone might be slowing down. Free up space in seconds!',
        targetDate,
        NotificationDetails(android: androidDetails),
        androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      );
    } catch (e) {
      debugPrint('Failed to schedule weekly reminder: $e');
    }
  }

  Future<void> showCleanSuccessNotification(String freedSpace) async {
    final androidDetails = AndroidNotificationDetails(
      _successChannelId,
      'Cleaning Success',
      channelDescription: 'Notifications after successful cleaning',
      importance: Importance.high,
      priority: Priority.high,
      icon: '@mipmap/ic_launcher',
      color: const Color(0xFF2ECC71),
      enableVibration: true,
      playSound: true,
      styleInformation: BigTextStyleInformation(
        '🎉 You successfully freed $freedSpace of storage space. Your phone is faster now!',
        contentTitle: 'Cleaning Complete!',
        summaryText: 'Storage Cleaner',
      ),
    );

    try {
      await _notifications.show(
        _cleanNowId,
        '🎉 Cleaning Complete!',
        'You freed $freedSpace of storage space. Great job!',
        NotificationDetails(android: androidDetails),
      );
    } catch (e) {
      debugPrint('showCleanSuccessNotification error: $e');
    }
  }

  Future<void> showStorageWarningNotification(String usedPercent) async {
    final androidDetails = AndroidNotificationDetails(
      _warningChannelId,
      'Storage Warning',
      channelDescription: 'Alerts when storage is running low',
      importance: Importance.max,
      priority: Priority.max,
      icon: '@mipmap/ic_launcher',
      color: const Color(0xFFE74C3C),
      enableVibration: true,
      playSound: true,
      styleInformation: BigTextStyleInformation(
        '⚠️ Your phone storage is $usedPercent full. Clean it now to keep your phone running fast.',
        contentTitle: 'Storage Running Low!',
        summaryText: 'Storage Cleaner',
      ),
    );

    try {
      await _notifications.show(
        _storageWarningId,
        '⚠️ Storage Running Low!',
        'Your phone is $usedPercent full. Tap to clean now!',
        NotificationDetails(android: androidDetails),
      );
    } catch (e) {
      debugPrint('showStorageWarningNotification error: $e');
    }
  }

  Future<void> cancelWeeklyReminder() async =>
      _notifications.cancel(_weeklyReminderId);

  Future<void> cancelAll() async => _notifications.cancelAll();

  Future<bool> areNotificationsEnabled() async {
    final plugin = _notifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>();
    return await plugin?.areNotificationsEnabled() ?? false;
  }
}
