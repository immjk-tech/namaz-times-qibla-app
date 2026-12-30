import 'dart:convert';

import 'package:flutter/services.dart';

import '../logic/qibla.dart';
import '../models/city.dart';

/// Offline list of countries and cities (data from GeoNames, CC BY 4.0).
class CityRepository {
  List<Country>? _countries;

  Future<List<Country>> countries() async {
    final List<Country>? cached = _countries;
    if (cached != null) return cached;

    final String text = await rootBundle.loadString('assets/data/cities.json');
    final List<dynamic> data = jsonDecode(text) as List<dynamic>;
    return _countries = data.map((dynamic item) {
      final Map<String, dynamic> map = item as Map<String, dynamic>;
      final String code = map['c'] as String;
      final String name = map['n'] as String;
      return Country(
        code: code,
        name: name,
        cities: (map['t'] as List<dynamic>).map((dynamic row) {
          final List<dynamic> c = row as List<dynamic>;
          return Place(
            name: c[0] as String,
            country: name,
            countryCode: code,
            latitude: (c[1] as num).toDouble(),
            longitude: (c[2] as num).toDouble(),
            timeZone: c[3] as String,
          );
        }).toList(),
      );
    }).toList();
  }

  /// The listed city closest to the given point. Used to name a GPS position
  /// and to find its time zone without an internet connection.
  Future<Place> nearest(double latitude, double longitude) async {
    Place? best;
    double bestDistance = double.infinity;
    for (final Country country in await countries()) {
      for (final Place city in country.cities) {
        final double d = distanceKm(
          latitude,
          longitude,
          city.latitude,
          city.longitude,
        );
        if (d < bestDistance) {
          bestDistance = d;
          best = city;
        }
      }
    }
    return best!;
  }
}
