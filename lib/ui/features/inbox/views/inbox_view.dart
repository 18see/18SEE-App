import 'package:intl/intl.dart';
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
  final _expandedComposers = <String>{};
  static final _timeFormat = DateFormat('d MMM, h:mm a');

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

  PostComposerController _controller(String messageId) {
    return _replies.putIfAbsent(messageId, () => PostComposerController());
  }

  Future<void> _toggleResolved(BuildContext context, TeamMessage message, {required bool resolved}) async {
    final ok = await widget.viewModel.setResolved(message, resolved: resolved);
    if (!ok || !context.mounted) return;
    if (resolved) {
      _expandedComposers.remove(message.id);
    }
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text(
            resolved
                ? 'Marked ${message.participantName}\'s issue as resolved.'
                : 'Reopened ${message.participantName}\'s issue.',
          ),
          action: SnackBarAction(
            label: 'Undo',
            onPressed: () {
              widget.viewModel.setResolved(message, resolved: !resolved);
            },
          ),
        ),
      );
  }

  Future<void> _submitReply(
    BuildContext context,
    TeamMessage message, {
    required bool resolveAfter,
  }) async {
    final draft = _controller(message.id);
    final saved = await widget.viewModel.addReply(
      message,
      draft.text.text,
      photo: draft.fresh.isEmpty ? null : draft.fresh.first,
      resolveAfter: resolveAfter,
    );
    if (!saved) return;
    draft.reset();
    setState(() {
      _expandedComposers.remove(message.id);
    });
    if (resolveAfter && context.mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(
            content: Text('Reply sent and ${message.participantName}\'s issue resolved.'),
            action: SnackBarAction(
              label: 'Undo',
              onPressed: () {
                widget.viewModel.setResolved(message, resolved: false);
              },
            ),
          ),
        );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return ListenableBuilder(
      listenable: widget.viewModel,
      builder: (context, _) {
        final model = widget.viewModel;
        return PageBody(
          child: RefreshIndicator(
            onRefresh: model.load,
            child: ListView(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text('Messages', style: theme.textTheme.headlineSmall),
                    ),
                    IconButton(
                      tooltip: 'Refresh',
                      onPressed: model.loading ? null : model.load,
                      icon: const Icon(Icons.refresh),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                SegmentedButton<InboxStatusFilter>(
                  segments: [
                    ButtonSegment(
                      value: InboxStatusFilter.open,
                      icon: const Icon(Icons.mark_chat_unread_outlined, size: 18),
                      label: Text('Open (${model.openCount})'),
                    ),
                    ButtonSegment(
                      value: InboxStatusFilter.resolved,
                      icon: const Icon(Icons.check_circle_outline, size: 18),
                      label: Text('Resolved (${model.resolvedCount})'),
                    ),
                  ],
                  selected: {model.statusFilter},
                  onSelectionChanged: (selection) => model.setStatusFilter(selection.first),
                ),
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
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 32),
                    child: Center(
                      child: Text(
                        model.statusFilter == InboxStatusFilter.open
                            ? 'All caught up — no open issues in this category.'
                            : 'No resolved issues in this category.',
                        style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                      ),
                    ),
                  )
                else
                  for (final message in model.visible) ...[
                    _IssueCard(
                      message: message,
                      photoUrls: model.photoUrls,
                      saving: model.saving,
                      composerOpen: _expandedComposers.contains(message.id),
                      controller: _controller(message.id),
                      timeFormat: _timeFormat,
                      onToggleComposer: () {
                        setState(() {
                          if (!_expandedComposers.remove(message.id)) {
                            _expandedComposers.add(message.id);
                          }
                        });
                      },
                      onResolveToggle: () => _toggleResolved(
                        context,
                        message,
                        resolved: !message.isResolved,
                      ),
                      onSendReply: (resolveAfter) => _submitReply(
                        context,
                        message,
                        resolveAfter: resolveAfter,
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

class _IssueCard extends StatelessWidget {
  const _IssueCard({
    required this.message,
    required this.photoUrls,
    required this.saving,
    required this.composerOpen,
    required this.controller,
    required this.timeFormat,
    required this.onToggleComposer,
    required this.onResolveToggle,
    required this.onSendReply,
  });

  final TeamMessage message;
  final Map<String, String> photoUrls;
  final bool saving;
  final bool composerOpen;
  final PostComposerController controller;
  final DateFormat timeFormat;
  final VoidCallback onToggleComposer;
  final VoidCallback onResolveToggle;
  final void Function(bool resolveAfter) onSendReply;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final replies = message.replies;
    final hasLegacyReply =
        replies.isEmpty && (message.response != null || message.responseImagePath != null);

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
                        '${message.participantName} · ${message.participantCode}',
                        style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w600),
                      ),
                      const SizedBox(height: 2),
                      Row(
                        children: [
                          Icon(
                            contactCategoryIcon(message.category),
                            size: 15,
                            color: theme.colorScheme.primary,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            '${message.categoryLabel} · ${timeFormat.format(message.createdAt)}',
                            style: theme.textTheme.labelMedium?.copyWith(
                              color: theme.colorScheme.onSurfaceVariant,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                if (!message.isResolved)
                  OutlinedButton.icon(
                    onPressed: saving ? null : onResolveToggle,
                    icon: const Icon(Icons.check_circle_outline, size: 18),
                    label: const Text('Resolve'),
                  )
                else
                  TextButton.icon(
                    onPressed: saving ? null : onResolveToggle,
                    icon: const Icon(Icons.replay, size: 18),
                    label: const Text('Reopen'),
                  ),
              ],
            ),
            if (message.isResolved) ...[
              const SizedBox(height: 6),
              Row(
                children: [
                  Icon(Icons.verified_outlined, size: 15, color: theme.colorScheme.primary),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Text(
                      [
                        'Resolved',
                        if (message.resolvedByName != null) 'by ${message.resolvedByName}',
                        if (message.resolvedAt != null) '· ${timeFormat.format(message.resolvedAt!)}',
                      ].join(' '),
                      style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 10),
            PostReader(
              body: message.body,
              imageUrls: [
                if (message.imagePath != null && photoUrls[message.imagePath] != null)
                  photoUrls[message.imagePath]!,
              ],
            ),
            if (replies.isNotEmpty || hasLegacyReply) ...[
              const Divider(height: 24),
              Text(
                replies.length <= 1 ? 'Team reply' : 'Team replies (${replies.length})',
                style: theme.textTheme.labelLarge,
              ),
              const SizedBox(height: 8),
              if (replies.isNotEmpty)
                for (final reply in replies) ...[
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
                        Row(
                          children: [
                            Icon(Icons.person_outline, size: 14, color: theme.colorScheme.primary),
                            const SizedBox(width: 4),
                            Expanded(
                              child: Text(
                                '${reply.authorName} · ${timeFormat.format(reply.createdAt)}',
                                style: theme.textTheme.labelMedium?.copyWith(
                                  fontWeight: FontWeight.w600,
                                  color: theme.colorScheme.primary,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        PostReader(
                          body: reply.body,
                          imageUrls: [
                            if (reply.imagePath != null && photoUrls[reply.imagePath] != null)
                              photoUrls[reply.imagePath]!,
                          ],
                        ),
                      ],
                    ),
                  ),
                ]
              else
                PostReader(
                  body: message.response ?? '',
                  imageUrls: [
                    if (message.responseImagePath != null && photoUrls[message.responseImagePath] != null)
                      photoUrls[message.responseImagePath]!,
                  ],
                ),
            ],
            if (!message.isResolved) ...[
              const SizedBox(height: 8),
              if (!composerOpen)
                Align(
                  alignment: Alignment.centerLeft,
                  child: FilledButton.tonalIcon(
                    onPressed: saving ? null : onToggleComposer,
                    icon: const Icon(Icons.reply, size: 18),
                    label: Text(replies.isEmpty ? 'Reply' : 'Add reply'),
                  ),
                )
              else ...[
                PostComposer(
                  controller: controller,
                  label: 'Write a reply',
                  maxPhotos: 1,
                  maxLength: 4000,
                  enabled: !saving,
                  urlFor: (path) => photoUrls[path],
                ),
                const SizedBox(height: 8),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    FilledButton(
                      onPressed: saving ? null : () => onSendReply(false),
                      child: const Text('Send reply'),
                    ),
                    FilledButton.tonalIcon(
                      onPressed: saving ? null : () => onSendReply(true),
                      icon: const Icon(Icons.check, size: 18),
                      label: const Text('Send & resolve'),
                    ),
                    TextButton(
                      onPressed: saving ? null : onToggleComposer,
                      child: const Text('Cancel'),
                    ),
                  ],
                ),
              ],
            ],
          ],
        ),
      ),
    );
  }
}
