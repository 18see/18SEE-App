import 'package:material_ui/material_ui.dart';

import '../../../../domain/conference_calendar.dart';

class AttendanceDayBar extends StatelessWidget {
  const AttendanceDayBar({
    super.key,
    required this.now,
    required this.preview,
    required this.selected,
    required this.onSelected,
    this.counts = const {},
  });

  final DateTime now;
  final bool preview;
  final ScanActivity selected;
  final ValueChanged<ScanActivity> onSelected;
  final Map<String, int> counts;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final selectedGroup = selected.dayGroup;
    final meals = (selectedGroup == ScanDayGroup.physical ||
            selectedGroup == ScanDayGroup.pendrive ||
            selectedGroup == ScanDayGroup.certificate)
        ? const <ScanActivity>[]
        : selectedGroup.activities;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final group in ScanDayGroup.values)
              FilledButton.tonal(
                key: Key(
                  group == ScanDayGroup.physical
                      ? 'activity-onsite_registration'
                      : 'activity-${group.key}',
                ),
                onPressed: ConferenceCalendar.isDayGroupEnabled(group, now, preview: preview)
                    ? () {
                        if (group == selectedGroup) return;
                        onSelected(group.activities.first);
                      }
                    : null,
                style: group == selectedGroup
                    ? FilledButton.styleFrom(
                        backgroundColor: theme.colorScheme.primary,
                        foregroundColor: theme.colorScheme.onPrimary,
                      )
                    : null,
                child: Text(group.label),
              ),
          ],
        ),
        if (meals.isNotEmpty) ...[
          const SizedBox(height: 12),
          Text(
            'Select meal for ${selectedGroup.label}',
            style: theme.textTheme.labelLarge?.copyWith(color: theme.colorScheme.onSurfaceVariant),
          ),
          const SizedBox(height: 6),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final meal in meals)
                ChoiceChip(
                  key: Key('meal-${meal.storageValue}'),
                  selected: meal == selected,
                  label: Text(
                    counts.containsKey(meal.storageValue)
                        ? '${meal.shortLabel} (${meal.timeWindow}) · ${counts[meal.storageValue]}'
                        : '${meal.shortLabel} (${meal.timeWindow})',
                  ),
                  onSelected: (_) => onSelected(meal),
                ),
            ],
          ),
        ],
      ],
    );
  }
}
