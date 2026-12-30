import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../models/prayer.dart';
import '../services/app_controller.dart';

/// Prayer times for a whole month, fitted to screen width without horizontal swipe.
class TimetableScreen extends StatefulWidget {
  const TimetableScreen({super.key, required this.controller});

  final AppController controller;

  @override
  State<TimetableScreen> createState() => _TimetableScreenState();
}

class _TimetableScreenState extends State<TimetableScreen> {
  int _offset = 0;

  @override
  Widget build(BuildContext context) {
    final AppController c = widget.controller;
    final DateTime today = c.toPlaceTime(DateTime.now());
    final DateTime month = DateTime.utc(today.year, today.month + _offset);
    final int days = DateTime.utc(month.year, month.month + 1, 0).day;
    final ThemeData theme = Theme.of(context);
    final List<Prayer> prayers = Prayer.values;

    return SafeArea(
      child: Column(
        children: <Widget>[
          Row(
            children: <Widget>[
              IconButton(
                tooltip: 'Previous month',
                onPressed: () => setState(() => _offset--),
                icon: const Icon(Icons.chevron_left),
              ),
              Expanded(
                child: Text(
                  '${monthNames[month.month - 1]} ${month.year}',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.titleLarge,
                ),
              ),
              IconButton(
                tooltip: 'Next month',
                onPressed: () => setState(() => _offset++),
                icon: const Icon(Icons.chevron_right),
              ),
            ],
          ),
          Text('${c.place.name} • ${c.settings.madhhab.label}'),
          const SizedBox(height: 8),
          _HeaderRow(prayers: prayers, theme: theme),
          const Divider(height: 1),
          Expanded(
            child: ListView.separated(
              itemCount: days,
              separatorBuilder: (_, _) => const Divider(height: 1, thickness: 0.4),
              itemBuilder: (BuildContext context, int index) {
                final int day = index + 1;
                final Map<Prayer, DateTime> times = c.timesFor(
                  month.year,
                  month.month,
                  day,
                );
                final bool isToday =
                    _offset == 0 &&
                        day == today.day &&
                        month.month == today.month;

                return Container(
                  color: isToday ? theme.colorScheme.primaryContainer : null,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 10,
                  ),
                  child: Row(
                    children: <Widget>[
                      SizedBox(
                        width: 28,
                        child: Text(
                          '$day',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontWeight: isToday
                                ? FontWeight.bold
                                : FontWeight.w500,
                            fontSize: 12,
                          ),
                        ),
                      ),
                      for (final Prayer p in prayers)
                        Expanded(
                          child: Text(
                            formatTime(
                              c.toPlaceTime(times[p]!),
                              use24Hour: c.settings.use24Hour,
                              suffix: false,
                            ),
                            textAlign: TextAlign.center,
                            maxLines: 1,
                            softWrap: false,
                            overflow: TextOverflow.clip,
                            style: TextStyle(
                              fontSize: 11,
                              fontWeight: isToday
                                  ? FontWeight.w600
                                  : FontWeight.normal,
                              fontFeatures: const <FontFeature>[
                                FontFeature.tabularFigures(),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _HeaderRow extends StatelessWidget {
  const _HeaderRow({required this.prayers, required this.theme});

  final List<Prayer> prayers;
  final ThemeData theme;

  @override
  Widget build(BuildContext context) {
    final TextStyle style = theme.textTheme.labelSmall!.copyWith(
      fontWeight: FontWeight.bold,
    );
    return Container(
      color: theme.colorScheme.surfaceContainerHighest,
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      child: Row(
        children: <Widget>[
          SizedBox(
            width: 28,
            child: Text('Day', textAlign: TextAlign.center, style: style),
          ),
          for (final Prayer p in prayers)
            Expanded(
              child: Text(
                p.label,
                textAlign: TextAlign.center,
                maxLines: 1,
                softWrap: false,
                overflow: TextOverflow.ellipsis,
                style: style,
              ),
            ),
        ],
      ),
    );
  }
}