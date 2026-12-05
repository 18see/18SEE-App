import 'package:markdown_widget/markdown_widget.dart';
import 'package:material_ui/material_ui.dart';
import 'package:url_launcher/url_launcher.dart';

import 'post_photo_gallery.dart';

/// Renders a post body as Markdown, then the attached photos.
/// HTML tags and Markdown images are dropped so a post cannot embed a remote page or picture.
class PostReader extends StatelessWidget {
  const PostReader({
    super.key,
    this.title,
    this.meta,
    required this.body,
    this.imageUrls = const [],
  });

  final String? title;
  final String? meta;
  final String body;
  final List<String> imageUrls;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme.bodyLarge ?? const TextStyle(fontSize: 16);
    final markdown = _visibleMarkdown(body);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (title != null && title!.trim().isNotEmpty)
          Text(
            title!.trim(),
            style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.w600),
          ),
        if (meta != null && meta!.trim().isNotEmpty) ...[
          const SizedBox(height: 6),
          Text(meta!.trim(), style: theme.textTheme.labelMedium?.copyWith(color: scheme.onSurfaceVariant)),
        ],
        if (markdown.isNotEmpty) ...[
          if (title != null || meta != null) const SizedBox(height: 8),
          MarkdownBlock(
            data: markdown,
            selectable: false,
            config: MarkdownConfig(
              configs: [
                PConfig(textStyle: text.copyWith(height: 1.45, color: scheme.onSurface)),
                LinkConfig(
                  style: text.copyWith(color: scheme.primary, decoration: TextDecoration.underline, height: 1.45),
                  onTap: openPostLink,
                ),
                ImgConfig(builder: (_, _) => const SizedBox.shrink()),
              ],
            ),
          ),
        ],
        if (imageUrls.isNotEmpty) ...[
          const SizedBox(height: 12),
          PostPhotoGallery(urls: imageUrls),
        ],
      ],
    );
  }
}

String _visibleMarkdown(String source) {
  return source
      .replaceAll(RegExp(r'!\[[^\]]*\]\([^)]*\)'), '')
      .replaceAll(RegExp(r'<[^>]*>'), '')
      .trim();
}

Future<void> openPostLink(String url) async {
  final uri = Uri.tryParse(url.trim());
  if (uri == null) return;
  if (uri.scheme != 'https' && uri.scheme != 'http') return;
  await launchUrl(uri, mode: LaunchMode.externalApplication);
}
