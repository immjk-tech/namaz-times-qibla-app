import 'dart:math' as math;

/// A 3D sensor reading in the phone's own axes (x right, y top, z out of
/// the screen).
class Vector3 {
  const Vector3(this.x, this.y, this.z);

  final double x;
  final double y;
  final double z;

  double get length => math.sqrt(x * x + y * y + z * z);

  Vector3 cross(Vector3 o) =>
      Vector3(y * o.z - z * o.y, z * o.x - x * o.z, x * o.y - y * o.x);

  /// Moves a fraction [t] of the way towards [o] (low-pass filter).
  Vector3 lerp(Vector3 o, double t) =>
      Vector3(x + (o.x - x) * t, y + (o.y - y) * t, z + (o.z - z) * t);
}

/// Heading of the top edge of the phone, in degrees clockwise from magnetic
/// north. Returns null when it cannot be worked out (free fall, or the two
/// vectors are parallel).
double? magneticHeading(Vector3 gravity, Vector3 magnetic) {
  final Vector3 east = magnetic.cross(gravity);
  if (gravity.length < 1 || east.length < 1) return null;
  final Vector3 north = gravity.cross(east);
  final double eastY = east.y / east.length;
  final double northY = north.y / north.length;
  return (math.atan2(eastY, northY) * 180 / math.pi + 360) % 360;
}

/// Whether the phone is held flat enough for a steady reading.
bool isHeldFlat(Vector3 gravity) =>
    gravity.length > 0 && gravity.z / gravity.length > 0.8;

/// The Earth's field is about 25 to 65 microtesla. A value far outside that
/// means a magnet or metal is nearby, or the sensor needs calibration.
bool isFieldDisturbed(Vector3 magnetic) =>
    magnetic.length < 20 || magnetic.length > 75;
