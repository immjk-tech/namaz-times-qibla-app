import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:sensors_plus/sensors_plus.dart';

import '../logic/compass_math.dart';
import '../logic/geomagnetic.dart';
import '../logic/qibla.dart';
import '../services/app_controller.dart';
import '../widgets/compass_dial.dart';

class QiblaScreen extends StatefulWidget {
  const QiblaScreen({
    super.key,
    required this.controller,
    this.isActive = true,
  });

  final AppController controller;
  final bool isActive;

  @override
  State<QiblaScreen> createState() => _QiblaScreenState();
}

class _QiblaScreenState extends State<QiblaScreen> {
  /// The arrow turns green within this many degrees.
  static const double _tolerance = 5;

  StreamSubscription<AccelerometerEvent>? _accelerometer;
  StreamSubscription<MagnetometerEvent>? _magnetometer;
  Timer? _timeout;

  Vector3? _gravity;
  Vector3? _magnetic;
  bool _compassEnabled = false;
  bool _noSensor = false;
  bool _aligned = false;
  bool _locating = false;

  @override
  void didUpdateWidget(covariant QiblaScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (!widget.isActive && _compassEnabled) {
      _stopCompass(resetReadings: true);
    }
  }

  void _startCompass() {
    _stopCompass(resetReadings: true);
    setState(() {
      _compassEnabled = true;
      _noSensor = false;
      _aligned = false;
    });

    _accelerometer =
        accelerometerEventStream(
          samplingPeriod: SensorInterval.uiInterval,
        ).listen(
              (AccelerometerEvent e) {
            final Vector3 v = Vector3(e.x, e.y, e.z);
            _gravity = _gravity?.lerp(v, 0.15) ?? v;
          },
          onError: (Object _) => _sensorMissing(),
          cancelOnError: true,
        );

    _magnetometer =
        magnetometerEventStream(
          samplingPeriod: SensorInterval.uiInterval,
        ).listen(
              (MagnetometerEvent e) {
            final Vector3 v = Vector3(e.x, e.y, e.z);
            setState(() {
              _magnetic = _magnetic?.lerp(v, 0.15) ?? v;
              _noSensor = false;
            });
            _checkAlignment();
          },
          onError: (Object _) => _sensorMissing(),
          cancelOnError: true,
        );

    // Some phones have no compass and simply never send a reading.
    _timeout = Timer(const Duration(seconds: 3), () {
      if (mounted && _compassEnabled && (_magnetic == null || _gravity == null)) {
        _sensorMissing();
      }
    });
  }

  void _stopCompass({bool resetReadings = false}) {
    _accelerometer?.cancel();
    _magnetometer?.cancel();
    _timeout?.cancel();
    _accelerometer = null;
    _magnetometer = null;
    _timeout = null;

    if (mounted) {
      setState(() {
        _compassEnabled = false;
        _aligned = false;
        if (resetReadings) {
          _gravity = null;
          _magnetic = null;
          _noSensor = false;
        }
      });
    }
  }

  void _toggleCompass() {
    if (_compassEnabled) {
      _stopCompass(resetReadings: true);
    } else {
      _startCompass();
    }
  }

  @override
  void dispose() {
    _accelerometer?.cancel();
    _magnetometer?.cancel();
    _timeout?.cancel();
    super.dispose();
  }

  void _sensorMissing() {
    if (mounted) setState(() => _noSensor = true);
  }

  double get _qibla => qiblaBearing(
    widget.controller.place.latitude,
    widget.controller.place.longitude,
  );

  /// Heading from true north, or null while there is no reading.
  double? get _heading {
    final Vector3? gravity = _gravity;
    final Vector3? magnetic = _magnetic;
    if (gravity == null || magnetic == null) return null;
    final double? heading = magneticHeading(gravity, magnetic);
    if (heading == null) return null;
    final double declination = magneticDeclination(
      widget.controller.place.latitude,
      widget.controller.place.longitude,
      DateTime.now(),
    );
    return (heading + declination + 360) % 360;
  }

