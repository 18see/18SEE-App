import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../data/conference_repository.dart';
import '../../../core/campus_map_card.dart';
import '../../../core/page_body.dart';
import '../../../core/post_reader.dart';
import '../view_models/announcements_view_model.dart';
import 'technical_sessions_view.dart';

class AnnouncementsView extends StatefulWidget {
  const AnnouncementsView({
    super.key,
    required this.viewModel,
    this.repository,
    this.isAdmin = false,
  });

  final AnnouncementsViewModel viewModel;
  final ConferenceRepository? repository;
  final bool isAdmin;

  @override
  State<AnnouncementsView> createState() => _AnnouncementsViewState();
}

class _AnnouncementsViewState extends State<AnnouncementsView> {
  @override
  void initState() {
    super.initState();
    widget.viewModel.listen();
    widget.viewModel.load();
  }

  @override
  Widget build(BuildContext context) {
    final format = DateFormat('d MMM, h:mm a');
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final model = widget.viewModel;
        if (model.loading) return const Center(child: CircularProgressIndicator());
        if (model.error != null) {
          return Center(child: Text(model.error!));
        }
        return RefreshIndicator(
          onRefresh: model.load,
          child: PageBody(
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                const CampusMapCard(pinnedLabel: true),
                if (widget.repository != null) ...[
                  const SizedBox(height: 12),
                  _TechnicalSessionsCard(
                    repository: widget.repository!,
                    isAdmin: widget.isAdmin,
                  ),
                ],
                const SizedBox(height: 12),
                if (model.items.isEmpty)
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Text('No announcements yet.', textAlign: TextAlign.center),
                  )
                else
                  for (final item in model.items) ...[
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: PostReader(
                          title: item.title,
                          meta: format.format(item.createdAt),
                          body: item.body,
                          imageUrls: [
                            for (final path in item.imagePaths)
                              if (model.photoUrls[path] != null) model.photoUrls[path]!,
                          ],
                        ),
                      ),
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

class _TechnicalSessionsCard extends StatelessWidget {
  const _TechnicalSessionsCard({
    required this.repository,
    required this.isAdmin,
  });

  final ConferenceRepository repository;
  final bool isAdmin;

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
                Icon(Icons.push_pin_outlined, size: 16, color: theme.colorScheme.primary),
                const SizedBox(width: 6),
                Text(
                  'Pinned',
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: theme.colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              'Technical Session Schedule (TS-1 to TS-35)',
              style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 4),
            Text(
              '35 sessions · Day 1–3 · Search by Paper ID, Author, Venue, or Session Code.',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            FilledButton.icon(
              onPressed: () {
                Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => TechnicalSessionsView(
                      repository: repository,
                      isAdmin: isAdmin,
                    ),
                  ),
                );
              },
              icon: const Icon(Icons.search),
              label: Text(isAdmin ? 'Browse, Search & Edit Sessions' : 'Browse & Search Sessions'),
            ),
          ],
        ),
      ),
    );
  }
}
