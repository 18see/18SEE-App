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
  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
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
                if (model.visible.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Text(
                      model.myDayOnly ? l10n.noStarred : l10n.noSessions,
                      textAlign: TextAlign.center,
                    ),
                  )
                else
                  for (final session in model.visible) ...[
                    _SessionCard(
                      session: session,
                      phase: sessionPhase(session.startsAt, session.endsAt, model.now),
                      starred: model.starred.contains(session.id),
                      canStar: widget.canStar,
                      onStar: () => model.toggleStar(session.id),
                    ),
                    const SizedBox(height: 12),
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
  });

  final ProgrammeSession session;
  final SessionPhase phase;
  final bool starred;
  final bool canStar;
  final VoidCallback onStar;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final theme = Theme.of(context);
    final phaseLabel = switch (phase) {
      SessionPhase.upcoming => l10n.upcoming,
      SessionPhase.live => l10n.live,
      SessionPhase.done => l10n.done,
    };
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(child: Text(session.title, style: theme.textTheme.titleMedium)),
                const SizedBox(width: 8),
                _PhaseBadge(label: phaseLabel, phase: phase),
                if (canStar)
                  IconButton(
                    key: Key('star-${session.id}'),
                    tooltip: starred ? l10n.unstarSession : l10n.starSession,
                    onPressed: onStar,
                    visualDensity: VisualDensity.compact,
                    color: starred ? theme.colorScheme.primary : theme.colorScheme.onSurfaceVariant,
                    icon: Icon(starred ? Icons.star : Icons.star_border),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(kolkataTimeRange(session.startsAt, session.endsAt)),
            if (session.room.isNotEmpty)
              Text('${l10n.roomLabel}: ${session.room}', style: theme.textTheme.bodyMedium),
            if (session.description.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(
                session.description,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
            ],
            if (session.track.isNotEmpty) ...[
              const SizedBox(height: 4),
              Text(session.track, style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
            ],
          ],
        ),
      ),
    );
  }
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
    return Chip(
      label: Text(label),
      backgroundColor: background,
      labelStyle: TextStyle(color: foreground),
      visualDensity: VisualDensity.compact,
      side: BorderSide.none,
    );
  }
}
