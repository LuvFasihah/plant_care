import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;
import 'package:timezone/data/latest.dart' as tz;

class NotificationService {
  static final NotificationService _instance =
      NotificationService._internal();
  factory NotificationService() => _instance;
  NotificationService._internal();

  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  static const int wateringId     = 1;
  static const int treatmentId    = 2;
  static const int morningCheckId = 3;
  static const int weeklyId       = 4;

  // ── Initialise ─────────────────────────────────────────────

  Future<void> init() async {
    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kuala_Lumpur'));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  void _onNotificationTap(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }

  // ── Channel helper ─────────────────────────────────────────

  NotificationDetails _details({
    required String channelId,
    required String channelName,
    String? channelDesc,
    Importance importance = Importance.high,
    Priority priority = Priority.high,
  }) {
    return NotificationDetails(
      android: AndroidNotificationDetails(
        channelId,
        channelName,
        channelDescription: channelDesc,
        importance: importance,
        priority: priority,
        icon: '@mipmap/ic_launcher',
        playSound: true,
        enableVibration: true,
      ),
    );
  }

  // ── Daily watering reminder ────────────────────────────────

  Future<void> scheduleDailyWateringReminder({
    int hour = 7,
    int minute = 0,
  }) async {
    await _plugin.zonedSchedule(
      wateringId,
      'Time to water your plants!',
      'Morning watering keeps fungal diseases away.',
       _nextInstanceOfTime(hour, minute),
      _details(
        channelId: 'watering_reminder',
        channelName: 'Watering reminders',  
      ),
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'watering',
    );
  }

  // ── Treatment reminder ─────────────────────────────────────

  Future<void> scheduleTreatmentReminder({
    required String plantName,
    required String treatment,
    int hour = 18,
    int minute = 0,
    int daysFromNow = 1,
  }) async {
    final now = tz.TZDateTime.now(tz.local);
    final when = tz.TZDateTime(
      tz.local,
      now.year,
      now.month,
      now.day + daysFromNow,
      hour,
      minute,
      0,
    );

    final details = _details(
      channelId: 'treatment_reminder',
      channelName: 'Treatment reminders',
    );
    await _plugin.zonedSchedule(
      treatmentId,
      'Treatment reminder — $plantName',
      treatment,
      when,
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      payload: 'treatment_$plantName',
    );
  }

  // ── Morning plant check ────────────────────────────────────

  Future<void> scheduleMorningCheckReminder({
    int hour = 8,
    int minute = 30,
  }) async {
    final details = _details(
      channelId: 'morning_check',
      channelName: 'Morning check',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    await _plugin.zonedSchedule(
      morningCheckId,
      'Morning plant check',
      'Inspect your plants for early disease symptoms.',
      _nextInstanceOfTime(hour, minute),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'morning_check',
    );
  }

  // ── Weekly summary ─────────────────────────────────────────

  Future<void> scheduleWeeklySummary({
    int weekday = DateTime.sunday,
    int hour = 9,
    int minute = 0,
  }) async {
    final details = _details(
      channelId: 'weekly_summary',
      channelName: 'Weekly summary',
      importance: Importance.defaultImportance,
      priority: Priority.defaultPriority,
    );
    await _plugin.zonedSchedule(
      weeklyId,
      'Weekly plant health summary',
      'Review your plant scans and plan your care routine.',
      _nextInstanceOfWeekday(weekday, hour, minute),
      details,
      androidScheduleMode: AndroidScheduleMode.exactAllowWhileIdle,
      uiLocalNotificationDateInterpretation: UILocalNotificationDateInterpretation.absoluteTime,
      matchDateTimeComponents: DateTimeComponents.dayOfWeekAndTime,
      payload: 'weekly_summary',
    );
  }

  // ── Immediate notification ─────────────────────────────────

  Future<void> showImmediate({
    required String title,
    required String body,
    String? payload,
  }) async {
    final details = _details(
      channelId: 'general',
      channelName: 'General',
    );
    await _plugin.show(
      0, title, body,
      details,
      payload: payload,
    );
  }

  // ── Cancel ─────────────────────────────────────────────────

  Future<void> cancelWatering()      async => _plugin.cancel(wateringId);
  Future<void> cancelTreatment()     async => _plugin.cancel(treatmentId);
  Future<void> cancelMorningCheck()  async => _plugin.cancel(morningCheckId);
  Future<void> cancelWeeklySummary() async => _plugin.cancel(weeklyId);
  Future<void> cancelAll()           async => _plugin.cancelAll();

  // ── Time helpers ───────────────────────────────────────────

  tz.TZDateTime _nextInstanceOfTime(int hour, int minute) {
    final now = tz.TZDateTime.now(tz.local);
    var scheduled = tz.TZDateTime(
        tz.local, now.year, now.month, now.day, hour, minute);
    if (scheduled.isBefore(now)) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }

  tz.TZDateTime _nextInstanceOfWeekday(int weekday, int hour, int minute) {
    tz.TZDateTime scheduled = _nextInstanceOfTime(hour, minute);
    while (scheduled.weekday != weekday) {
      scheduled = scheduled.add(const Duration(days: 1));
    }
    return scheduled;
  }
}
