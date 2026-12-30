import 'package:flutter/material.dart';

import '../services/app_controller.dart';
import 'home_screen.dart';
import 'qibla_screen.dart';
import 'settings_screen.dart';
import 'tasbeeh_screen.dart';
import 'timetable_screen.dart';

/// Bottom navigation between the five screens.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    final AppController c = widget.controller;
    return Scaffold(
      // Only the visible screen is built, so sensors stop when not needed.
      // Only the visible screen is built, so sensors stop when not needed.
      body: ListenableBuilder(
        listenable: c,
        builder: (BuildContext context, _) {
          final int safeIndex = _index.clamp(0, 4);
          return switch (safeIndex) {
            0 => HomeScreen(controller: c),
            1 => QiblaScreen(controller: c),
            2 => TimetableScreen(controller: c),
            3 => TasbeehScreen(controller: c),
            4 => SettingsScreen(controller: c),
            _ => throw StateError('Unhandled tab index: $safeIndex'),
          };
        },
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: (int i) => setState(() => _index = i),
        animationDuration: const Duration(milliseconds: 400),
        destinations: const <NavigationDestination>[
          NavigationDestination(
            icon: Icon(Icons.access_time_rounded),
            selectedIcon: Icon(Icons.access_time_filled_rounded),
            label: 'Times',
          ),
          NavigationDestination(
            icon: Icon(Icons.explore_outlined),
            selectedIcon: Icon(Icons.explore),
            label: 'Qibla',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_month_outlined),
            selectedIcon: Icon(Icons.calendar_month),
            label: 'Month',
          ),
          NavigationDestination(
            icon: Icon(Icons.touch_app_outlined),
            selectedIcon: Icon(Icons.touch_app),
            label: 'Tasbeeh',
          ),
          NavigationDestination(
            icon: Icon(Icons.settings_outlined),
            selectedIcon: Icon(Icons.settings),
            label: 'Settings',
          ),
        ],
      ),
    );
  }
}