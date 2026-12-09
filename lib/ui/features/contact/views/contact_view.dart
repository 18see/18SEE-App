import 'package:material_ui/material_ui.dart';
import 'package:intl/intl.dart';

import '../../../../domain/records.dart';
import '../../../core/contact_category_icon.dart';
import '../../../core/page_body.dart';
import '../../../core/post_composer.dart';
import '../../../core/post_reader.dart';
import '../view_models/contact_view_model.dart';

class ContactView extends StatefulWidget {
  const ContactView({super.key, required this.viewModel});

  final ContactViewModel viewModel;

  @override
  State<ContactView> createState() => _ContactViewState();
}

class _ContactViewState extends State<ContactView> {
  final _composer = PostComposerController();

  @override
  void initState() {
    super.initState();
    widget.viewModel.load();
  }

  @override
  void dispose() {
    _composer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final format = DateFormat('d MMM, h:mm a');
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final model = widget.viewModel;
        return PageBody(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Text('Contact 18SEE team', style: theme.textTheme.headlineSmall),
              const SizedBox(height: 8),
              Text(
                'Send a short note. The team can reply here.',
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: model.category,
                decoration: const InputDecoration(labelText: 'Category'),
                items: [
                  for (final entry in TeamMessage.categories.entries)
                    DropdownMenuItem(
                      value: entry.key,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            contactCategoryIcon(entry.key),
                            size: 18,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 10),
                          Text(entry.value),
                        ],
                      ),
                    ),
                ],
                onChanged: model.sending ? null : (value) {
                  if (value != null) model.chooseCategory(value);
                },
              ),
              const SizedBox(height: 12),
              PostComposer(
                controller: _composer,
                maxPhotos: 1,
                maxLength: 1000,
                enabled: !model.sending,
              ),
              if (model.error != null)
                Text(model.error!, style: TextStyle(color: theme.colorScheme.error)),
              if (model.notice != null)
                Text(model.notice!, style: TextStyle(color: theme.colorScheme.primary)),
              const SizedBox(height: 8),
              FilledButton(
                onPressed: model.sending
                    ? null
                    : () async {
                        final sent = await model.send(
                          _composer.text.text,
                          photo: _composer.fresh.isEmpty ? null : _composer.fresh.first,
                        );
                        if (sent) _composer.reset();
                      },
                child: Text(model.sending ? 'Sending…' : 'Send'),
              ),
              const SizedBox(height: 24),
              if (model.loading)
                const Center(child: CircularProgressIndicator())
              else
                for (final message in model.messages) ...[
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Icon(
                                contactCategoryIcon(message.category),
                                size: 16,
                                color: theme.colorScheme.primary,
                              ),
                              const SizedBox(width: 6),
                              Expanded(
                                child: Text(message.categoryLabel, style: theme.textTheme.labelLarge),
                              ),
                              Chip(
                                label: Text(message.isResolved ? 'Resolved' : 'Open'),
                                visualDensity: VisualDensity.compact,
                                side: BorderSide.none,
                                backgroundColor: message.isResolved
                                    ? theme.colorScheme.secondaryContainer
                                    : theme.colorScheme.primaryContainer,
                              ),
                            ],
                          ),
                          const SizedBox(height: 4),
                          Text(format.format(message.createdAt), style: theme.textTheme.labelMedium),
                          const SizedBox(height: 8),
                          PostReader(
                            body: message.body,
                            imageUrls: [
                              if (message.imagePath != null && model.photoUrls[message.imagePath] != null)
                                model.photoUrls[message.imagePath]!,
                            ],
                          ),
                          if (message.replies.isNotEmpty) ...[
                            const Divider(height: 24),
                            Text(
                              message.replies.length == 1
                                  ? 'Reply from the team'
                                  : 'Replies from the team (${message.replies.length})',
                              style: theme.textTheme.labelLarge,
                            ),
                            const SizedBox(height: 8),
                            for (final reply in message.replies) ...[
                              Container(
                                width: double.infinity,
                                margin: const EdgeInsets.only(bottom: 8),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: theme.colorScheme.surfaceContainerHighest.withValues(alpha: 0.45),
                                  borderRadius: BorderRadius.circular(10),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      '${reply.authorName} · ${format.format(reply.createdAt)}',
                                      style: theme.textTheme.labelMedium?.copyWith(
                                        fontWeight: FontWeight.w600,
                                        color: theme.colorScheme.primary,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    PostReader(
                                      body: reply.body,
                                      imageUrls: [
                                        if (reply.imagePath != null && model.photoUrls[reply.imagePath] != null)
                                          model.photoUrls[reply.imagePath]!,
                                      ],
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ] else if (message.response != null || message.responseImagePath != null) ...[
                            const Divider(height: 24),
                            Text('Reply from the team', style: theme.textTheme.labelLarge),
                            const SizedBox(height: 4),
                            PostReader(
                              body: message.response ?? '',
                              imageUrls: [
                                if (message.responseImagePath != null &&
                                    model.photoUrls[message.responseImagePath] != null)
                                  model.photoUrls[message.responseImagePath]!,
                              ],
                            ),
                          ],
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
