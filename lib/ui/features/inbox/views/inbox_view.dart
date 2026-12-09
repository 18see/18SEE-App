import 'package:material_ui/material_ui.dart';

import '../../../../domain/records.dart';
import '../../../core/contact_category_icon.dart';
import '../../../core/page_body.dart';
import '../../../core/post_composer.dart';
import '../../../core/post_reader.dart';
import '../view_models/inbox_view_model.dart';

class InboxView extends StatefulWidget {
  const InboxView({super.key, required this.viewModel});

  final InboxViewModel viewModel;

  @override
  State<InboxView> createState() => _InboxViewState();
}

class _InboxViewState extends State<InboxView> {
  final _replies = <String, PostComposerController>{};

  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  @override
  void dispose() {
    for (final controller in _replies.values) {
      controller.dispose();
    }
    super.dispose();
  }

  PostComposerController _controller(TeamMessage message) {
    return _replies.putIfAbsent(
      message.id,
      () => PostComposerController(
        text: message.response ?? '',
        existingPaths: [if (message.responseImagePath != null) message.responseImagePath!],
      ),
    );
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
              Text('Messages', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 12),
              DropdownButtonFormField<String>(
                initialValue: model.category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  const DropdownMenuItem(value: 'all', child: Text('All')),
                  for (final entry in TeamMessage.categories.entries)
                    DropdownMenuItem(value: entry.key, child: Text(entry.value)),
                ],
                onChanged: (value) {
                  if (value != null) model.filter(value);
                },
              ),
              if (model.error != null) ...[
                const SizedBox(height: 12),
                Text(model.error!, style: TextStyle(color: theme.colorScheme.error)),
              ],
              const SizedBox(height: 16),
              if (model.loading)
                const Center(child: CircularProgressIndicator())
              else if (model.visible.isEmpty)
                const Text('No messages in this category.')
              else
                for (final message in model.visible) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${message.participantName} · ${message.participantCode}',
                            style: theme.textTheme.titleSmall,
                          ),
                          Row(
                            children: [
                              Icon(
                                contactCategoryIcon(message.category),
                                size: 15,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Text(message.categoryLabel, style: theme.textTheme.labelMedium),
                            ],
                          ),
                          const SizedBox(height: 8),
                          PostReader(
                            body: message.body,
                            imageUrls: [
                              if (message.imagePath != null && model.photoUrls[message.imagePath] != null)
                                model.photoUrls[message.imagePath]!,
                            ],
                          ),
                          const SizedBox(height: 12),
                          PostComposer(
                            controller: _controller(message),
                            label: 'Reply',
                            maxPhotos: 1,
                            maxLength: 4000,
                            enabled: !model.saving,
                            urlFor: (path) => model.photoUrls[path],
                          ),
                          const SizedBox(height: 8),
                          FilledButton(
                            onPressed: model.saving
                                ? null
                                : () async {
                                    final draft = _controller(message);
                                    final kept = draft.fresh.isEmpty && draft.keptPaths.isNotEmpty
                                        ? draft.keptPaths.first
                                        : null;
                                    final saved = await model.reply(
                                      message,
                                      draft.text.text,
                                      photo: draft.fresh.isEmpty ? null : draft.fresh.first,
                                      keptPhotoPath: kept,
                                      removedPhotoPath: message.responseImagePath != null && kept == null
                                          ? message.responseImagePath
                                          : null,
                                    );
                                    if (!saved) return;
                                    TeamMessage? updated;
                                    for (final item in model.messages) {
                                      if (item.id == message.id) updated = item;
                                    }
                                    if (updated == null) return;
                                    draft.reset(
                                      text: updated.response ?? '',
                                      existingPaths: [
                                        if (updated.responseImagePath != null) updated.responseImagePath!,
                                      ],
                                    );
                                  },
                            child: const Text('Save reply'),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                ],
            ],
          ),
        );
      },
    );
  }
}
