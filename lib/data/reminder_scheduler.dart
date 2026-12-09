import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/data/latest.dart' as tzdata;
import 'package:timezone/timezone.dart' as tz;

import '../domain/programme.dart';
import '../domain/reminder_plan.dart';

/// Schedules local meal and session reminders. A denied permission returns
/// without throwing. Push tokens are saved separately, and only after sign-in.
class ReminderScheduler {
  ReminderScheduler({FlutterLocalNotificationsPlugin? plugin}) : _plugin = plugin ?? FlutterLocalNotificationsPlugin();

  static final instance = ReminderScheduler();

  final FlutterLocalNotificationsPlugin _plugin;
  var _ready = false;

  Future<void> init() async {
    if (_ready) return;
    tzdata.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kolkata'));
    const settings = InitializationSettings(
      // Adaptive launcher icons are not valid notification small icons.
      android: AndroidInitializationSettings('@drawable/ic_stat_see'),
      iOS: DarwinInitializationSettings(),
    );
    await _plugin.initialize(settings);
    await _plugin
        .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(
          const AndroidNotificationChannel(
            'see_reminders_v2',
            'Session reminders',
            description: 'Meal and session reminders for 18SEE',
            importance: Importance.high,
          ),
        );
    _ready = true;
  }

  Future<void> reschedule(
    List<ProgrammeSession> sessions, {
    Set<String> starredIds = const {},
  }) async {
    if (kIsWeb) return;
    if (!_ready) {
      try {
        await init();
      } catch (error, stack) {
        debugPrint('Reminders did not start: $error\n$stack');
        return;
      }
    }
    try {
      final android = _plugin.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
      final ios = _plugin.resolvePlatformSpecificImplementation<IOSFlutterLocalNotificationsPlugin>();
      final androidGranted = await android?.requestNotificationsPermission();
      final iosGranted = await ios?.requestPermissions(alert: true, badge: false, sound: true);
      if (androidGranted == false || iosGranted == false) return;
      await _plugin.cancelAll();
      const details = NotificationDetails(
        android: AndroidNotificationDetails(
          'see_reminders_v2',
          'Session reminders',
          channelDescription: 'Meal and session reminders for 18SEE',
          icon: '@drawable/ic_stat_see',
          importance: Importance.high,
          priority: Priority.high,
          category: AndroidNotificationCategory.reminder,
        ),
        iOS: DarwinNotificationDetails(),
      );
      final plan = planReminders(sessions, DateTime.now(), starredIds: starredIds);
      debugPrint('Scheduled ${plan.length} reminders');
      for (final reminder in plan) {
        await _plugin.zonedSchedule(
          reminder.id,
          reminder.title,
          reminder.body,
          tz.TZDateTime.from(reminder.when.toUtc(), tz.UTC),
          details,
          androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (error, stack) {
      debugPrint('Reminders were not scheduled: $error\n$stack');
    }
  }
}
