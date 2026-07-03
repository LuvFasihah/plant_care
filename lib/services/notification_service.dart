import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  static const int treatmentId    = 2; // daily toggle (profile screen)
  static const int morningCheckId = 3;
  static const int weeklyId       = 4;
  static const int scanResultId   = 5; // one-off per scan (result screen)

  bool _initialised = false;

  // ── Initialise ─────────────────────────────────────────────
  // Call once in main.dart before runApp:
  //   await NotificationService().init();

  Future<void> init() async {
    if (_initialised) return;
    _initialised = true;

    tz.initializeTimeZones();
    tz.setLocalLocation(tz.getLocation('Asia/Kuala_Lumpur'));

    const android = AndroidInitializationSettings('@mipmap/ic_launcher');
    const settings = InitializationSettings(android: android);

    await _plugin.initialize(
      settings,
      onDidReceiveNotificationResponse: _onNotificationTap,
    );

    // Requests POST_NOTIFICATIONS permission on Android 13+ (API 33+).
    // Permission is handled here inside init() — do NOT call a separate
    // requestPermission() method from the UI layer.
    await _plugin
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.requestNotificationsPermission();
  }

  void _onNotificationTap(NotificationResponse response) {
    debugPrint('Notification tapped: ${response.payload}');
  }

  // ── Reschedule on app launch ───────────────────────────────
  // FIX: AlarmManager clears ALL pending alarms on device reboot,
  // regardless of exact/inexact mode. This app has no native
  // BroadcastReceiver for BOOT_COMPLETED (and RECEIVE_BOOT_COMPLETED
  // has been removed from the manifest since nothing used it), so
  // reminders would otherwise silently stop after a restart with no
  // way to recover until the user manually re-toggles them.
  //
  // Compromise for FYP scope: re-read each toggle's saved state from
  // SharedPreferences and re-schedule it every time the app starts.
  // This does not recover reminders while the app has never been
  // reopened after a reboot, but it self-heals on next launch rather
  // than staying silently broken forever. Document this as a known
  // limitation in Chapter 3/5 rather than presenting it as complete
  // background scheduling.
  //
  // Uses the exact same SharedPreferences keys written by
  // profile_screen.dart's toggle handlers, so this must be called
  // AFTER init() in main.dart, before runApp().
  //
  // Note: scanResultId (the one-off post-diagnosis reminder) is
  // intentionally NOT covered here — it's tied to a specific scan's
  // plant/treatment text, not a persistent toggle, and would need its
  // own pending-reminder record in SQLite to survive a reboot. Treat
  // that as a separate, out-of-scope limitation if asked about it.
  Future<void> rescheduleFromPreferences() async {
    final prefs = await SharedPreferences.getInstance();

    if (prefs.getBool('watering_reminder') ?? false) {
      await scheduleDailyWateringReminder(
        hour:   prefs.getInt('watering_hour')   ?? 7,
        minute: prefs.getInt('watering_minute') ?? 0,
      );
    }

    if (prefs.getBool('morning_check') ?? false) {
      await scheduleMorningCheckReminder(
        hour:   prefs.getInt('morning_hour')   ?? 8,
        minute: prefs.getInt('morning_minute') ?? 30,
      );
    }

    if (prefs.getBool('treatment_reminder') ?? false) {
      await scheduleDailyTreatmentReminder();
    }

    if (prefs.getBool('weekly_summary') ?? false) {
      await scheduleWeeklySummary();
    }
  }

  // ── Safe scheduling wrapper ────────────────────────────────
  // FIX: all five scheduling methods below previously called
  // _plugin.zonedSchedule() directly with
  // AndroidScheduleMode.exactAllowWhileIdle. On Android 12+, exact
  // alarms require a SEPARATE user-granted permission (the "Alarms &
  // reminders" toggle in system settings) that this app never
  // requested — SCHEDULE_EXACT_ALARM being declared in the manifest
  // is not enough by itself. Every scheduling call was therefore
  // throwing a PlatformException that had nowhere to go, so
  // notifications silently never fired.
  //
  // Fix: switch to inexactAllowWhileIdle, which does not require that
  // extra permission at all — a few minutes of slack is irrelevant
  // for plant care reminders — and wrap the call so a failure is
  // logged instead of vanishing.
  Future<void> _schedule({
    required int id,
    required String title,
    required String body,
    required tz.TZDateTime scheduledDate,
    required NotificationDetails details,
    DateTimeComponents? matchDateTimeComponents,
    String? payload,
  }) async {
    try {
      await _plugin.zonedSchedule(
        id,
        title,
        body,
        scheduledDate,
        details,
        androidScheduleMode: AndroidScheduleMode.inexactAllowWhileIdle,
        uiLocalNotificationDateInterpretation:
            UILocalNotificationDateInterpretation.absoluteTime,
        matchDateTimeComponents: matchDateTimeComponents,
        payload: payload,
      );
    } catch (e, st) {
      // FIX: previously nothing caught this — a failed schedule call
      // just disappeared. Now it's visible in logs during testing.
      debugPrint('NotificationService: failed to schedule id=$id ("$title"): $e');
      debugPrintStack(stackTrace: st);
    }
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
    await _schedule(
      id: wateringId,
      title: 'Time to water your plants! 💧',
      body: 'Morning watering keeps fungal diseases away.',
      scheduledDate: _nextInstanceOfTime(hour, minute),
      details: _details(
        channelId: 'watering_reminder',
        channelName: 'Watering reminders',
      ),
      matchDateTimeComponents: DateTimeComponents.time,
      payload: 'watering',
    );
  }

  // ── Treatment reminder — DAILY TOGGLE (profile screen) ────
  // Generic daily reminder with no scan context.
  // Called by _toggleTreatmentReminder() in profile_screen.dart.

  Future<void> scheduleDailyTreatmentReminder({
    int hour = 18,
    int minute = 0,
  }) async {
    await _schedule(
      id: treatmentId,
      title: 'Treatment reminder 🌿',
      body: 'Have you applied your plant treatment today?',
      scheduledDate: _nextInstanceOfTime(hour, minute),
      details: _details(
        channelId: 'treatment_reminder',
        channelName: 'Treatment reminders',
      ),
      matchDateTimeComponents: DateTimeComponents.time, // repeats daily
      payload: 'treatment_daily',
    );
  }

  // ── Treatment reminder — SCAN RESULT (result screen) ──────
  // One-off reminder after a diagnosis, with specific plant/disease context.
  // Called by _saveToJournal() in result_screen.dart.
  // Uses scanResultId (5) so it never cancels the daily toggle (id 2).

  Future<void> scheduleScanResultTreatment({
    required String plantName,
    required String treatment,
    int hour = 18,
    int minute = 0,
    int daysFromNow = 1,
  }) async {
    // FIX: tz.TZDateTime does not have a .copyWith() method (that's DateTime).
    // Correct approach: build the target date using DateTime arithmetic first,
    // then convert to TZDateTime via tz.TZDateTime.from().
    final nowDt = DateTime.now().add(Duration(days: daysFromNow));
    final when = tz.TZDateTime(
      tz.local,
      nowDt.year,
      nowDt.month,
      nowDt.day,
      hour,
      minute,
      0,
    );

    await _schedule(
      id: scanResultId,
      title: 'Treatment reminder — $plantName 🌱',
      body: treatment,
      scheduledDate: when,
      details: _details(
        channelId: 'treatment_reminder',
        channelName: 'Treatment reminders',
      ),
      // No matchDateTimeComponents — fires once only, not recurring
      payload: 'treatment_$plantName',
    );
  }

  // ── Morning plant check ────────────────────────────────────

  Future<void> scheduleMorningCheckReminder({
    int hour = 8,
    int minute = 30,
  }) async {
    await _schedule(
      id: morningCheckId,
      title: 'Morning plant check 🌱',
      body: 'Inspect your plants for early disease symptoms.',
      scheduledDate: _nextInstanceOfTime(hour, minute),
      details: _details(
        channelId: 'morning_check',
        channelName: 'Morning check',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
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
    await _schedule(
      id: weeklyId,
      title: 'Weekly plant health summary 📊',
      body: 'Review your plant scans and plan your care routine.',
      scheduledDate: _nextInstanceOfWeekday(weekday, hour, minute),
      details: _details(
        channelId: 'weekly_summary',
        channelName: 'Weekly summary',
        importance: Importance.defaultImportance,
        priority: Priority.defaultPriority,
      ),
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
    await _plugin.show(
      0,
      title,
      body,
      _details(channelId: 'general', channelName: 'General'),
      payload: payload,
    );
  }

  // ── Cancel ─────────────────────────────────────────────────

  Future<void> cancelWatering()      async => _plugin.cancel(wateringId);
  Future<void> cancelTreatment()     async {
    await _plugin.cancel(treatmentId);  // daily toggle
    await _plugin.cancel(scanResultId); // scan result one-off
  }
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