import 'dart:typed_data';

import 'package:material_ui/material_ui.dart';

import '../../domain/post_photo.dart';

/// One framed photo, or a horizontal slider when there are two or more.
class PostPhotoGallery extends StatefulWidget {
  const PostPhotoGallery({
    super.key,
    this.urls = const [],
    this.memories = const [],
  });

  final List<String> urls;
  final List<Uint8List> memories;

  @override
  State<PostPhotoGallery> createState() => _PostPhotoGalleryState();
}

class _PostPhotoGalleryState extends State<PostPhotoGallery> {
  final _pages = PageController();
  var _index = 0;

  int get _count => widget.urls.length + widget.memories.length;

  @override
  void dispose() {
    _pages.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = _count;
    if (count == 0) return const SizedBox.shrink();

    if (count == 1) {
      return _frame(child: _pageAt(0, theme));
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        _frame(
          child: PageView.builder(
            controller: _pages,
            itemCount: count,
            onPageChanged: (value) => setState(() => _index = value),
            itemBuilder: (context, index) => _pageAt(index, theme),
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              '${_index + 1} / $count',
              style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant),
            ),
            const Spacer(),
            for (var i = 0; i < count; i++)
              Padding(
                padding: const EdgeInsets.only(left: 4),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 180),
                  width: i == _index ? 16 : 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: i == _index ? theme.colorScheme.primary : theme.colorScheme.outlineVariant,
                    borderRadius: BorderRadius.circular(8),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }

  Widget _frame({required Widget child}) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: SizedBox(
        height: postPhotoDisplayMaxHeight,
        width: double.infinity,
        child: child,
      ),
    );
  }

  Widget _pageAt(int index, ThemeData theme) {
    if (index < widget.urls.length) {
      return Image.network(
        widget.urls[index],
        width: double.infinity,
        height: postPhotoDisplayMaxHeight,
        fit: BoxFit.cover,
        errorBuilder: (_, _, _) => _error(theme),
      );
    }
    final memory = widget.memories[index - widget.urls.length];
    return Image.memory(
      memory,
      width: double.infinity,
      height: postPhotoDisplayMaxHeight,
      fit: BoxFit.cover,
    );
  }

  Widget _error(ThemeData theme) {
    return ColoredBox(
      color: theme.colorScheme.surfaceContainerHighest,
      child: Center(
        child: Text('Photo could not be loaded.', style: theme.textTheme.bodyMedium),
      ),
    );
  }
}
