/// A place for which prayer times are calculated.
class Place {
  const Place({
    required this.name,
    required this.country,
    required this.countryCode,
    required this.latitude,
    required this.longitude,
    required this.timeZone,
  });

  final String name;
  final String country;
  final String countryCode;
  final double latitude;
  final double longitude;

  /// IANA time zone id, for example "Asia/Karachi".
  final String timeZone;

  Map<String, Object> toJson() => <String, Object>{
    'name': name,
    'country': country,
    'countryCode': countryCode,
    'latitude': latitude,
    'longitude': longitude,
    'timeZone': timeZone,
  };

  factory Place.fromJson(Map<String, dynamic> json) => Place(
    name: json['name'] as String,
    country: json['country'] as String,
    countryCode: json['countryCode'] as String,
    latitude: (json['latitude'] as num).toDouble(),
    longitude: (json['longitude'] as num).toDouble(),
    timeZone: json['timeZone'] as String,
  );
}

/// A country with its list of cities.
class Country {
  const Country({required this.code, required this.name, required this.cities});

  final String code;
  final String name;
  final List<Place> cities;
}
