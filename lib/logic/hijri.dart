import 'hijri_data.dart';

/// A date in the Islamic (Hijri) calendar, based on Umm al-Qura.
class HijriDate {
  const HijriDate(this.year, this.month, this.day);

  final int year;
  final int month;
  final int day;

  static const List<String> monthNames = <String>[
    'Muharram',
    'Safar',
    'Rabi al-Awwal',
    'Rabi al-Thani',
    'Jumada al-Ula',
    'Jumada al-Akhirah',
    'Rajab',
    'Sha\'ban',
    'Ramadan',
    'Shawwal',
    'Dhu al-Qadah',
    'Dhu al-Hijjah',
  ];

  String get monthName => monthNames[month - 1];

  @override
  String toString() => '$day $monthName $year AH';

  /// Converts a Gregorian date. [adjustment] shifts the result by whole days
  /// to follow local moon sighting. Returns null outside the supported years.
  static HijriDate? fromGregorian(DateTime date, {int adjustment = 0}) {
    final int dayNumber =
        DateTime.utc(date.year, date.month, date.day).millisecondsSinceEpoch ~/
        Duration.millisecondsPerDay;
    final int target = dayNumber + adjustment;
    if (target < hijriMonthStarts.first || target >= hijriMonthStarts.last) {
      return null;
    }

    int low = 0;
    int high = hijriMonthStarts.length - 1;
    while (low < high) {
      final int middle = (low + high + 1) ~/ 2;
      if (hijriMonthStarts[middle] <= target) {
        low = middle;
      } else {
        high = middle - 1;
      }
    }

    final int months = hijriFirstMonth - 1 + low;
    return HijriDate(
      hijriFirstYear + months ~/ 12,
      months % 12 + 1,
      target - hijriMonthStarts[low] + 1,
    );
  }
}
