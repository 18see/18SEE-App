import 'package:material_ui/material_ui.dart';
import 'package:qr_flutter/qr_flutter.dart';

import '../../../../data/conference_repository.dart';
import '../view_models/extra_badges_view_model.dart';

class ExtraBadgesView extends StatelessWidget {
  const ExtraBadgesView({super.key, required this.viewModel});

  final ExtraBadgesViewModel viewModel;

  Future<void> _showQrDialog(
    BuildContext context, {
    required String code,
    required String fullName,
    String? badgeName,
    String? category,
  }) {
    final theme = Theme.of(context);
    return showDialog<void>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Assigned badge QR'),
        content: SizedBox(
          width: 300,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: theme.colorScheme.outlineVariant),
                ),
                child: QrImageView(
                  data: code,
                  size: 200,
                  backgroundColor: Colors.white,
                ),
              ),
              const SizedBox(height: 14),
              SelectableText(
                code,
                style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(
                fullName,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleSmall,
              ),
              if (badgeName != null && badgeName.isNotEmpty && badgeName != fullName) ...[
                const SizedBox(height: 2),
                Text(
                  'Badge: $badgeName',
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
              if (category != null && category.isNotEmpty) ...[
                const SizedBox(height: 2),
                Text(
                  category,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ],
            ],
          ),
        ),
        actions: [
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Done'),
          ),
        ],
      ),
    );
  }

  Future<void> _pickAndAssign(BuildContext context, ExtraBadgeRequest request) async {
    final available = viewModel.availableBadges;
    if (available.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No unassigned Extra badges are available.')),
      );
      return;
    }

    final selected = await showModalBottomSheet<AvailableExtraBadge>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (sheetContext) {
        return _BadgePickerSheet(
          request: request,
          available: available,
        );
      },
    );
    if (selected == null || !context.mounted) return;

    final result = await viewModel.assign(
      requestId: request.id,
      registrationId: selected.id,
    );
    if (!context.mounted) return;
    if (result != null) {
      await _showQrDialog(
        context,
        code: result.participantCode,
        fullName: result.fullName,
        badgeName: request.badgeName,
        category: result.category,
      );
    } else if (viewModel.error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(viewModel.error!)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: viewModel,
      builder: (context, _) {
        final items = viewModel.filteredRequests;
        return RefreshIndicator(
          onRefresh: viewModel.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
            children: [
              Row(
                children: [
                  Expanded(
                    child: SegmentedButton<ExtraBadgesFilter>(
                      segments: [
                        ButtonSegment(
                          value: ExtraBadgesFilter.pending,
                          label: Text('Pending (${viewModel.pendingCount})'),
                        ),
                        ButtonSegment(
                          value: ExtraBadgesFilter.assigned,
                          label: Text('Assigned (${viewModel.assignedCount})'),
                        ),
                      ],
                      selected: {viewModel.filter},
                      onSelectionChanged: (s) => viewModel.setFilter(s.first),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Card(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      Icon(Icons.badge_outlined, color: theme.colorScheme.primary),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          '${viewModel.availableBadges.length} unassigned Extra badges available',
                          style: theme.textTheme.bodyMedium,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Refresh',
                        onPressed: viewModel.loading ? null : viewModel.load,
                        icon: const Icon(Icons.refresh),
                      ),
                    ],
                  ),
                ),
              ),
              if (viewModel.error != null) ...[
                const SizedBox(height: 8),
                Text(
                  viewModel.error!,
                  style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
                ),
              ],
              const SizedBox(height: 8),
              if (viewModel.loading && viewModel.requests.isEmpty)
                const Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                )
              else if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(24),
                  child: Center(
                    child: Text(
                      viewModel.filter == ExtraBadgesFilter.pending
                          ? 'No pending participant submissions.'
                          : 'No assigned extra badges yet.',
                      style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                    ),
                  ),
                )
              else
                for (final req in items) ...[
                  _RequestCard(
                    request: req,
                    busy: viewModel.assigning,
                    onAssign: () => _pickAndAssign(context, req),
                    onShowQr: req.assignedParticipantCode == null
                        ? null
                        : () => _showQrDialog(
                              context,
                              code: req.assignedParticipantCode!,
                              fullName: req.fullName,
                              badgeName: req.badgeName,
                            ),
                  ),
                  const SizedBox(height: 8),
                ],
            ],
          ),
        );
      },
    );
  }
}

class _RequestCard extends StatelessWidget {
  const _RequestCard({
    required this.request,
    required this.busy,
    required this.onAssign,
    this.onShowQr,
  });

  final ExtraBadgeRequest request;
  final bool busy;
  final VoidCallback onAssign;
  final VoidCallback? onShowQr;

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
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        request.fullName,
                        style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      if (request.badgeName.isNotEmpty && request.badgeName != request.fullName)
                        Text(
                          'Badge: ${request.badgeName}',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                    ],
                  ),
                ),
                if (request.isAssigned && request.assignedParticipantCode != null)
                  Chip(
                    label: Text(request.assignedParticipantCode!),
                    visualDensity: VisualDensity.compact,
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              '${request.designation} · ${request.department}, ${request.affiliation} (${request.country})',
              style: theme.textTheme.bodySmall,
            ),
            const SizedBox(height: 4),
            Text(
              '${request.email} · ${request.mobile} · Food: ${request.foodPreference}',
              style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 8),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                if (!request.isAssigned)
                  FilledButton.icon(
                    onPressed: busy ? null : onAssign,
                    icon: const Icon(Icons.assignment_ind_outlined, size: 18),
                    label: const Text('Assign badge'),
                  )
                else if (onShowQr != null)
                  OutlinedButton.icon(
                    onPressed: onShowQr,
                    icon: const Icon(Icons.qr_code_2, size: 18),
                    label: const Text('Show QR'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _BadgePickerSheet extends StatefulWidget {
  const _BadgePickerSheet({required this.request, required this.available});

  final ExtraBadgeRequest request;
  final List<AvailableExtraBadge> available;

  @override
  State<_BadgePickerSheet> createState() => _BadgePickerSheetState();
}

class _BadgePickerSheetState extends State<_BadgePickerSheet> {
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final q = _query.trim().toLowerCase();
    final matches = q.isEmpty
        ? widget.available
        : widget.available
            .where((b) =>
                b.participantCode.toLowerCase().contains(q) ||
                b.category.toLowerCase().contains(q))
            .toList();

    return DraggableScrollableSheet(
      expand: false,
      initialChildSize: 0.7,
      minChildSize: 0.4,
      maxChildSize: 0.92,
      builder: (context, controller) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Assign Extra badge to ${widget.request.fullName}',
                style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 8),
              TextField(
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.search),
                  hintText: 'Filter by code or category (e.g. 18SEE-)',
                  isDense: true,
                ),
                onChanged: (v) => setState(() => _query = v),
              ),
              const SizedBox(height: 8),
              Expanded(
                child: ListView.separated(
                  controller: controller,
                  itemCount: matches.length,
                  separatorBuilder: (_, __) => const Divider(height: 1),
                  itemBuilder: (context, index) {
                    final badge = matches[index];
                    return ListTile(
                      title: Text(badge.participantCode, style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: badge.category.isNotEmpty ? Text(badge.category) : null,
                      trailing: const Icon(Icons.chevron_right),
                      onTap: () => Navigator.of(context).pop(badge),
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
