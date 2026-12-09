import 'package:material_ui/material_ui.dart';

import '../../../../domain/content.dart';
import '../../../../l10n/app_localizations.dart';
import '../content_scaffold.dart';

class CapacityView extends StatelessWidget {
  const CapacityView({super.key, required this.model});

  final ContentViewModel<CapacityRow> model;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) {
        return RefreshBody(
          loading: model.loading,
          error: model.error,
          empty: model.items.isEmpty,
          emptyText: l10n.noCategories,
          onRefresh: model.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(l10n.infoCapacity, style: Theme.of(context).textTheme.headlineSmall),
                  ),
                  IconButton(
                    tooltip: 'Refresh',
                    onPressed: model.loading ? null : model.load,
                    icon: const Icon(Icons.refresh),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              const _Legend(),
              const SizedBox(height: 12),
              if (model.items.any((row) => !row.unset)) ...[
                _TotalSummaryCard(items: model.items),
                const SizedBox(height: 12),
              ],
              for (final row in model.items) ...[
                _CapacityCard(row: row),
                const SizedBox(height: 12),
              ],
            ],
          ),
        );
      },
    );
  }
}

class _Legend extends StatelessWidget {
  const _Legend();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Wrap(
      spacing: 16,
      runSpacing: 8,
      children: [
        _Swatch(color: _CapacityCard.registeredColor, label: l10n.legendRegistered),
        _Swatch(color: _CapacityCard.remainingColor, label: l10n.legendRemaining),
      ],
    );
  }
}

class _Swatch extends StatelessWidget {
  const _Swatch({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 14, height: 14, color: color),
        const SizedBox(width: 6),
        Text(label),
      ],
    );
  }
}

class _TotalSummaryCard extends StatelessWidget {
  const _TotalSummaryCard({required this.items});

  final List<CapacityRow> items;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    var totalExpected = 0;
    var totalCheckedIn = 0;
    for (final row in items) {
      if (row.unset) continue;
      totalExpected += row.capacity;
      totalCheckedIn += row.registered;
    }
    final remaining = (totalExpected - totalCheckedIn).clamp(0, totalExpected);
    return Card(
      color: theme.colorScheme.surfaceContainerLow,
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Physical registration overall: $totalCheckedIn / $totalExpected',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
            ),
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(8),
              child: SizedBox(
                height: 18,
                child: Row(
                  children: [
                    if (totalCheckedIn > 0)
                      Expanded(flex: totalCheckedIn, child: const ColoredBox(color: _CapacityCard.registeredColor)),
                    if (remaining > 0)
                      Expanded(flex: remaining, child: const ColoredBox(color: _CapacityCard.remainingColor)),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text('Pending physical check-in: $remaining', style: theme.textTheme.bodySmall),
          ],
        ),
      ),
    );
  }
}

class _CapacityCard extends StatelessWidget {
  const _CapacityCard({required this.row});

  static const registeredColor = Color(0xFF1B7F4E);
  static const remainingColor = Color(0xFFC62828);

  final CapacityRow row;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final registeredLabel = l10n.capacityRegistered(row.registered);
    final remainingLabel = row.unset ? l10n.capacityNotSet : l10n.capacityRemaining(row.remaining);
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(row.label, style: theme.textTheme.titleMedium),
            const SizedBox(height: 8),
            Semantics(
              label: '$registeredLabel, $remainingLabel',
              child: row.unset
                  ? Text(l10n.capacityNotSet)
                  : ClipRRect(
                      borderRadius: BorderRadius.circular(8),
                      child: SizedBox(
                        height: 18,
                        child: Row(
                          children: [
                            if (row.registered > 0)
                              Expanded(flex: row.registered, child: const ColoredBox(color: registeredColor)),
                            if (row.remaining > 0)
                              Expanded(flex: row.remaining, child: const ColoredBox(color: remainingColor)),
                          ],
                        ),
                      ),
                    ),
            ),
            const SizedBox(height: 8),
            Text(registeredLabel),
            Text(row.full ? l10n.fullCategory : remainingLabel),
          ],
        ),
      ),
    );
  }
}
