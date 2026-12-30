
import '../logic/calculation_method.dart';
import 'city.dart';
import 'prayer.dart';

/// What happens when a prayer time arrives.
enum AlertMode {
  off('Off'),
  notification('Alert'),
  adhan('Adhan');

  const AlertMode(this.label);

  final String label;
}

/// Everything the user can change. Saved on the phone.
class AppSettings {
  Place? place;
  CalculationMethod method = CalculationMethod.karachi;

  /// When true the method follows the country of the selected place.
  bool autoMethod = true;
  Madhhab madhhab = Madhhab.hanafi;

  /// Manual minutes per prayer.
  final Map<Prayer, int> adjustments = <Prayer, int>{
    for (final Prayer p in Prayer.obligatory) p: 0,
  };

  final Map<Prayer, AlertMode> alerts = <Prayer, AlertMode>{
    for (final Prayer p in Prayer.obligatory) p: AlertMode.notification,
  };

  int hijriAdjustment = 0;

  bool use24Hour = false;

  int tasbeehCount = 0;
  int tasbeehTarget = 33;
  int tasbeehPhrase = 0;

  Map<String, Object?> toJson() => <String, Object?>{
    'place': place?.toJson(),
    'method': method.name,
    'autoMethod': autoMethod,
    'madhhab': madhhab.name,
    'adjustments': <String, int>{
      for (final MapEntry<Prayer, int> e in adjustments.entries)
        e.key.name: e.value,
    },
    'alerts': <String, String>{
      for (final MapEntry<Prayer, AlertMode> e in alerts.entries)
        e.key.name: e.value.name,
    },
    'hijriAdjustment': hijriAdjustment,
    'use24Hour': use24Hour,
    'tasbeehCount': tasbeehCount,
    'tasbeehTarget': tasbeehTarget,
    'tasbeehPhrase': tasbeehPhrase,
  };

  static AppSettings fromJson(Map<String, dynamic> json) {
    final AppSettings s = AppSettings();
    final Object? place = json['place'];

    if (place is Map<String, dynamic>) {
      s.place = Place.fromJson(place);
    }

    s.method =
        CalculationMethod.values.asNameMap()[json['method']] ?? s.method;

    s.autoMethod = json['autoMethod'] as bool? ?? s.autoMethod;

    s.madhhab =
        Madhhab.values.asNameMap()[json['madhhab']] ?? s.madhhab;

    final Map<String, dynamic> adjustments =
        json['adjustments'] as Map<String, dynamic>? ?? <String, dynamic>{};

    final Map<String, dynamic> alerts =
        json['alerts'] as Map<String, dynamic>? ?? <String, dynamic>{};

    for (final Prayer p in Prayer.obligatory) {
      s.adjustments[p] = adjustments[p.name] as int? ?? 0;

      s.alerts[p] =
          AlertMode.values.asNameMap()[alerts[p.name]] ?? s.alerts[p]!;
    }

    s.hijriAdjustment = json['hijriAdjustment'] as int? ?? 0;
    s.use24Hour = json['use24Hour'] as bool? ?? false;
    s.tasbeehCount = json['tasbeehCount'] as int? ?? 0;
    s.tasbeehTarget = json['tasbeehTarget'] as int? ?? 33;
    s.tasbeehPhrase = json['tasbeehPhrase'] as int? ?? 0;

    return s;
  }
}
