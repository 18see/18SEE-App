import 'package:material_ui/material_ui.dart';

import '../../../../data/conference_repository.dart';
import '../../../../domain/records.dart';
import '../../../core/page_body.dart';

class TechnicalSessionsView extends StatefulWidget {
  const TechnicalSessionsView({
    super.key,
    required this.repository,
    required this.isAdmin,
  });

  final ConferenceRepository repository;
  final bool isAdmin;

  @override
  State<TechnicalSessionsView> createState() => _TechnicalSessionsViewState();
}

class _TechnicalSessionsViewState extends State<TechnicalSessionsView> {
  final _searchController = TextEditingController();
  List<TechnicalSession> _sessions = const [];
  bool _loading = true;
  String? _error;
  String _query = '';
  String _selectedDay = 'All';
  String _selectedVenue = 'All';

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      final list = await widget.repository.technicalSessions(includeMobile: widget.isAdmin);
      if (!mounted) return;
      setState(() {
        _sessions = list;
        _loading = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _error = 'Could not load technical sessions. Pull down to retry.';
        _loading = false;
      });
    }
  }

  List<String> get _venues {
    final set = <String>{};
    for (final s in _sessions) {
      if (s.venue.isNotEmpty) set.add(s.venue);
    }
    final list = set.toList()..sort();
    return ['All', ...list];
  }

  bool _matchesQuery(TechnicalSession s, String q) {
    if (q.isEmpty) return true;
    final hay = '${s.sessionCode} ${s.dayLabel} ${s.venue} ${s.theme} ${s.chair} ${s.timeSlot}'.toLowerCase();
    if (hay.contains(q)) return true;
    return s.papers.any((p) => _paperMatches(p, q));
  }

  bool _paperMatches(TechnicalSessionPaper p, String q) {
    if (q.isEmpty) return true;
    final hay = '${p.paperId} ${p.paperTitle} ${p.authorName} ${p.authorAffiliation}'.toLowerCase();
    return hay.contains(q);
  }

  List<TechnicalSession> get _filtered {
    final q = _query.trim().toLowerCase();
    return [
      for (final s in _sessions)
        if ((_selectedDay == 'All' || s.dayLabel.toLowerCase().contains(_selectedDay.toLowerCase())) &&
            (_selectedVenue == 'All' || s.venue == _selectedVenue) &&
            _matchesQuery(s, q))
          s,
    ];
  }

  Future<void> _editSession(TechnicalSession session) async {
    final venueCtrl = TextEditingController(text: session.venue);
    final timeCtrl = TextEditingController(text: session.timeSlot);
    final themeCtrl = TextEditingController(text: session.theme);
    final chairCtrl = TextEditingController(text: session.chair);

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text('Edit ${session.sessionCode}', style: Theme.of(ctx).textTheme.titleLarge),
              const SizedBox(height: 12),
              TextField(controller: venueCtrl, decoration: const InputDecoration(labelText: 'Venue')),
              const SizedBox(height: 10),
              TextField(controller: timeCtrl, decoration: const InputDecoration(labelText: 'Time slot')),
              const SizedBox(height: 10),
              TextField(controller: themeCtrl, decoration: const InputDecoration(labelText: 'Session Name / Theme')),
              const SizedBox(height: 10),
              TextField(controller: chairCtrl, decoration: const InputDecoration(labelText: 'Session Chair')),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: () async {
                  await widget.repository.updateTechnicalSession(
                    id: session.id,
                    venue: venueCtrl.text,
                    timeSlot: timeCtrl.text,
                    theme: themeCtrl.text,
                    chair: chairCtrl.text,
                  );
                  if (ctx.mounted) Navigator.pop(ctx, true);
                },
                child: const Text('Save changes'),
              ),
            ],
          ),
        ),
      ),
    );
    venueCtrl.dispose();
    timeCtrl.dispose();
    themeCtrl.dispose();
    chairCtrl.dispose();
    if (saved == true) await _load();
  }

  Future<void> _editPaper(TechnicalSession session, {TechnicalSessionPaper? paper}) async {
    final slCtrl = TextEditingController(text: '${paper?.slNo ?? (session.papers.length + 1)}');
    final idCtrl = TextEditingController(text: paper?.paperId ?? '');
    final titleCtrl = TextEditingController(text: paper?.paperTitle ?? '');
    final authorCtrl = TextEditingController(text: paper?.authorName ?? '');
    final affilCtrl = TextEditingController(text: paper?.authorAffiliation ?? '');

    final saved = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => Padding(
        padding: EdgeInsets.fromLTRB(20, 20, 20, MediaQuery.of(ctx).viewInsets.bottom + 24),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                paper == null ? 'Add paper to ${session.sessionCode}' : 'Edit Paper ${paper.paperId}',
                style: Theme.of(ctx).textTheme.titleLarge,
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  SizedBox(
                    width: 80,
                    child: TextField(
                      controller: slCtrl,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(labelText: 'Sl. No.'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextField(
                      controller: idCtrl,
                      decoration: const InputDecoration(labelText: 'Paper ID'),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              TextField(
                controller: titleCtrl,
                maxLines: 2,
                decoration: const InputDecoration(labelText: 'Paper Title'),
              ),
              const SizedBox(height: 10),
              TextField(controller: authorCtrl, decoration: const InputDecoration(labelText: 'Presenting Author')),
              const SizedBox(height: 10),
              TextField(controller: affilCtrl, decoration: const InputDecoration(labelText: 'Affiliation')),
              const SizedBox(height: 16),
              Row(
                children: [
                  if (paper != null)
                    OutlinedButton(
                      onPressed: () async {
                        await widget.repository.deleteTechnicalSessionPaper(paper.id);
                        if (ctx.mounted) Navigator.pop(ctx, true);
                      },
                      child: const Text('Delete'),
                    ),
                  const Spacer(),
                  FilledButton(
                    onPressed: () async {
                      await widget.repository.upsertTechnicalSessionPaper(
                        id: paper?.id,
                        sessionId: session.id,
                        slNo: int.tryParse(slCtrl.text.trim()) ?? 1,
                        paperId: idCtrl.text,
                        paperTitle: titleCtrl.text,
                        authorName: authorCtrl.text,
                        authorAffiliation: affilCtrl.text,
                      );
                      if (ctx.mounted) Navigator.pop(ctx, true);
                    },
                    child: const Text('Save paper'),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
    slCtrl.dispose();
    idCtrl.dispose();
    titleCtrl.dispose();
    authorCtrl.dispose();
    affilCtrl.dispose();
    if (saved == true) await _load();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final filtered = _filtered;
    final q = _query.trim().toLowerCase();
    final totalPapers = filtered.fold<int>(0, (sum, s) => sum + s.papers.length);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Technical Sessions (TS-1 to TS-35)'),
      ),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _error != null
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(_error!, textAlign: TextAlign.center),
                        const SizedBox(height: 12),
                        FilledButton(onPressed: _load, child: const Text('Retry')),
                      ],
                    ),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _load,
                  child: PageBody(
                    maxWidth: 920,
                    child: ListView(
                      padding: const EdgeInsets.fromLTRB(16, 12, 16, 32),
                      children: [
                        TextField(
                          controller: _searchController,
                          onChanged: (value) => setState(() => _query = value),
                          decoration: InputDecoration(
                            prefixIcon: const Icon(Icons.search),
                            hintText: 'Search Paper ID, author, title, TS code, or venue…',
                            suffixIcon: _query.isEmpty
                                ? null
                                : IconButton(
                                    icon: const Icon(Icons.clear),
                                    onPressed: () {
                                      _searchController.clear();
                                      setState(() => _query = '');
                                    },
                                  ),
                          ),
                        ),
                        const SizedBox(height: 10),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          crossAxisAlignment: WrapCrossAlignment.center,
                          children: [
                            for (final day in const ['All', 'Day - 1', 'Day - 2', 'Day - 3'])
                              ChoiceChip(
                                label: Text(day.replaceAll(' - ', ' ')),
                                selected: _selectedDay == day,
                                onSelected: (_) => setState(() => _selectedDay = day),
                              ),
                            DropdownButton<String>(
                              value: _venues.contains(_selectedVenue) ? _selectedVenue : 'All',
                              underline: const SizedBox.shrink(),
                              items: [
                                for (final v in _venues)
                                  DropdownMenuItem(value: v, child: Text(v == 'All' ? 'All venues' : v)),
                              ],
                              onChanged: (v) {
                                if (v != null) setState(() => _selectedVenue = v);
                              },
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Showing ${filtered.length} sessions · $totalPapers papers',
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                        const SizedBox(height: 12),
                        if (filtered.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 32),
                            child: Text('No matching sessions or papers found.', textAlign: TextAlign.center),
                          )
                        else
                          for (final s in filtered) ...[
                            Card(
                              clipBehavior: Clip.antiAlias,
                              child: ExpansionTile(
                                key: PageStorageKey('${s.id}-${q.isNotEmpty}'),
                                initiallyExpanded: q.isNotEmpty,
                                tilePadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
                                childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                                title: Wrap(
                                  spacing: 8,
                                  runSpacing: 4,
                                  crossAxisAlignment: WrapCrossAlignment.center,
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                                      decoration: BoxDecoration(
                                        color: theme.colorScheme.primaryContainer,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        s.sessionCode,
                                        style: theme.textTheme.labelMedium?.copyWith(
                                          color: theme.colorScheme.onPrimaryContainer,
                                          fontWeight: FontWeight.w700,
                                        ),
                                      ),
                                    ),
                                    Text(
                                      '${s.dayLabel} · ${s.timeSlot}',
                                      style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                                    ),
                                  ],
                                ),
                                subtitle: Padding(
                                  padding: const EdgeInsets.only(top: 4),
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: [
                                      if (s.theme.isNotEmpty)
                                        Text(
                                          s.theme,
                                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w500),
                                        ),
                                      Text(
                                        'Venue: ${s.venue.isEmpty ? "TBA" : s.venue}  ·  ${s.papers.length} papers',
                                        style: theme.textTheme.bodySmall?.copyWith(
                                          color: theme.colorScheme.onSurfaceVariant,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                                trailing: widget.isAdmin
                                    ? IconButton(
                                        tooltip: 'Edit session',
                                        icon: const Icon(Icons.edit_outlined),
                                        onPressed: () => _editSession(s),
                                      )
                                    : null,
                                children: [
                                  const Divider(height: 1),
                                  for (final p in s.papers)
                                    if (q.isEmpty || _paperMatches(p, q) || '${s.sessionCode} ${s.venue} ${s.theme}'.toLowerCase().contains(q))
                                      ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        dense: true,
                                        leading: CircleAvatar(
                                          radius: 14,
                                          child: Text('${p.slNo}', style: const TextStyle(fontSize: 12)),
                                        ),
                                        title: Text(
                                          p.paperTitle,
                                          style: theme.textTheme.bodyMedium?.copyWith(fontWeight: FontWeight.w600),
                                        ),
                                        subtitle: Padding(
                                          padding: const EdgeInsets.only(top: 2),
                                          child: Text(
                                            'Paper ID: ${p.paperId}  ·  ${p.authorName}'
                                            '${p.authorAffiliation.isNotEmpty ? " (${p.authorAffiliation})" : ""}',
                                          ),
                                        ),
                                        trailing: widget.isAdmin
                                            ? IconButton(
                                                tooltip: 'Edit paper',
                                                icon: const Icon(Icons.edit_note_outlined),
                                                onPressed: () => _editPaper(s, paper: p),
                                              )
                                            : null,
                                      ),
                                  if (widget.isAdmin)
                                    Align(
                                      alignment: Alignment.centerLeft,
                                      child: TextButton.icon(
                                        onPressed: () => _editPaper(s),
                                        icon: const Icon(Icons.add),
                                        label: const Text('Add paper'),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 10),
                          ],
                      ],
                    ),
                  ),
                ),
    );
  }
}
