import 'package:material_ui/material_ui.dart';

import '../../../../domain/conference_calendar.dart';

class AttendanceDayBar extends StatelessWidget {
  const AttendanceDayBar({
    super.key,
    required this.now,
    required this.preview,
    required this.selected,
    required this.onSelected,
  });

  final DateTime now;
  final bool preview;
  final ScanActivity selected;
  final ValueChanged<ScanActivity> onSelected;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final activity in ScanActivity.values)
          FilledButton.tonal(
            key: Key('activity-${activity.storageValue}'),
            onPressed: ConferenceCalendar.isEnabled(activity, now, preview: preview)
                ? () => onSelected(activity)
                : null,
            style: activity == selected
                ? FilledButton.styleFrom(
                    backgroundColor: Theme.of(context).colorScheme.primary,
                    foregroundColor: Theme.of(context).colorScheme.onPrimary,
                  )
                : null,
            child: Text(activity.label),
          ),
      ],
    );
  }
}
