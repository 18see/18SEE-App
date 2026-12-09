import 'package:material_ui/material_ui.dart';

import '../../../../domain/programme.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../core/page_body.dart';
import '../view_models/programme_view_model.dart';

class ProgrammeView extends StatefulWidget {
  const ProgrammeView({super.key, required this.viewModel, this.canStar = true});

  final ProgrammeViewModel viewModel;
  final bool canStar;

  @override
  State<ProgrammeView> createState() => _ProgrammeViewState();
}

class _ProgrammeViewState extends State<ProgrammeView> {
  final Set<String> _expandedGroups = {};

  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  String _groupKey(ProgrammeGroup group) =>
      '${group.dayKey}|${group.startsAt.millisecondsSinceEpoch}|${group.title}';

  void _toggleGroup(String key) {
    setState(() {
      if (!_expandedGroups.remove(key)) {
        _expandedGroups.add(key);
      }
    });
  }

  void _openDetails(BuildContext context, ProgrammeSession session) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      useSafeArea: true,
      builder: (_) => _SessionDetailSheet(
        session: session,
        model: widget.viewModel,
        canStar: widget.canStar,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final model = widget.viewModel;
        if (model.loading) return const Center(child: CircularProgressIndicator());
        if (model.error != null && model.sessions.isEmpty) {
          return Center(child: Text(l10n.couldNotLoad));
        }
        final visible = model.visible;
        final groups = model.myDayOnly
            ? [for (final s in visible) ProgrammeGroup(sessions: [s])]
            : groupProgrammeSessions(visible);
        return RefreshIndicator(
          onRefresh: model.load,
          child: PageBody(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                Text(l10n.shellProgramme, style: Theme.of(context).textTheme.headlineSmall),
                const SizedBox(height: 12),
                SegmentedButton<bool>(
                  segments: [
                    ButtonSegment(value: false, label: Text(l10n.allSessions)),
                    ButtonSegment(value: true, label: Text(l10n.myDay)),
                  ],
                  selected: {model.myDayOnly},
                  onSelectionChanged: (value) => model.showMyDay(value.first),
                ),
                if (model.days.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  _DayFilters(
                    days: model.days,
                    selected: model.dayKey,
                    allLabel: l10n.allSessions,
                    onSelected: model.chooseDay,
                  ),
                ],
                const SizedBox(height: 12),
                if (groups.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      model.myDayOnly ? l10n.noStarred : l10n.noSessions,
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  for (final group in groups) ...[
                    if (group.isGroup)
                      _SessionGroupCard(
                        group: group,
                        phase: sessionPhase(group.startsAt, group.endsAt, model.now),
                        expanded: _expandedGroups.contains(_groupKey(group)),
                        starredIds: model.starred,
                        canStar: widget.canStar,
                        onToggleExpand: () => _toggleGroup(_groupKey(group)),
                        onStar: model.toggleStar,
                        onTapSession: (session) => _openDetails(context, session),
                      )
                    else
                      _SessionCard(
                        session: group.primary,
                        phase: sessionPhase(group.primary.startsAt, group.primary.endsAt, model.now),
                        starred: model.starred.contains(group.primary.id),
                        canStar: widget.canStar,
                        onStar: () => model.toggleStar(group.primary.id),
                        onTap: () => _openDetails(context, group.primary),
                      ),
                    const SizedBox(height: 10),
                  ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _DayFilters extends StatelessWidget {
  const _DayFilters({
    required this.days,
    required this.selected,
    required this.allLabel,
    required this.onSelected,
  });

  final List<String> days;
  final String? selected;
  final String allLabel;
  final ValueChanged<String?> onSelected;

  @override
  Widget build(BuildContext context) {
    final choices = <(String?, String)>[
      (null, allLabel),
      for (final day in days) (day, kolkataDayLabel(day)),
    ];
    return Row(
      children: [
        for (var index = 0; index < choices.length; index++) ...[
          if (index > 0) const SizedBox(width: 8),
          Expanded(
            child: _DayFilter(
              key: Key(choices[index].$1 == null ? 'day-all' : 'day-${choices[index].$1}'),
              label: choices[index].$2,
              selected: selected == choices[index].$1,
              onTap: () => onSelected(choices[index].$1),
            ),
          ),
        ],
      ],
    );
  }
}

class _DayFilter extends StatelessWidget {
  const _DayFilter({super.key, required this.label, required this.selected, required this.onTap});

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: selected ? scheme.secondaryContainer : scheme.surface,
      shape: StadiumBorder(side: BorderSide(color: selected ? scheme.secondaryContainer : scheme.outline)),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        customBorder: const StadiumBorder(),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
          child: Text(
            label,
            textAlign: TextAlign.center,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: Theme.of(context).textTheme.labelLarge?.copyWith(
              color: selected ? scheme.onSecondaryContainer : scheme.onSurface,
            ),
          ),
        ),
      ),
    );
  }
}

class _SessionCard extends StatelessWidget {
  const _SessionCard({
    required this.session,
    required this.phase,
    required this.starred,
    required this.canStar,
    required this.onStar,
    required this.onTap,
  });

  final ProgrammeSession session;
  final SessionPhase phase;
  final bool starred;
  final bool canStar;
  final VoidCallback onStar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final parts = splitSessionCode(session.title);
    final phaseLabel = _phaseText(l10n, phase);

    return Card(
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 8, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Expanded(
                    child: Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: [
                        Text(
                          kolkataTimeRange(session.startsAt, session.endsAt),
                          style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                        if (parts.code != null) _CodePill(label: parts.code!),
                      ],
                    ),
                  ),
                  const SizedBox(width: 6),
                  _PhaseBadge(label: phaseLabel, phase: phase),
                  if (canStar)
                    IconButton(
                      key: Key('star-${session.id}'),
                      tooltip: starred ? l10n.unstarSession : l10n.starSession,
                      onPressed: onStar,
                      visualDensity: VisualDensity.compact,
                      color: starred ? scheme.primary : scheme.onSurfaceVariant,
                      icon: Icon(starred ? Icons.star : Icons.star_border),
                    ),
                ],
              ),
              const SizedBox(height: 4),
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: Text(
                  parts.title,
                  style: theme.textTheme.titleMedium,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              if (session.room.isNotEmpty || session.description.isNotEmpty) ...[
                const SizedBox(height: 6),
                Padding(
                  padding: const EdgeInsets.only(right: 8),
                  child: Row(
                    children: [
                      if (session.room.isNotEmpty) ...[
                        Icon(Icons.place_outlined, size: 15, color: scheme.onSurfaceVariant),
                        const SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            session.room,
                            style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ] else
                        const Spacer(),
                      if (session.description.isNotEmpty)
                        Icon(Icons.chevron_right, size: 18, color: scheme.onSurfaceVariant),
                    ],
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}

class _SessionGroupCard extends StatelessWidget {
  const _SessionGroupCard({
    required this.group,
    required this.phase,
    required this.expanded,
    required this.starredIds,
    required this.canStar,
    required this.onToggleExpand,
    required this.onStar,
    required this.onTapSession,
  });

  final ProgrammeGroup group;
  final SessionPhase phase;
  final bool expanded;
  final Set<String> starredIds;
  final bool canStar;
  final VoidCallback onToggleExpand;
  final ValueChanged<String> onStar;
  final ValueChanged<ProgrammeSession> onTapSession;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final phaseLabel = _phaseText(l10n, phase);
    final starredCount = group.sessions.where((s) => starredIds.contains(s.id)).length;
    final showRowRoom = group.distinctRooms.length > 1;

    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          InkWell(
            key: Key('group-${group.primary.id}'),
            onTap: onToggleExpand,
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          kolkataTimeRange(group.startsAt, group.endsAt),
                          style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant),
                        ),
                      ),
                      const SizedBox(width: 8),
                      _PhaseBadge(label: phaseLabel, phase: phase),
                      const SizedBox(width: 4),
                      Icon(
                        expanded ? Icons.expand_less : Icons.expand_more,
                        color: scheme.onSurfaceVariant,
                      ),
                    ],
                  ),
                  const SizedBox(height: 4),
                  Text(group.title, style: theme.textTheme.titleMedium),
                  const SizedBox(height: 6),
                  Wrap(
                    spacing: 8,
                    runSpacing: 4,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      _MetaPill(label: '${group.sessions.length} sessions'),
                      if (starredCount > 0)
                        _MetaPill(
                          label: '$starredCount starred',
                          icon: Icons.star,
                          highlighted: true,
                        ),
                      if (group.roomSummary.isNotEmpty)
                        Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(Icons.place_outlined, size: 15, color: scheme.onSurfaceVariant),
                            const SizedBox(width: 3),
                            Flexible(
                              child: Text(
                                group.roomSummary,
                                style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),
                          ],
                        ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          if (expanded) ...[
            Divider(height: 1, color: scheme.outlineVariant),
            for (var i = 0; i < group.sessions.length; i++) ...[
              if (i > 0) Divider(height: 1, indent: 16, endIndent: 16, color: scheme.outlineVariant),
              _SubSessionRow(
                session: group.sessions[i],
                starred: starredIds.contains(group.sessions[i].id),
                canStar: canStar,
                showRoom: showRowRoom,
                onStar: () => onStar(group.sessions[i].id),
                onTap: () => onTapSession(group.sessions[i]),
              ),
            ],
          ],
        ],
      ),
    );
  }
}

