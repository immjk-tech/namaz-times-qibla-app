import 'package:flutter/foundation.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:timezone/timezone.dart' as tz;

import '../models/prayer.dart';
import '../models/settings.dart';

/// One alert to be scheduled.
class PrayerAlert {
  const PrayerAlert({
    required this.id,
    required this.prayer,
    required this.time,
    required this.mode,
    required this.placeName,
  });

  final int id;
  final Prayer prayer;
  final DateTime time;
  final AlertMode mode;
  final String placeName;
}

/// Schedules prayer alerts on the phone. No internet or server is needed.
class NotificationService {
  final FlutterLocalNotificationsPlugin _plugin =
      FlutterLocalNotificationsPlugin();

  bool _ready = false;

  AndroidFlutterLocalNotificationsPlugin? get _android => _plugin
      .resolvePlatformSpecificImplementation<
        AndroidFlutterLocalNotificationsPlugin
      >();

  Future<void> init() async {
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_notification'),
        ),
      );
      _ready = true;
    } catch (error) {
      debugPrint('Notifications unavailable: $error');
    }
  }

  Future<void> requestPermission() async {
    if (!_ready) return;
    try {
      await _android?.requestNotificationsPermission();
    } catch (error) {
      debugPrint('Notification permission failed: $error');
    }
  }

  NotificationDetails _details(AlertMode mode) {
    final bool adhan = mode == AlertMode.adhan;
    return NotificationDetails(
      android: AndroidNotificationDetails(
        adhan ? 'prayer_adhan' : 'prayer_alert',
        adhan ? 'Prayer times with Adhan' : 'Prayer time alerts',
        channelDescription: 'Alerts at the start of each prayer time',
        importance: Importance.max,
        priority: Priority.high,
        sound: adhan
            ? const RawResourceAndroidNotificationSound('adhan')
            : null,
      ),
    );
  }

  /// Replaces all waiting alerts with [alerts].
  Future<void> replaceAll(List<PrayerAlert> alerts) async {
    if (!_ready) return;
    try {
      await _plugin.cancelAllPendingNotifications();
      final bool exact =
          await _android?.canScheduleExactNotifications() ?? false;
      for (final PrayerAlert alert in alerts) {
        // The time may have passed while earlier alerts were being set.
        if (!alert.time.isAfter(DateTime.now())) continue;
        await _plugin.zonedSchedule(
          id: alert.id,
          title: '${alert.prayer.label} time',
          body: 'It is time for ${alert.prayer.label} in ${alert.placeName}.',
          scheduledDate: tz.TZDateTime.from(alert.time, tz.UTC),
          notificationDetails: _details(alert.mode),
          androidScheduleMode: exact
              ? AndroidScheduleMode.exactAllowWhileIdle
              : AndroidScheduleMode.inexactAllowWhileIdle,
        );
      }
    } catch (error) {
      debugPrint('Could not schedule alerts: $error');
    }
  }

  /// Shows an alert now, so the user can hear how it sounds.
  Future<void> showTest(AlertMode mode) async {
    if (!_ready) return;
    try {
      await _plugin.show(
        id: 9999,
        title: 'Test alert',
        body: 'This is how your prayer alert will look.',
        notificationDetails: _details(mode),
      );
    } catch (error) {
      debugPrint('Could not show test alert: $error');
    }
  }
}
