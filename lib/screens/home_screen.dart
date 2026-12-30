
import 'dart:async';
import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../logic/hijri.dart';
import '../logic/schedule.dart';
import '../models/prayer.dart';
import '../models/settings.dart';
import '../services/app_controller.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late final Timer _timer;

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(
      const Duration(seconds: 1),
          (_) => setState(() {}),
    );
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final AppController c = widget.controller;
    final DateTime now = DateTime.now();
    final DateTime today = c.toPlaceTime(now);

    final List<Map<Prayer, DateTime>> days = [
      for (int offset = -1; offset <= 1; offset++)
        c.timesFor(today.year, today.month, today.day + offset),
    ];

    final ScheduleStatus status = ScheduleStatus.at(now, days);
    final HijriDate? hijri = c.hijriFor(today);

    const Color green = Color(0xFF064E3B);
    const Color gold = Color(0xFFD6AD60);
    const Color background = Color(0xFFF5F7F2);

    return SafeArea(
      child: Container(
        color: background,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(18, 20, 18, 24),
          children: [
            // Greeting and location
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Assalamu Alaikum',
                        style: TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.bold,
                          color: green,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        '${c.place.name}, ${c.place.country}',
                        style: const TextStyle(
                          color: Colors.black54,
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE2EDE5),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Icon(
                    Icons.mosque_rounded,
                    color: green,
                    size: 30,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 18),

            // Date information
            Container(
              padding: const EdgeInsets.all(15),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  const Icon(Icons.calendar_month, color: green),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          formatDate(today),
                          style: const TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 14,
                          ),
                        ),
                        if (hijri != null)
                          Text(
                            hijri.toString(),
                            style: const TextStyle(
                              color: Colors.black54,
                              fontSize: 13,
                            ),
                          ),
                      ],
                    ),
                  ),
                  const Icon(
                    Icons.calendar_today_outlined,
                    color: gold,
                  ),
                ],
              ),
            ),

            const SizedBox(height: 22),

            // Next prayer heading
            const Text(
              'NEXT PRAYER',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.5,
                color: green,
              ),
            ),

            const SizedBox(height: 10),

            // Next prayer card
            _NextPrayerCard(
              controller: c,
              status: status,
              now: now,
            ),

            const SizedBox(height: 26),

            // Prayer timetable heading
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Prayer Timings',
                  style: TextStyle(
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                    color: green,
                  ),
                ),
                Text(
                  'Today',
                  style: TextStyle(
                    color: Colors.green.shade700,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),

            const SizedBox(height: 12),

            // All five prayers
            for (final Prayer prayer in Prayer.values)
              _PrayerRow(
                controller: c,
                prayer: prayer,
                time: days[1][prayer]!,
                isCurrent: status.current?.prayer == prayer,
              ),
          ],
        ),
      ),
    );
  }
}

class _NextPrayerCard extends StatelessWidget {
  const _NextPrayerCard({
    required this.controller,
    required this.status,
    required this.now,
  });

  final AppController controller;
  final ScheduleStatus status;
  final DateTime now;

  @override
  Widget build(BuildContext context) {
    final PrayerEvent? current = status.current;

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 25,
      ),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [
            Color(0xFF064E3B),
            Color(0xFF0F766E),
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.20),
            blurRadius: 14,
            offset: const Offset(0, 6),
          ),
        ],
      ),
      child: Column(
        children: [
          const Icon(
            Icons.mosque_rounded,
            color: Color(0xFFD6AD60),
            size: 34,
          ),
          const SizedBox(height: 12),
          Text(
            current == null
                ? 'No prayer time right now'
                : 'Current Prayer: ${current.prayer.label}',
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 12),
          Text(
            formatCountdown(status.next.time.difference(now)),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 38,
              fontWeight: FontWeight.bold,
              letterSpacing: 2,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            'Time remaining until ${status.next.prayer.label}',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 14,
            ),
          ),
          const SizedBox(height: 14),
          Container(
            padding: const EdgeInsets.symmetric(
              horizontal: 18,
              vertical: 9,
            ),
            decoration: BoxDecoration(
              color: const Color(0xFFD6AD60),
              borderRadius: BorderRadius.circular(30),
            ),
            child: Text(
              formatTime(
                controller.toPlaceTime(status.next.time),
                use24Hour: controller.settings.use24Hour,
              ),
              style: const TextStyle(
                color: Color(0xFF064E3B),
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _PrayerRow extends StatelessWidget {
  const _PrayerRow({
    required this.controller,
    required this.prayer,
    required this.time,
    required this.isCurrent,
  });

  final AppController controller;
  final Prayer prayer;
  final DateTime time;
  final bool isCurrent;

  IconData get prayerIcon {
    switch (prayer) {
      case Prayer.fajr:
        return Icons.wb_twilight;

      case Prayer.sunrise:
        return Icons.wb_sunny_outlined;

      case Prayer.dhuhr:
        return Icons.wb_sunny;

      case Prayer.asr:
        return Icons.sunny;

      case Prayer.maghrib:
        return Icons.nights_stay_outlined;

      case Prayer.isha:
        return Icons.dark_mode_outlined;
    }
  }

  @override
  Widget build(BuildContext context) {
    final AlertMode? mode = controller.settings.alerts[prayer];

    return Container(
      margin: const EdgeInsets.only(bottom: 10),
      decoration: BoxDecoration(
        color: isCurrent ? const Color(0xFFE2EDE5) : Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: isCurrent
              ? const Color(0xFF0F766E)
              : Colors.transparent,
          width: 1.5,
        ),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 5,
        ),
        leading: Container(
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: const Color(0xFFEAF1EB),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            prayerIcon,
            color: const Color(0xFF0F766E),
            size: 23,
          ),
        ),
        title: Text(
          prayer.label,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: isCurrent
                ? const Color(0xFF064E3B)
                : Colors.black87,
          ),
        ),
        subtitle: Text(
          prayer.arabic,
          style: const TextStyle(fontSize: 13),
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              formatTime(
                controller.toPlaceTime(time),
                use24Hour: controller.settings.use24Hour,
              ),
              style: const TextStyle(
                fontSize: 15,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (mode != null)
              IconButton(
                tooltip: 'Alert: ${mode.label}. Tap to change.',
                icon: Icon(
                  switch (mode) {
                    AlertMode.off => Icons.notifications_off_outlined,
                    AlertMode.notification =>
                    Icons.notifications_active_outlined,
                    AlertMode.adhan => Icons.volume_up,
                  },
                  color: const Color(0xFF0F766E),
                ),
                onPressed: () {
                  final AlertMode next = AlertMode.values[
                  (mode.index + 1) % AlertMode.values.length
                  ];

                  controller.setAlert(prayer, next);

                  ScaffoldMessenger.of(context)
                    ..hideCurrentSnackBar()
                    ..showSnackBar(
                      SnackBar(
                        content: Text('${prayer.label}: ${next.label}'),
                        duration: const Duration(seconds: 1),
                      ),
                    );
                },
              ),
          ],
        ),
      ),
    );
  }
}