class _SubSessionRow extends StatelessWidget {
  const _SubSessionRow({
    required this.session,
    required this.starred,
    required this.canStar,
    required this.showRoom,
    required this.onStar,
    required this.onTap,
  });

  final ProgrammeSession session;
  final bool starred;
  final bool canStar;
  final bool showRoom;
  final VoidCallback onStar;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final parts = splitSessionCode(session.title);

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 10, 8, 10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (parts.code != null) ...[
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: _CodePill(label: parts.code!),
              ),
              const SizedBox(width: 10),
            ],
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    parts.title,
                    style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (showRoom && session.room.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      session.room,
                      style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (canStar)
              IconButton(
                key: Key('star-${session.id}'),
                tooltip: starred ? l10n.unstarSession : l10n.starSession,
                onPressed: onStar,
                visualDensity: VisualDensity.compact,
                color: starred ? scheme.primary : scheme.onSurfaceVariant,
                icon: Icon(starred ? Icons.star : Icons.star_border),
              ),
          ],
        ),
      ),
    );
  }
}

class _SessionDetailSheet extends StatelessWidget {
  const _SessionDetailSheet({
    required this.session,
    required this.model,
    required this.canStar,
  });

  final ProgrammeSession session;
  final ProgrammeViewModel model;
  final bool canStar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final parts = splitSessionCode(session.title);
    final phase = sessionPhase(session.startsAt, session.endsAt, model.now);
    final descriptionItems = _splitRoomBreakdown(session.description);

