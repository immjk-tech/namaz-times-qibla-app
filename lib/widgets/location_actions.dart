import 'package:flutter/material.dart';

import '../models/city.dart';
import '../screens/city_picker_screen.dart';
import '../services/app_controller.dart';

/// Buttons for the two ways of choosing a location.
class LocationActions extends StatefulWidget {
  const LocationActions({super.key, required this.controller});

  final AppController controller;

  @override
  State<LocationActions> createState() => _LocationActionsState();
}

class _LocationActionsState extends State<LocationActions> {
  bool _busy = false;

  Future<void> _useGps() async {
    final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
    // Kept in a variable: this widget may be gone once the place is set.
    final AppController controller = widget.controller;
    setState(() => _busy = true);
    try {
      await controller.useGps();
      await controller.notifications.requestPermission();
      await controller.rescheduleAlerts();
    } catch (error) {
      messenger.showSnackBar(SnackBar(content: Text('$error')));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _choose() async {
    final AppController controller = widget.controller;
    final Place? place = await Navigator.of(context).push<Place>(
      MaterialPageRoute<Place>(
        builder: (_) => CityPickerScreen(cities: controller.cities),
      ),
    );
    if (place == null) return;
    controller.setPlace(place);
    await controller.notifications.requestPermission();
    await controller.rescheduleAlerts();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        FilledButton.icon(
          onPressed: _busy ? null : _useGps,
          icon: _busy
              ? const SizedBox.square(
                  dimension: 18,
                  child: CircularProgressIndicator(strokeWidth: 2),
                )
              : const Icon(Icons.my_location),
          label: Text(_busy ? 'Finding your location...' : 'Use GPS location'),
        ),
        const SizedBox(height: 8),
        OutlinedButton.icon(
          onPressed: _busy ? null : _choose,
          icon: const Icon(Icons.public),
          label: const Text('Choose country and city'),
        ),
      ],
    );
  }
}
