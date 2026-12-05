import 'package:material_ui/material_ui.dart';

import '../../../../domain/records.dart';
import '../../../core/page_body.dart';
import '../../../core/post_composer.dart';
import '../view_models/admin_announcements_view_model.dart';

class AdminAnnouncementsView extends StatefulWidget {
  const AdminAnnouncementsView({super.key, required this.viewModel});

  final AdminAnnouncementsViewModel viewModel;

  @override
  State<AdminAnnouncementsView> createState() => _AdminAnnouncementsViewState();
}

class _AdminAnnouncementsViewState extends State<AdminAnnouncementsView> {
  final _title = TextEditingController();
  final _composer = PostComposerController();

  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  @override
  void dispose() {
    _title.dispose();
    _composer.dispose();
    super.dispose();
  }

  void _edit(Announcement? item) {
    widget.viewModel.beginEdit(item);
    _title.text = item?.title ?? '';
    _composer.reset(text: item?.body ?? '', existingPaths: item?.imagePaths ?? const []);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final model = widget.viewModel;
        return PageBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Text(
                model.editing == null ? 'Post an announcement' : 'Edit announcement',
                style: theme.textTheme.headlineSmall,
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _title,
                decoration: const InputDecoration(labelText: 'Title'),
              ),
              const SizedBox(height: 12),
              PostComposer(
                controller: _composer,
                maxPhotos: 4,
                maxLength: 4000,
                enabled: !model.saving,
                urlFor: (path) => model.photoUrls[path],
              ),
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                title: const Text('Published'),
                value: model.published,
                onChanged: model.setPublished,
              ),
              if (model.error != null)
                Text(model.error!, style: TextStyle(color: theme.colorScheme.error)),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: model.saving
                    ? null
                    : () async {
                        final previous = model.editing?.imagePaths ?? const <String>[];
                        final saved = await model.save(
                          title: _title.text,
                          body: _composer.text.text,
                          imagePaths: _composer.keptPaths,
                          newPhotos: _composer.fresh,
                          removedPaths: [
                            for (final path in previous)
                              if (!_composer.keptPaths.contains(path)) path,
                          ],
                        );
                        if (saved) {
                          _title.clear();
                          _composer.reset();
                        }
                      },
                child: Text(model.saving ? 'Saving…' : 'Save'),
              ),
              if (model.editing != null)
                TextButton(onPressed: () => _edit(null), child: const Text('Cancel edit')),
              const SizedBox(height: 24),
              if (model.loading)
                const Center(child: CircularProgressIndicator())
              else
                for (final item in model.items) ...[
                  Card(
                    child: ListTile(
                      title: Text(item.title),
                      subtitle: Text(
                        item.imagePaths.isEmpty
                            ? (item.published ? 'Published' : 'Unpublished')
                            : '${item.published ? 'Published' : 'Unpublished'} · ${item.imagePaths.length} photo${item.imagePaths.length == 1 ? '' : 's'}',
                      ),
                      trailing: const Icon(Icons.edit_outlined),
                      onTap: () => _edit(item),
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
