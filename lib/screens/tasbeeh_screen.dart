import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/app_controller.dart';

/// A simple digital counter for dhikr.
class TasbeehScreen extends StatelessWidget {
  const TasbeehScreen({super.key, required this.controller});

  final AppController controller;

  static const List<(String, String)> _phrases = <(String, String)>[
    ('SubhanAllah', 'سُبْحَانَ ٱللَّٰهِ'),
    ('Alhamdulillah', 'ٱلْحَمْدُ لِلَّٰهِ'),
    ('Allahu Akbar', 'ٱللَّٰهُ أَكْبَرُ'),
    ('Astaghfirullah', 'أَسْتَغْفِرُ ٱللَّٰهَ'),
    ('La ilaha illallah', 'لَا إِلَٰهَ إِلَّا ٱللَّٰهُ'),
  ];

  static const List<int> _targets = <int>[33, 34, 99, 100];

  void _count() {
    final int next = controller.settings.tasbeehCount + 1;
    if (next % controller.settings.tasbeehTarget == 0) {
      HapticFeedback.heavyImpact();
    } else {
      HapticFeedback.selectionClick();
    }
    controller.setTasbeeh(count: next);
  }

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final int count = controller.settings.tasbeehCount;
    final int target = controller.settings.tasbeehTarget;
    final int phrase = controller.settings.tasbeehPhrase % _phrases.length;
    final int inRound = count > 0 && count % target == 0
        ? target
        : count % target;

    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(16),
        children: <Widget>[
          Text(
            _phrases[phrase].$2,
            textAlign: TextAlign.center,
            textDirection: TextDirection.rtl,
            style: theme.textTheme.headlineMedium,
          ),
          const SizedBox(height: 8),
          Wrap(
            alignment: WrapAlignment.center,
            spacing: 8,
            children: <Widget>[
              for (int i = 0; i < _phrases.length; i++)
                ChoiceChip(
                  label: Text(_phrases[i].$1),
                  selected: i == phrase,
                  onSelected: (_) => controller.setTasbeeh(phrase: i, count: 0),
                ),
            ],
          ),
          const SizedBox(height: 24),
          Center(
            child: SizedBox.square(
              dimension: 220,
              child: Stack(
                fit: StackFit.expand,
                children: <Widget>[
                  CircularProgressIndicator(
                    value: inRound / target,
                    strokeWidth: 10,
                    backgroundColor: theme.colorScheme.surfaceContainerHighest,
                  ),
                  Padding(
                    padding: const EdgeInsets.all(18),
                    child: FilledButton(
                      style: FilledButton.styleFrom(
                        shape: const CircleBorder(),
                      ),
                      onPressed: _count,
                      child: Text(
                        '$inRound',
                        style: theme.textTheme.displayLarge?.copyWith(
                          color: theme.colorScheme.onPrimary,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Total: $count   •   Rounds completed: ${count ~/ target}',
            textAlign: TextAlign.center,
          ),
          const SizedBox(height: 16),
          Center(
            child: SegmentedButton<int>(
              segments: <ButtonSegment<int>>[
                for (final int t in _targets)
                  ButtonSegment<int>(value: t, label: Text('$t')),
              ],
              selected: <int>{target},
              onSelectionChanged: (Set<int> v) =>
                  controller.setTasbeeh(target: v.first),
            ),
          ),
          const SizedBox(height: 12),
          Center(
            child: TextButton.icon(
              onPressed: () => controller.setTasbeeh(count: 0),
              icon: const Icon(Icons.refresh),
              label: const Text('Reset'),
            ),
          ),
        ],
      ),
    );
  }
}
