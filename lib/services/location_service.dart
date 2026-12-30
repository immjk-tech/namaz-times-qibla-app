import 'dart:async';

import 'package:geolocator/geolocator.dart';

/// A problem the user can understand and fix.
class LocationException implements Exception {
  const LocationException(this.message);

  final String message;

  @override
  String toString() => message;
}

class LocationService {
  /// Current GPS position. GPS works without an internet connection.
  Future<Position> currentPosition() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      throw const LocationException(
        'Location is turned off. Turn on GPS and try again.',
      );
    }

    LocationPermission permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }
    if (permission == LocationPermission.denied) {
      throw const LocationException('Location permission was not allowed.');
    }
    if (permission == LocationPermission.deniedForever) {
      throw const LocationException(
        'Location permission is blocked. Allow it in phone Settings > Apps.',
      );
    }

    try {
      return await Geolocator.getCurrentPosition(
        locationSettings: const LocationSettings(
          accuracy: LocationAccuracy.medium,
          timeLimit: Duration(seconds: 25),
        ),
      );
    } on TimeoutException {
      final Position? last = await Geolocator.getLastKnownPosition();
      if (last != null) return last;
      throw const LocationException(
        'Could not get a GPS signal. Go near a window and try again.',
      );
    }
  }
}