  void _checkAlignment() {
    final double? heading = _heading;
    final Vector3? gravity = _gravity;
    if (heading == null || gravity == null) return;
    final double off = angleDifference(heading, _qibla).abs();
    // A wider limit for leaving stops the colour from flickering.
    final bool aligned =
        isHeldFlat(gravity) && off <= (_aligned ? _tolerance + 3 : _tolerance);
    if (aligned && !_aligned) HapticFeedback.mediumImpact();
    _aligned = aligned;
  }

  Future<void> _updateGps() async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    final AppController controller = widget.controller;
    setState(() => _locating = true);
    try {
      await controller.useGps();
      messenger.showSnackBar(
        const SnackBar(content: Text('Location updated from GPS.')),
      );
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => _locating = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final double qibla = _qibla;
    final double? heading = _compassEnabled ? _heading : null;
    final Vector3? gravity = _compassEnabled ? _gravity : null;
    final Vector3? magnetic = _compassEnabled ? _magnetic : null;
    final double distance = distanceKm(
      widget.controller.place.latitude,
      widget.controller.place.longitude,
      kaabaLatitude,
      kaabaLongitude,
    );

    String message;
    if (!_compassEnabled) {
      message =
      'Compass is off. Press "Turn Compass On" to check the live Qibla '
          'direction (${qibla.round()}° from true north).';
    } else if (_noSensor) {
      message =
      'This phone has no working compass sensor. Use another compass '
          'and face ${qibla.round()}° from north.';
    } else if (heading == null || gravity == null) {
      message = 'Reading the compass...';
    } else if (!isHeldFlat(gravity)) {
      message = 'Hold the phone flat, with the screen facing up.';
    } else if (_aligned) {
      message = 'You are facing the Qibla';
    } else {
      final double turn = angleDifference(heading, qibla);
      message = 'Turn ${turn > 0 ? 'right' : 'left'} ${turn.abs().round()}°';
    }

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            'Qibla Direction',
            style: theme.textTheme.headlineSmall,
            textAlign: TextAlign.center,
          ),
          Text(
            '${widget.controller.place.name} • ${qibla.round()}° from true '
                'north • ${distance.round()} km to the Kaaba',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          FilledButton.icon(
            onPressed: _toggleCompass,
            icon: Icon(_compassEnabled ? Icons.explore_off : Icons.explore),
            label: Text(
              _compassEnabled ? 'Turn Compass Off' : 'Turn Compass On',
            ),
          ),
          const SizedBox(height: 16),
          if (_compassEnabled) ...<Widget>[
            Center(
              child: SizedBox.square(
                dimension: math.min(MediaQuery.sizeOf(context).width - 48, 340),
                child: CompassDial(
                  heading: heading ?? 0,
                  qibla: qibla,
                  aligned: _aligned,
                ),
              ),
            ),
            const SizedBox(height: 16),
          ],
          Text(
            message,
            textAlign: TextAlign.center,
            style: theme.textTheme.titleLarge?.copyWith(
              color: _compassEnabled && _aligned ? Colors.green : null,
              fontWeight: _compassEnabled && _aligned ? FontWeight.bold : null,
            ),
          ),
          const SizedBox(height: 12),
          if (_compassEnabled && magnetic != null && isFieldDisturbed(magnetic))
            Card(
              color: theme.colorScheme.errorContainer,
              child: const ListTile(
                leading: Icon(Icons.warning_amber),
                title: Text('Calibration needed'),
                subtitle: Text(
                  'Move away from metal and magnets, then wave the phone in a '
                      'figure 8 a few times.',
                ),
              ),
            )
          else
            const Text(
              'Tip: for best accuracy remove magnetic covers and move the phone '
                  'in a figure 8 to calibrate.',
              textAlign: TextAlign.center,
            ),
          const SizedBox(height: 12),
          OutlinedButton.icon(
            onPressed: _locating ? null : _updateGps,
            icon: const Icon(Icons.my_location),
            label: Text(_locating ? 'Finding...' : 'Update location from GPS'),
          ),
        ],
      ),
    );
  }
}