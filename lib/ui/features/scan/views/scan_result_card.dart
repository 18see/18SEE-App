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
    required this.selected,
    required this.onMark,
    this.spouse,
    this.alert,
  });

  final String code;
  final String affiliation;
  final String category;
  final PersonMark participant;
  final PersonMark? spouse;
  final ScanPerson selected;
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
            Text(code, style: theme.textTheme.titleMedium),
            if (affiliation.isNotEmpty) Text(affiliation),
            if (category.isNotEmpty)
              Text(category, style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
            if (alert != null) ...[
              const SizedBox(height: 12),
              Text(alert!, key: const Key('duplicate-alert'), style: TextStyle(color: theme.colorScheme.error)),
            ],
            const SizedBox(height: 12),
            _PersonTile(
              person: ScanPerson.participant,
              mark: participant,
              selected: selected == ScanPerson.participant,
              onMark: onMark,
            ),
            if (spouse != null) ...[
              const SizedBox(height: 8),
              _PersonTile(
                person: ScanPerson.spouse,
                mark: spouse!,
                selected: selected == ScanPerson.spouse,
                onMark: onMark,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _PersonTile extends StatelessWidget {
  const _PersonTile({
    required this.person,
    required this.mark,
    required this.selected,
    required this.onMark,
  });

  final ScanPerson person;
  final PersonMark mark;
  final bool selected;
  final ValueChanged<ScanPerson> onMark;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(12),
        border: Border.all(
          color: selected ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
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
              child: Text(mark.recorded ? 'Already scanned' : 'Mark'),
            ),
          ],
        ),
      ),
    );
  }
}
