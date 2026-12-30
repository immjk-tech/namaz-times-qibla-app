import 'package:flutter_test/flutter_test.dart';
import 'package:namaz_app/logic/calculation_method.dart';
import 'package:namaz_app/logic/compass_math.dart';
import 'package:namaz_app/logic/geomagnetic.dart';
import 'package:namaz_app/logic/hijri.dart';
import 'package:namaz_app/logic/prayer_calculator.dart';
import 'package:namaz_app/logic/qibla.dart';
import 'package:namaz_app/logic/schedule.dart';
import 'package:namaz_app/models/prayer.dart';

PrayerCalculator karachi(Madhhab madhhab, {Map<Prayer, int>? adjust}) =>
    PrayerCalculator(
      latitude: 24.8608,
      longitude: 67.0104,
      method: CalculationMethod.karachi,
      madhhab: madhhab,
      adjustments: adjust ?? const <Prayer, int>{},
    );

Map<Prayer, DateTime> day(PrayerCalculator c, int d) =>
    c.timesFor(2026, 12, d, utcOffset: const Duration(hours: 5));

void main() {
  test('times are in the correct order', () {
    final Map<Prayer, DateTime> t = day(karachi(Madhhab.hanafi), 26);
    for (int i = 1; i < Prayer.values.length; i++) {
      expect(t[Prayer.values[i]]!.isAfter(t[Prayer.values[i - 1]]!), isTrue);
    }
  });

  test('Hanafi Asr is later, Hanbali equals Shafi', () {
    final DateTime hanafi = day(karachi(Madhhab.hanafi), 26)[Prayer.asr]!;
    final DateTime shafi = day(karachi(Madhhab.shafi), 26)[Prayer.asr]!;
    final DateTime hanbali = day(karachi(Madhhab.hanbali), 26)[Prayer.asr]!;
    expect(hanafi.isAfter(shafi), isTrue);
    expect(hanbali, shafi);
  });

  test('manual adjustment moves only that prayer', () {
    final Map<Prayer, DateTime> a = day(karachi(Madhhab.hanafi), 26);
    final Map<Prayer, DateTime> b = day(
      karachi(Madhhab.hanafi, adjust: <Prayer, int>{Prayer.fajr: 5}),
      26,
    );
    expect(b[Prayer.fajr]!.difference(a[Prayer.fajr]!).inMinutes, 5);
    expect(b[Prayer.isha], a[Prayer.isha]);
  });

  test('current and next prayer', () {
    final PrayerCalculator c = karachi(Madhhab.hanafi);
    final List<Map<Prayer, DateTime>> days = <Map<Prayer, DateTime>>[
      day(c, 25),
      day(c, 26),
      day(c, 27),
    ];
    // 01:00 local time: Isha of the previous day is still running.
    final ScheduleStatus night = ScheduleStatus.at(
      DateTime.utc(2026, 12, 25, 20),
      days,
    );
    expect(night.current!.prayer, Prayer.isha);
    expect(night.next.prayer, Prayer.fajr);
    // 10:00 local time: after sunrise, waiting for Dhuhr.
    final ScheduleStatus morning = ScheduleStatus.at(
      DateTime.utc(2026, 12, 26, 5),
      days,
    );
    expect(morning.current, isNull);
    expect(morning.next.prayer, Prayer.dhuhr);
  });

  test('very high latitude still gives a time for every prayer', () {
    const PrayerCalculator c = PrayerCalculator(
      latitude: 78.2,
      longitude: 15.6,
      method: CalculationMethod.muslimWorldLeague,
      madhhab: Madhhab.shafi,
    );
    final Map<Prayer, DateTime> t = c.timesFor(
      2026,
      6,
      21,
      utcOffset: const Duration(hours: 2),
    );
    expect(t.length, Prayer.values.length);
  });

  test('Qibla direction', () {
    expect(qiblaBearing(24.8608, 67.0104), closeTo(267.6, 1));
    expect(qiblaBearing(51.5074, -0.1278), closeTo(119, 1));
    expect(angleDifference(350, 10), 20);
    expect(angleDifference(10, 350), -20);
  });

  test('compass heading', () {
    const Vector3 flat = Vector3(0, 0, 9.81);
    expect(magneticHeading(flat, const Vector3(0, 30, -30)), closeTo(0, 0.01));
    expect(
      magneticHeading(flat, const Vector3(-30, 0, -30)),
      closeTo(90, 0.01),
    );
  });

  test('magnetic declination is reasonable for Karachi', () {
    expect(
      magneticDeclination(24.86, 67.01, DateTime(2026, 12, 26)),
      closeTo(1.0, 1.5),
    );
  });

  test('Hijri date', () {
    final HijriDate date = HijriDate.fromGregorian(DateTime(2026, 2, 18))!;
    expect(date.month, 9);
    expect(date.day, 1);
    expect(date.year, 1447);
    expect(HijriDate.fromGregorian(DateTime(1990)), isNull);
  });
}
