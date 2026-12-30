import 'dart:math' as math;

const double kaabaLatitude = 21.422487;
const double kaabaLongitude = 39.826206;

/// Direction of the Kaaba, in degrees clockwise from true north.
double qiblaBearing(double latitude, double longitude) {
  final double phi1 = latitude * math.pi / 180;
  final double phi2 = kaabaLatitude * math.pi / 180;
  final double delta = (kaabaLongitude - longitude) * math.pi / 180;
  final double y = math.sin(delta) * math.cos(phi2);
  final double x =
      math.cos(phi1) * math.sin(phi2) -
      math.sin(phi1) * math.cos(phi2) * math.cos(delta);
  return (math.atan2(y, x) * 180 / math.pi + 360) % 360;
}

/// Great circle distance in kilometres.
double distanceKm(double lat1, double lon1, double lat2, double lon2) {
  const double radius = 6371;
  final double p1 = lat1 * math.pi / 180;
  final double p2 = lat2 * math.pi / 180;
  final double dp = p2 - p1;
  final double dl = (lon2 - lon1) * math.pi / 180;
  final double a =
      math.sin(dp / 2) * math.sin(dp / 2) +
      math.cos(p1) * math.cos(p2) * math.sin(dl / 2) * math.sin(dl / 2);
  return 2 * radius * math.asin(math.min(1, math.sqrt(a)));
}

/// Signed angle from [from] to [to] in the range -180..180.
double angleDifference(double from, double to) =>
    ((to - from) % 360 + 540) % 360 - 180;
