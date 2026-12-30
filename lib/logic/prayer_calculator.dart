import 'dart:math' as math;

import '../models/prayer.dart';
import 'calculation_method.dart';

/// Calculates prayer times from the position of the sun. Works fully offline.
class PrayerCalculator {
  const PrayerCalculator({
    required this.latitude,
    required this.longitude,
    required this.method,
    required this.madhhab,
    this.ramadan = false,
    this.adjustments = const <Prayer, int>{},
  });

  final double latitude;
  final double longitude;
  final CalculationMethod method;
  final Madhhab madhhab;

  /// Umm al-Qura uses a later Isha (120 minutes) during Ramadan.
  final bool ramadan;

  /// Manual minutes to add (or subtract) per prayer.
  final Map<Prayer, int> adjustments;

  /// Beyond this latitude the sun may not rise or set, so it is clamped.
  static const double maxLatitude = 65;

  bool get isHighLatitude => latitude.abs() > maxLatitude;

  /// Returns the times, as UTC instants, for the local calendar date
  /// [year]-[month]-[day] in a zone that is [utcOffset] ahead of UTC.
  Map<Prayer, DateTime> timesFor(
    int year,
    int month,
    int day, {
    required Duration utcOffset,
  }) {
    final double lat = latitude.clamp(-maxLatitude, maxLatitude).toDouble();
    final DateTime midnight = DateTime.utc(year, month, day);
    final double jd =
        midnight.millisecondsSinceEpoch / Duration.millisecondsPerDay +
        2440587.5;
    final double offsetHours = utcOffset.inMinutes / 60.0;

    // Solar noon in UTC hours, moved so that it falls on the local date.
    double noon = 12 - longitude / 15;
    while (noon + offsetHours >= 24) {
      noon -= 24;
    }
    while (noon + offsetHours < 0) {
      noon += 24;
    }
    for (int i = 0; i < 3; i++) {
      final double exact =
          12 - longitude / 15 - _sun(jd + noon / 24).equationOfTime;
      // Keep the same day as the previous estimate.
      noon = exact + 24 * ((noon - exact) / 24).round();
    }

    // Time at which the sun reaches [altitude] degrees, or null if never.
    double? atAltitude(
      double Function(double declination) altitude, {
      required bool morning,
    }) {
      double time = noon + (morning ? -6 : 6);
      for (int i = 0; i < 4; i++) {
        final _Sun sun = _sun(jd + time / 24);
        final double alt = altitude(sun.declination);
        final double cosH =
            (_sin(alt) - _sin(lat) * _sin(sun.declination)) /
            (_cos(lat) * _cos(sun.declination));
        if (cosH < -1 || cosH > 1) return null;
        final double hours = _degrees(math.acos(cosH)) / 15;
        double localNoon = 12 - longitude / 15 - sun.equationOfTime;
        localNoon += 24 * ((noon - localNoon) / 24).round();
        time = localNoon + (morning ? -hours : hours);
      }
      return time;
    }

    // Sunrise and sunset always exist once the latitude is clamped.
    final double sunrise = atAltitude((_) => -0.833, morning: true) ?? noon - 6;
    final double sunset = atAltitude((_) => -0.833, morning: false) ?? noon + 6;
    final double night = 24 - (sunset - sunrise);

    // High latitude rule: Fajr and Isha stay within half of the night.
    final double halfNight = night / 2;
    double fajr =
        atAltitude((_) => -method.fajrAngle, morning: true) ??
        sunrise - halfNight;
    if (sunrise - fajr > halfNight) fajr = sunrise - halfNight;

    final double asr =
        atAltitude(
          (double declination) => _degrees(
            math.atan(
              1 /
                  (madhhab.shadowFactor +
                      math.tan(_radians((lat - declination).abs()))),
            ),
          ),
          morning: false,
        ) ??
        (noon + sunset) / 2;

    double isha;
    final int? interval = method.ishaMinutes;
    if (interval != null) {
      final int minutes = method == CalculationMethod.ummAlQura && ramadan
          ? 120
          : interval;
      isha = sunset + minutes / 60;
    } else {
      isha =
          atAltitude((_) => -method.ishaAngle, morning: false) ??
          sunset + halfNight;
      if (isha - sunset > halfNight) isha = sunset + halfNight;
    }

    DateTime toTime(Prayer prayer, double hours) {
      final int minutes = (hours * 60).round() + (adjustments[prayer] ?? 0);
      return midnight.add(Duration(minutes: minutes));
    }

    return <Prayer, DateTime>{
      Prayer.fajr: toTime(Prayer.fajr, fajr),
      Prayer.sunrise: toTime(Prayer.sunrise, sunrise),
      // One minute after the sun crosses the meridian.
      Prayer.dhuhr: toTime(Prayer.dhuhr, noon + 1 / 60),
      Prayer.asr: toTime(Prayer.asr, asr),
      Prayer.maghrib: toTime(Prayer.maghrib, sunset),
      Prayer.isha: toTime(Prayer.isha, isha),
    };
  }

  static _Sun _sun(double julianDate) {
    final double d = julianDate - 2451545.0;
    final double g = _wrap(357.529 + 0.98560028 * d);
    final double q = _wrap(280.459 + 0.98564736 * d);
    final double l = _wrap(q + 1.915 * _sin(g) + 0.020 * _sin(2 * g));
    final double e = 23.439 - 0.00000036 * d;

    final double rightAscension =
        _wrap(_degrees(math.atan2(_cos(e) * _sin(l), _cos(l)))) / 15;
    double equation = q / 15 - rightAscension;
    if (equation > 12) equation -= 24;
    if (equation < -12) equation += 24;

    return _Sun(_degrees(math.asin(_sin(e) * _sin(l))), equation);
  }

  static double _radians(double degrees) => degrees * math.pi / 180;
  static double _degrees(double radians) => radians * 180 / math.pi;
  static double _sin(double degrees) => math.sin(_radians(degrees));
  static double _cos(double degrees) => math.cos(_radians(degrees));
  static double _wrap(double degrees) => (degrees % 360 + 360) % 360;
}

class _Sun {
  const _Sun(this.declination, this.equationOfTime);

  /// Degrees.
  final double declination;

  /// Hours.
  final double equationOfTime;
}
