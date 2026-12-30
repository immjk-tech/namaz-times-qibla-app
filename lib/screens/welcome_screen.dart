import 'package:flutter/material.dart';

import '../services/app_controller.dart';
import '../widgets/location_actions.dart';

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: <Widget>[
                Icon(Icons.mosque, size: 96, color: theme.colorScheme.primary),
                const SizedBox(height: 24),
                Text('Namaz Times', style: theme.textTheme.headlineMedium),
                const SizedBox(height: 8),
                const Text(
                  'Set your location to see prayer times and the Qibla.',
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                LocationActions(controller: controller),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