    return ListenableBuilder(
      listenable: model,
      builder: (context, _) {
        final starred = model.starred.contains(session.id);
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 6,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  if (parts.code != null) _CodePill(label: parts.code!),
                  if (session.track.isNotEmpty) _MetaPill(label: session.track),
                  _PhaseBadge(label: _phaseText(l10n, phase), phase: phase),
                ],
              ),
              const SizedBox(height: 12),
              Text(parts.title, style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              Row(
                children: [
                  Icon(Icons.schedule, size: 18, color: scheme.onSurfaceVariant),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      '${kolkataDayLabel(session.dayKey)} · ${kolkataTimeRange(session.startsAt, session.endsAt)}',
                      style: theme.textTheme.bodyMedium,
                    ),
                  ),
                ],
              ),
              if (session.room.isNotEmpty) ...[
                const SizedBox(height: 8),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.place_outlined, size: 18, color: scheme.onSurfaceVariant),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        session.room,
                        style: theme.textTheme.bodyMedium,
                      ),
                    ),
                  ],
                ),
              ],
              if (session.description.isNotEmpty) ...[
                const SizedBox(height: 16),
                Divider(height: 1, color: scheme.outlineVariant),
                const SizedBox(height: 12),
                if (descriptionItems != null) ...[
                  Text('Parallel rooms', style: theme.textTheme.labelLarge?.copyWith(color: scheme.onSurfaceVariant)),
                  const SizedBox(height: 8),
                  for (final item in descriptionItems)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 6),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('•  ', style: theme.textTheme.bodyMedium?.copyWith(color: scheme.primary)),
                          Expanded(child: Text(item, style: theme.textTheme.bodyMedium)),
                        ],
                      ),
                    ),
                ] else
                  Text(session.description, style: theme.textTheme.bodyLarge),
              ],
              if (canStar) ...[
                const SizedBox(height: 20),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.tonalIcon(
                    onPressed: () => model.toggleStar(session.id),
                    icon: Icon(starred ? Icons.star : Icons.star_border),
                    label: Text(starred ? l10n.unstarSession : l10n.starSession),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  List<String>? _splitRoomBreakdown(String text) {
    if (!text.contains(' · ') || !text.contains(' – ')) return null;
    final parts = text.split(' · ').map((s) => s.trim()).where((s) => s.isNotEmpty).toList();
    return parts.length >= 2 ? parts : null;
  }
}

class _CodePill extends StatelessWidget {
  const _CodePill({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
      decoration: BoxDecoration(
        color: scheme.primaryContainer,
        borderRadius: BorderRadius.circular(6),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: scheme.onPrimaryContainer,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }
}

class _MetaPill extends StatelessWidget {
  const _MetaPill({required this.label, this.icon, this.highlighted = false});

  final String label;
  final IconData? icon;
  final bool highlighted;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final bg = highlighted ? scheme.primaryContainer : scheme.surfaceContainerHighest;
    final fg = highlighted ? scheme.onPrimaryContainer : scheme.onSurfaceVariant;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (icon != null) ...[
            Icon(icon, size: 13, color: fg),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: Theme.of(context).textTheme.labelSmall?.copyWith(color: fg, fontWeight: FontWeight.w600),
          ),
        ],
      ),
    );
  }
}

String _phaseText(AppLocalizations l10n, SessionPhase phase) {
  return switch (phase) {
    SessionPhase.upcoming => l10n.upcoming,
    SessionPhase.live => l10n.live,
    SessionPhase.done => l10n.done,
  };
}

class _PhaseBadge extends StatelessWidget {
  const _PhaseBadge({required this.label, required this.phase});

  final String label;
  final SessionPhase phase;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final background = switch (phase) {
      SessionPhase.live => scheme.primary,
      SessionPhase.upcoming => scheme.secondaryContainer,
      SessionPhase.done => scheme.surfaceContainerHighest,
    };
    final foreground = switch (phase) {
      SessionPhase.live => scheme.onPrimary,
      SessionPhase.upcoming => scheme.onSecondaryContainer,
      SessionPhase.done => scheme.onSurfaceVariant,
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(999),
      ),
      child: Text(
        label,
        style: Theme.of(context).textTheme.labelSmall?.copyWith(
          color: foreground,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
