import 'dart:async';

import 'package:flutter/material.dart';

import 'core/theme.dart';
import 'screens/home_shell.dart';
import 'screens/welcome_screen.dart';
import 'services/app_controller.dart';

class NamazApp extends StatefulWidget {
  const NamazApp({super.key, required this.controller});

  final AppController controller;

  @override
  State<NamazApp> createState() => _NamazAppState();
}

class _NamazAppState extends State<NamazApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    WidgetsBinding.instance.addPostFrameCallback((_) => _startAlerts());
  }

  Future<void> _startAlerts() async {
    if (widget.controller.settings.place == null) return;
    await widget.controller.notifications.requestPermission();
    await widget.controller.rescheduleAlerts();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    // Keeps the next two weeks of alerts filled.
    if (state == AppLifecycleState.resumed) {
      unawaited(widget.controller.rescheduleAlerts());
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.controller,
      builder: (BuildContext context, _) => MaterialApp(
        title: 'Namaz Times',
        debugShowCheckedModeBanner: false,
        theme: buildTheme(),
        home: widget.controller.settings.place == null
            ? WelcomeScreen(controller: widget.controller)
            : HomeShell(controller: widget.controller),
      ),
    );
  }
}
