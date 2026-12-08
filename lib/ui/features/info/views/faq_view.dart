import 'package:material_ui/material_ui.dart';

import '../../../../domain/content.dart';
import '../../../../l10n/app_localizations.dart';
import '../content_scaffold.dart';

class FaqView extends StatelessWidget {
  const FaqView({super.key, required this.model});

  final ContentViewModel<FaqItem> model;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final scheme = Theme.of(context).colorScheme;
    return ListenableBuilder(
      listenable: model,
      builder: (context, _) {
        final items = model.items;
        return RefreshBody(
          loading: model.loading,
          error: model.error,
          empty: items.isEmpty,
          emptyText: l10n.noFaqs,
          onRefresh: model.load,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 32),
            children: [
              Text(l10n.faqTitle, style: Theme.of(context).textTheme.headlineSmall),
              const SizedBox(height: 12),
              Material(
                color: scheme.surfaceContainerLowest,
                clipBehavior: Clip.antiAlias,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(16),
                  side: BorderSide(color: scheme.outlineVariant),
                ),
                child: Column(
                  children: [
                    for (var index = 0; index < items.length; index++) ...[
                      _FaqTile(item: items[index]),
                      if (index < items.length - 1)
                        Divider(height: 1, thickness: 1, color: scheme.outlineVariant.withValues(alpha: 0.7)),
                    ],
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FaqTile extends StatefulWidget {
  const _FaqTile({required this.item});

  final FaqItem item;

  @override
  State<_FaqTile> createState() => _FaqTileState();
}

class _FaqTileState extends State<_FaqTile> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return InkWell(
      onTap: () => setState(() => _open = !_open),
      child: Semantics(
        expanded: _open,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 14),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 2),
                      child: Text(
                        widget.item.question,
                        style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500, height: 1.35),
                      ),
                    ),
                  ),
                  AnimatedRotation(
                    turns: _open ? 0.5 : 0,
                    duration: const Duration(milliseconds: 200),
                    curve: Curves.easeOutCubic,
                    child: Icon(Icons.expand_more, color: scheme.onSurfaceVariant),
                  ),
                ],
              ),
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                alignment: Alignment.topCenter,
                child: _open
                    ? Padding(
                        padding: const EdgeInsets.only(top: 8, right: 8),
                        child: Text(
                          widget.item.answer,
                          style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant, height: 1.45),
                        ),
                      )
                    : const SizedBox(width: double.infinity),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
