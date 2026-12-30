import 'package:flutter/material.dart';

import '../logic/calculation_method.dart';
import '../models/prayer.dart';
import '../models/settings.dart';
import '../services/app_controller.dart';
import '../widgets/location_actions.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key, required this.controller});

  final AppController controller;

  Widget _title(BuildContext context, String text) => Padding(
    padding: const EdgeInsets.fromLTRB(4, 20, 4, 8),
    child: Text(
      text,
      style: Theme.of(context).textTheme.titleMedium?.copyWith(
        color: Theme.of(context).colorScheme.primary,
      ),
    ),
  );

  Widget _stepper({
    required String label,
    required String value,
    required VoidCallback onMinus,
    required VoidCallback onPlus,
  }) => ListTile(
    title: Text(label),
    trailing: Row(
      mainAxisSize: MainAxisSize.min,
      children: <Widget>[
        IconButton(
          tooltip: 'Decrease $label',
          onPressed: onMinus,
          icon: const Icon(Icons.remove_circle_outline),
        ),
        SizedBox(width: 56, child: Text(value, textAlign: TextAlign.center)),
        IconButton(
          tooltip: 'Increase $label',
          onPressed: onPlus,
          icon: const Icon(Icons.add_circle_outline),
        ),
      ],
    ),
  );

  String _signed(int v) => v > 0 ? '+$v' : '$v';

  @override
  Widget build(BuildContext context) {
    final AppSettings s = controller.settings;
    return SafeArea(
      child: ListView(
        padding: const EdgeInsets.all(12),
        children: <Widget>[
          _title(context, 'Location'),
          ListTile(
            leading: const Icon(Icons.location_on),
            title: Text(
              '${controller.place.name}, ${controller.place.country}',
            ),
            subtitle: Text(
              '${controller.place.latitude.toStringAsFixed(3)}, '
              '${controller.place.longitude.toStringAsFixed(3)} • '
              '${controller.place.timeZone}',
            ),
          ),
          LocationActions(controller: controller),
          _title(context, 'Calculation method'),
          DropdownButton<int>(
            isExpanded: true,
            // -1 means automatic.
            value: s.autoMethod ? -1 : s.method.index,
            items: <DropdownMenuItem<int>>[
              DropdownMenuItem<int>(
                value: -1,
                child: Text(
                  s.autoMethod
                      ? 'Automatic: ${s.method.label}'
                      : 'Automatic (by country)',
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              for (final CalculationMethod m in CalculationMethod.values)
                DropdownMenuItem<int>(
                  value: m.index,
                  child: Text(m.label, overflow: TextOverflow.ellipsis),
                ),
            ],
            onChanged: (int? v) {
              if (v == null) return;
              controller.setMethod(v < 0 ? null : CalculationMethod.values[v]);
            },
          ),
          _title(context, 'Juristic method (Madhhab)'),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final Madhhab m in Madhhab.values)
                ChoiceChip(
                  label: Text(m.label),
                  selected: s.madhhab == m,
                  onSelected: (_) => controller.setMadhhab(m),
                ),
            ],
          ),
          const Padding(
            padding: EdgeInsets.all(4),
            child: Text(
              'Only Asr changes: Hanafi is later. Shafi\'i, Maliki and Hanbali '
              'share the same Asr time.',
            ),
          ),
          _title(context, 'Manual adjustment (minutes)'),
          for (final Prayer p in Prayer.obligatory)
            _stepper(
              label: p.label,
              value: _signed(s.adjustments[p]!),
              onMinus: () => controller.setAdjustment(p, s.adjustments[p]! - 1),
              onPlus: () => controller.setAdjustment(p, s.adjustments[p]! + 1),
            ),
          _title(context, 'Adhan and notifications'),
          for (final Prayer p in Prayer.obligatory)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                children: <Widget>[
                  SizedBox(width: 76, child: Text(p.label)),
                  Expanded(
                    child: SegmentedButton<AlertMode>(
                      showSelectedIcon: false,
                      segments: <ButtonSegment<AlertMode>>[
                        for (final AlertMode m in AlertMode.values)
                          ButtonSegment<AlertMode>(
                            value: m,
                            label: Text(m.label),
                          ),
                      ],
                      selected: <AlertMode>{s.alerts[p]!},
                      onSelectionChanged: (Set<AlertMode> v) =>
                          controller.setAlert(p, v.first),
                    ),
                  ),
                ],
              ),
            ),
          Wrap(
            spacing: 8,
            children: <Widget>[
              for (final AlertMode m in <AlertMode>[
                AlertMode.notification,
                AlertMode.adhan,
              ])
                TextButton.icon(
                  onPressed: () async {
                    await controller.notifications.requestPermission();
                    await controller.notifications.showTest(m);
                  },
                  icon: const Icon(Icons.play_arrow),
                  label: Text('Test ${m.label}'),
                ),
            ],
          ),
          _title(context, 'Islamic date correction (days)'),
          _stepper(
            label: 'Hijri date',
            value: _signed(s.hijriAdjustment),
            onMinus: () => controller.setHijriAdjustment(s.hijriAdjustment - 1),
            onPlus: () => controller.setHijriAdjustment(s.hijriAdjustment + 1),
          ),
          _title(context, 'Appearance'),
          SwitchListTile(
            title: const Text('24-hour clock'),
            value: s.use24Hour,
            onChanged: controller.setUse24Hour,
          ),
          const Padding(
            padding: EdgeInsets.all(8),
            child: Text(
              'City data: GeoNames (CC BY 4.0). Magnetic model: WMM2025. '
              'Please compare times with your local mosque.',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    );
  }
}
