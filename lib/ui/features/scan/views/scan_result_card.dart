import 'package:material_ui/material_ui.dart';

import '../../../../domain/conference_calendar.dart';

class PersonMark {
  const PersonMark({required this.name, required this.recorded, this.recordedLabel});

  final String name;
  final bool recorded;
  final String? recordedLabel;
}

class ScanResultCard extends StatelessWidget {
  const ScanResultCard({
    super.key,
    required this.code,
    required this.affiliation,
    required this.category,
    required this.participant,
    required this.onMark,
    this.activity = ScanActivity.onsiteRegistration,
    this.foodPreference = '',
    this.alert,
  });

  final String code;
  final String affiliation;
  final String category;
  final ScanActivity activity;
  final PersonMark participant;
  final String foodPreference;
  final String? alert;
  final ValueChanged<ScanPerson> onMark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(code, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600)),
                ),
                Chip(
                  label: Text(activity.label),
                  visualDensity: VisualDensity.compact,
                ),
              ],
            ),
            if (affiliation.isNotEmpty) Text(affiliation),
            if (category.isNotEmpty)
              Text(category, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            if (activity.isMeal && foodPreference.isNotEmpty) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.restaurant_outlined, size: 16, color: theme.colorScheme.primary),
                  const SizedBox(width: 6),
                  Text(
                    'Food preference: $foodPreference',
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                  ),
                ],
              ),
            ],
            if (alert != null) ...[
              const SizedBox(height: 12),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: theme.colorScheme.errorContainer,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber_rounded, color: theme.colorScheme.onErrorContainer, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        alert!,
                        key: const Key('duplicate-alert'),
                        style: TextStyle(
                          color: theme.colorScheme.onErrorContainer,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 12),
            _PersonTile(
              person: ScanPerson.participant,
              activity: activity,
              mark: participant,
              onMark: onMark,
            ),
          ],
        ),
      ),
    );
  }
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({
    required this.person,
    required this.activity,
    required this.mark,
    required this.onMark,
  });

  final ScanPerson person;
  final ScanActivity activity;
  final PersonMark mark;
  final ValueChanged<ScanPerson> onMark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final actionLabel = switch (activity) {
      ScanActivity.pendrive => mark.recorded ? 'Pendrive already given' : 'Mark pendrive given',
      ScanActivity.certificate =>
        mark.recorded ? 'Certificate already given' : 'Mark certificate given',
      _ => mark.recorded
          ? (activity.isMeal ? 'Already eaten' : 'Already registered')
          : (activity.isMeal ? 'Mark ${activity.shortLabel}' : 'Confirm check-in'),
    };

    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: mark.recorded ? theme.colorScheme.error : theme.colorScheme.primary,
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(mark.name, style: theme.textTheme.titleSmall),
                  Text(person.label, style: theme.textTheme.labelMedium),
                  if (mark.recorded && mark.recordedLabel != null)
                    Text('Scanned ${mark.recordedLabel}', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(width: 12),
            FilledButton(
              key: Key('mark-${person.storageValue}'),
              onPressed: mark.recorded ? null : () => onMark(person),
              child: Text(actionLabel),
            ),
          ],
        ),
      ),
    );
  }
}
