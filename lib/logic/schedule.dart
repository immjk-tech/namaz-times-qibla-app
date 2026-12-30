import '../models/prayer.dart';

/// One prayer at one instant.
class PrayerEvent {
  const PrayerEvent(this.prayer, this.time);

  final Prayer prayer;
  final DateTime time;
}

/// Which prayer is running now and which one comes next.
class ScheduleStatus {
  const ScheduleStatus({required this.current, required this.next});

  /// Null between sunrise and Dhuhr, when no obligatory prayer is running.
  final PrayerEvent? current;
  final PrayerEvent next;

  /// [days] must hold the times of yesterday, today and tomorrow, in order.
  static ScheduleStatus at(DateTime now, List<Map<Prayer, DateTime>> days) {
    final List<PrayerEvent> events = <PrayerEvent>[
      for (final Map<Prayer, DateTime> day in days)
        for (final Prayer prayer in Prayer.values)
          PrayerEvent(prayer, day[prayer]!),
    ]..sort((PrayerEvent a, PrayerEvent b) => a.time.compareTo(b.time));

    PrayerEvent? latest;
    PrayerEvent? next;
    for (final PrayerEvent event in events) {
      if (event.time.isAfter(now)) {
        if (event.prayer != Prayer.sunrise) {
          next = event;
          break;
        }
      } else {
        latest = event;
      }
    }

    return ScheduleStatus(
      current: latest?.prayer == Prayer.sunrise ? null : latest,
      next: next ?? events.last,
    );
  }
}
