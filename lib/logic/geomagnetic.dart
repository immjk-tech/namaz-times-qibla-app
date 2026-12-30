import 'dart:math' as math;

import 'wmm_data.dart';

/// Magnetic declination in degrees (east of true north is positive), from the
/// World Magnetic Model. A compass points to magnetic north, so this value is
/// added to the compass heading to get the true heading.
double magneticDeclination(double latitude, double longitude, DateTime date) {
  final double years =
      date.year +
      date.difference(DateTime(date.year)).inDays / 365.25 -
      wmmEpoch;

  // Avoid the singularity at the poles.
  final double lat = latitude.clamp(-89.9, 89.9).toDouble() * math.pi / 180;
  final double lon = longitude * math.pi / 180;

  // WGS84 geodetic to geocentric coordinates, height zero.
  const double a = 6378.137;
  const double f = 1 / 298.257223563;
  const double e2 = f * (2 - f);
  const double referenceRadius = 6371.2;
  final double rc = a / math.sqrt(1 - e2 * math.sin(lat) * math.sin(lat));
  final double p = rc * math.cos(lat);
  final double z = rc * (1 - e2) * math.sin(lat);
  final double r = math.sqrt(p * p + z * z);
  final double geocentricLat = math.asin(z / r);

  final double s = math.sin(geocentricLat);
  final double c = math.cos(geocentricLat);

  // Schmidt semi-normalised Legendre functions and their derivatives.
  const int size = wmmDegree + 1;
  final List<List<double>> pn = List<List<double>>.generate(
    size,
    (_) => List<double>.filled(size, 0),
  );
  final List<List<double>> dp = List<List<double>>.generate(
    size,
    (_) => List<double>.filled(size, 0),
  );
  pn[0][0] = 1;
  for (int n = 1; n < size; n++) {
    final double k = n == 1 ? 1 : math.sqrt((2 * n - 1) / (2 * n));
    pn[n][n] = k * c * pn[n - 1][n - 1];
    dp[n][n] = k * (c * dp[n - 1][n - 1] - s * pn[n - 1][n - 1]);
    for (int m = 0; m < n; m++) {
      final double root = math.sqrt((n * n - m * m).toDouble());
      final double previous = n >= 2
          ? math.sqrt(((n - 1) * (n - 1) - m * m).abs().toDouble())
          : 0;
      final double p2 = n >= 2 ? pn[n - 2][m] : 0;
      final double dp2 = n >= 2 ? dp[n - 2][m] : 0;
      pn[n][m] = ((2 * n - 1) * s * pn[n - 1][m] - previous * p2) / root;
      dp[n][m] =
          ((2 * n - 1) * (c * pn[n - 1][m] + s * dp[n - 1][m]) -
              previous * dp2) /
          root;
    }
  }

  double north = 0;
  double east = 0;
  double down = 0;
  for (int n = 1; n < size; n++) {
    final double ratio = math.pow(referenceRadius / r, n + 2).toDouble();
    for (int m = 0; m <= n; m++) {
      final int i = n * (n + 1) ~/ 2 + m;
      final double g = wmmG[i] + years * wmmGDot[i];
      final double h = wmmH[i] + years * wmmHDot[i];
      final double cosM = math.cos(m * lon);
      final double sinM = math.sin(m * lon);
      north -= ratio * (g * cosM + h * sinM) * dp[n][m];
      east += ratio * m * (g * sinM - h * cosM) * pn[n][m] / c;
      down -= (n + 1) * ratio * (g * cosM + h * sinM) * pn[n][m];
    }
  }

  // Rotate from geocentric back to geodetic axes.
  final double psi = geocentricLat - lat;
  final double geodeticNorth = north * math.cos(psi) - down * math.sin(psi);

  return math.atan2(east, geodeticNorth) * 180 / math.pi;
}
