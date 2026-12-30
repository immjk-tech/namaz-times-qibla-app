import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:geolocator/geolocator.dart';
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

import '../logic/calculation_method.dart';
import '../logic/hijri.dart';
import '../logic/prayer_calculator.dart';
import '../models/city.dart';
import '../models/prayer.dart';
import '../models/settings.dart';
import 'city_repository.dart';
import 'location_service.dart';
import 'notification_service.dart';
import 'settings_store.dart';

/// Holds the app state. Screens listen to it and rebuild when it changes.
class AppController extends ChangeNotifier {
  AppController._(this.settings, this._store, this.notifications);

  /// How many days of alerts are kept scheduled.
  static const int alertDays = 14;

  final AppSettings settings;
  final SettingsStore _store;
  final NotificationService notifications;
  final CityRepository cities = CityRepository();
  final LocationService location = LocationService();

  Future<void> _scheduling = Future<void>.value();

  static Future<AppController> create() async {
    tz_data.initializeTimeZones();
    final SettingsStore store = SettingsStore();
    final NotificationService notifications = NotificationService();
    final AppSettings settings = await store.load();
    await notifications.init();
    return AppController._(settings, store, notifications);
  }

  /// The selected place. Screens that use this are only shown once it is set.
  Place get place => settings.place!;

  tz.Location get _zone {
    try {
      return tz.getLocation(place.timeZone);
    } catch (_) {
      return tz.UTC;
    }
  }

  /// Converts an instant to the clock time of the selected place.
  DateTime toPlaceTime(DateTime instant) => tz.TZDateTime.from(instant, _zone);

  /// Prayer times (UTC) for a calendar date at the selected place.
  Map<Prayer, DateTime> timesFor(int year, int month, int day) {
    // Normalises values such as day 0 or day 32.
    final DateTime date = DateTime.utc(year, month, day);
    final tz.TZDateTime noon = tz.TZDateTime(
      _zone,
      date.year,
      date.month,
      date.day,
      12,
    );
    final HijriDate? hijri = hijriFor(date);
    return PrayerCalculator(
      latitude: place.latitude,
      longitude: place.longitude,
      method: settings.method,
      madhhab: settings.madhhab,
      ramadan: hijri?.month == 9,
      adjustments: settings.adjustments,
    ).timesFor(date.year, date.month, date.day, utcOffset: noon.timeZoneOffset);
  }

  HijriDate? hijriFor(DateTime date) =>
      HijriDate.fromGregorian(date, adjustment: settings.hijriAdjustment);

  void setPlace(Place value) {
    settings.place = value;
    if (settings.autoMethod) {
      settings.method = CalculationMethod.forCountry(value.countryCode);
    }
    _changed(reschedule: true);
  }

  /// Reads the GPS and selects that position. Throws [LocationException].
  Future<void> useGps() async {
    final Position position = await location.currentPosition();
    final Place near = await cities.nearest(
      position.latitude,
      position.longitude,
    );
    setPlace(
      Place(
        name: near.name,
        country: near.country,
        countryCode: near.countryCode,
        latitude: position.latitude,
        longitude: position.longitude,
        timeZone: near.timeZone,
      ),
    );
  }

  /// Pass null to choose the method automatically from the country.
  void setMethod(CalculationMethod? method) {
    settings.autoMethod = method == null;
    settings.method = method ?? CalculationMethod.forCountry(place.countryCode);
    _changed(reschedule: true);
  }

  void setMadhhab(Madhhab value) {
    settings.madhhab = value;
    _changed(reschedule: true);
  }

  void setAdjustment(Prayer prayer, int minutes) {
    settings.adjustments[prayer] = minutes.clamp(-60, 60);
    _changed(reschedule: true);
  }

  Future<void> setAlert(Prayer prayer, AlertMode mode) async {
    settings.alerts[prayer] = mode;
    _changed();
    if (mode != AlertMode.off) await notifications.requestPermission();
    await rescheduleAlerts();
  }

  void setHijriAdjustment(int value) {
    settings.hijriAdjustment = value.clamp(-2, 2);
    _changed(reschedule: true);
  }

  void setUse24Hour(bool value) {
    settings.use24Hour = value;
    _changed();
  }

  void setTasbeeh({int? count, int? target, int? phrase}) {
    settings.tasbeehCount = count ?? settings.tasbeehCount;
    settings.tasbeehTarget = target ?? settings.tasbeehTarget;
    settings.tasbeehPhrase = phrase ?? settings.tasbeehPhrase;
    _changed();
  }

  void _changed({bool reschedule = false}) {
    notifyListeners();
    unawaited(_store.save(settings));
    if (reschedule) unawaited(rescheduleAlerts());
  }

  /// Sets alerts for the coming days. Calls run one after another.
  Future<void> rescheduleAlerts() {
    return _scheduling = _scheduling.then((_) => _schedule()).catchError((
      Object error,
    ) {
      debugPrint('Scheduling failed: $error');
    });
  }

  Future<void> _schedule() async {
    if (settings.place == null) return;
    final DateTime now = DateTime.now();
    final DateTime today = toPlaceTime(now);
    final List<PrayerAlert> alerts = <PrayerAlert>[];
    for (int i = 0; i < alertDays; i++) {
      final Map<Prayer, DateTime> times = timesFor(
        today.year,
        today.month,
        today.day + i,
      );
      for (final Prayer prayer in Prayer.obligatory) {
        final AlertMode mode = settings.alerts[prayer]!;
        final DateTime time = times[prayer]!;
        if (mode == AlertMode.off || !time.isAfter(now)) continue;
        alerts.add(
          PrayerAlert(
            id: i * 10 + prayer.index,
            prayer: prayer,
            time: time,
            mode: mode,
            placeName: place.name,
          ),
        );
      }
    }
    await notifications.replaceAll(alerts);
  }
}
