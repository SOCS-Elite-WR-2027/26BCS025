import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tz;
import 'package:timezone/timezone.dart' as tz;

import '../models/reminder_config.dart';

/// Result of attempting to schedule or inspect local notifications.
class NotificationScheduleResult {
  const NotificationScheduleResult({
    required this.scheduled,
    required this.message,
  });

  final bool scheduled;
  final String message;
}

/// Manages local deadline, drive, and round reminders with denial handling.
class NotificationService {
  NotificationService({FlutterLocalNotificationsPlugin? plugin})
      : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  final FlutterLocalNotificationsPlugin _plugin;
  bool _initialized = false;
  bool _permissionGranted = false;

  static const String deliveryLimitationsNote =
      'Local notifications depend on OS permission and Android battery optimization settings. '
      'Keep reminders enabled and check the app dashboard if your device restricts background alarms.';

  Future<void> initialize() async {
    if (_initialized) return;
    try {
      tz.initializeTimeZones();
      const androidSettings =
          AndroidInitializationSettings('@mipmap/ic_launcher');
      const initSettings = InitializationSettings(android: androidSettings);
      await _plugin.initialize(initSettings);
      _initialized = true;
      await refreshPermissionStatus();
    } catch (_) {
      // Unsupported platforms (e.g., headless unit tests) fail gracefully.
      _initialized = false;
    }
  }

  Future<bool> refreshPermissionStatus() async {
    if (kIsWeb) {
      _permissionGranted = false;
      return false;
    }
    try {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final enabled = await androidImpl?.areNotificationsEnabled();
      _permissionGranted = enabled ?? true;
    } catch (_) {
      _permissionGranted = false;
    }
    return _permissionGranted;
  }

  Future<bool> requestPermission() async {
    try {
      final androidImpl = _plugin.resolvePlatformSpecificImplementation<
          AndroidFlutterLocalNotificationsPlugin>();
      final granted = await androidImpl?.requestNotificationsPermission();
      _permissionGranted = granted ?? await refreshPermissionStatus();
    } catch (_) {
      _permissionGranted = false;
    }
    return _permissionGranted;
  }

  Future<bool> hasPermission() async => refreshPermissionStatus();

  Future<NotificationScheduleResult> scheduleReminder(
    ReminderConfig config,
  ) async {
    if (!config.isEnabled) {
      await cancelReminder(config.notificationId);
      return const NotificationScheduleResult(
        scheduled: false,
        message: 'Reminder saved as disabled.',
      );
    }

    final trigger = config.triggerAt;
    if (trigger.isBefore(DateTime.now())) {
      return const NotificationScheduleResult(
        scheduled: false,
        message:
            'Reminder time is already in the past; saved locally without OS alarm.',
      );
    }

    await initialize();
    final allowed = await refreshPermissionStatus();
    if (!allowed) {
      return const NotificationScheduleResult(
        scheduled: false,
        message:
            'Notification permission denied. Reminder saved in-app; enable notifications in Settings to receive alerts.',
      );
    }

    try {
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'campus_place_reminders',
          'Placement Deadlines & Rounds',
          channelDescription:
              'Local reminders for application deadlines, drive dates, and interview rounds.',
          importance: Importance.high,
          priority: Priority.high,
        ),
      );
      await _plugin.zonedSchedule(
        config.notificationId,
        'CampusPlace Reminder',
        config.title,
        tz.TZDateTime.from(trigger, tz.local),
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
      );
      return const NotificationScheduleResult(
        scheduled: true,
        message: 'Local reminder scheduled.',
      );
    } catch (_) {
      return const NotificationScheduleResult(
        scheduled: false,
        message:
            'Reminder saved locally, but the OS rejected scheduling. Check device notification settings.',
      );
    }
  }

  Future<void> cancelReminder(int notificationId) async {
    try {
      await _plugin.cancel(notificationId);
    } catch (_) {}
  }

  Future<void> cancelAll() async {
    try {
      await _plugin.cancelAll();
    } catch (_) {}
  }
}
