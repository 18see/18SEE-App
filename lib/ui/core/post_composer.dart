import 'dart:typed_data';

import 'package:image_picker/image_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../domain/post_photo.dart';
import 'post_crop_page.dart';
import 'post_photo_gallery.dart';
import 'post_reader.dart';

class PostComposerController extends ChangeNotifier {
  PostComposerController({String text = '', List<String> existingPaths = const []})
      : text = TextEditingController(text: text),
        keptPaths = [...existingPaths];

  final TextEditingController text;
  List<String> keptPaths;
  List<Uint8List> fresh = [];
  String? error;

  int get count => keptPaths.length + fresh.length;

  void reset({String text = '', List<String> existingPaths = const []}) {
    this.text.text = text;
    keptPaths = [...existingPaths];
    fresh = [];
    error = null;
    notifyListeners();
  }

  void showError(String message) {
    error = message;
    notifyListeners();
  }

  void addFresh(Uint8List bytes) {
    fresh = [...fresh, bytes];
    error = null;
    notifyListeners();
  }

  void removeKept(String path) {
    keptPaths = [for (final item in keptPaths) if (item != path) item];
    notifyListeners();
  }

  void removeFresh(int index) {
    final next = [...fresh]..removeAt(index);
    fresh = next;
    notifyListeners();
  }

  @override
  void dispose() {
    text.dispose();
    super.dispose();
  }
}

class PostComposer extends StatefulWidget {
  const PostComposer({
    super.key,
    required this.controller,
    required this.maxPhotos,
    this.maxBytes = postPhotoMaxBytes,
    this.label = 'Message',
    this.maxLength,
    this.enabled = true,
    this.urlFor,
    this.pickBytes,
  });

  final PostComposerController controller;
  final int maxPhotos;
  final int maxBytes;
  final String label;
  final int? maxLength;
  final bool enabled;
  final String? Function(String path)? urlFor;

  /// Replaces the camera and gallery picker. Tests use this to supply a photo.
  final Future<Uint8List?> Function()? pickBytes;

  @override
  State<PostComposer> createState() => _PostComposerState();
}

class _PostComposerState extends State<PostComposer> {
  late final Listenable _watch = Listenable.merge([widget.controller, widget.controller.text]);

  Future<void> _addPhoto() async {
    if (!widget.enabled || widget.controller.count >= widget.maxPhotos) return;
    final supplied = widget.pickBytes;
    if (supplied != null) {
      // Tests inject ready bytes and skip the crop screen.
      await _accept(await supplied(), crop: false);
      return;
    }
    if (!mounted) return;
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      showDragHandle: true,
      builder: (context) {
        return SafeArea(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              ListTile(
                leading: const Icon(Icons.photo_camera_outlined),
                title: const Text('Camera'),
                onTap: () => Navigator.pop(context, ImageSource.camera),
              ),
              ListTile(
                leading: const Icon(Icons.photo_library_outlined),
                title: const Text('Photo library'),
                onTap: () => Navigator.pop(context, ImageSource.gallery),
              ),
            ],
          ),
        );
      },
    );
    if (source == null || !mounted) return;
    final file = await ImagePicker().pickImage(source: source, maxWidth: 2400, imageQuality: 90);
    if (file == null || !mounted) return;
    await _accept(await file.readAsBytes(), crop: true);
  }

  Future<void> _accept(Uint8List? bytes, {required bool crop}) async {
    if (bytes == null || !mounted) return;
    var working = bytes;
    if (crop) {
      final cropped = await PostCropPage.open(context, bytes);
      if (cropped == null || !mounted) return;
      working = cropped;
    }
    final prepared = preparePostPhoto(working, maxBytes: widget.maxBytes);
    final error = prepared.error;
    final photo = prepared.bytes;
    if (error != null || photo == null) {
      widget.controller.showError(error ?? 'Choose a JPEG, PNG, or WebP photo.');
      return;
    }
    if (widget.controller.count >= widget.maxPhotos) return;
    widget.controller.addFresh(photo);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return ListenableBuilder(
      listenable: _watch,
      builder: (context, _) {
        final draft = widget.controller;
        final canAdd = widget.enabled && draft.count < widget.maxPhotos;
        final maxLength = widget.maxLength;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                border: Border.all(color: scheme.outlineVariant),
                borderRadius: BorderRadius.circular(12),
              ),
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 4),
                child: Row(
                  children: [
                    _FormatButton(
                      tooltip: 'Bold',
                      icon: Icons.format_bold,
                      onPressed: widget.enabled ? () => _wrap(draft.text, '**', '**') : null,
                    ),
                    _FormatButton(
                      tooltip: 'Italic',
                      icon: Icons.format_italic,
                      onPressed: widget.enabled ? () => _wrap(draft.text, '*', '*') : null,
                    ),
                    _FormatButton(
                      tooltip: 'Link',
                      icon: Icons.link,
                      onPressed: widget.enabled ? () => _insertLink(draft.text) : null,
                    ),
                    _FormatButton(
                      tooltip: 'List',
                      icon: Icons.format_list_bulleted,
                      onPressed: widget.enabled ? () => _insertList(draft.text) : null,
                    ),
                    const Spacer(),
                    IconButton(
                      key: const Key('add-photo'),
                      tooltip: 'Add photo',
                      onPressed: canAdd ? _addPhoto : null,
                      icon: const Icon(Icons.add_photo_alternate_outlined),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: draft.text,
              enabled: widget.enabled,
              minLines: 3,
              maxLines: 8,
              maxLength: maxLength,
              buildCounter: maxLength == null
                  ? null
                  : (
                      context, {
                      required currentLength,
                      required isFocused,
                      required maxLength,
                    }) {
                      final left = (maxLength ?? 0) - currentLength;
                      return Text(
                        '$left characters remaining',
                        style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                      );
                    },
              decoration: InputDecoration(labelText: widget.label, alignLabelWithHint: true),
            ),
            Text(
              'Up to 5 MB per photo. You can crop before attaching.',
              style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
            ),
            if (draft.keptPaths.isNotEmpty || draft.fresh.isNotEmpty) ...[
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final path in draft.keptPaths)
                    _thumb(url: widget.urlFor?.call(path), onRemove: () => draft.removeKept(path)),
                  for (var index = 0; index < draft.fresh.length; index++)
                    _thumb(bytes: draft.fresh[index], onRemove: () => draft.removeFresh(index)),
                ],
              ),
            ],
            if (draft.error != null) ...[
              const SizedBox(height: 8),
              Text(draft.error!, key: const Key('photo-error'), style: TextStyle(color: scheme.error)),
            ],
            const SizedBox(height: 12),
            Text('Preview', style: theme.textTheme.labelLarge),
            const SizedBox(height: 8),
            DecoratedBox(
              decoration: BoxDecoration(
                color: scheme.surfaceContainerLow,
                borderRadius: BorderRadius.circular(16),
              ),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: draft.text.text.trim().isEmpty && draft.count == 0
                    ? Text(
                        'Formatting and photos appear here.',
                        style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onSurfaceVariant),
                      )
                    : Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          PostReader(body: draft.text.text),
                          if (draft.count > 0) ...[
                            const SizedBox(height: 12),
                            PostPhotoGallery(
                              urls: [
                                for (final path in draft.keptPaths)
                                  if (widget.urlFor?.call(path) != null) widget.urlFor!(path)!,
                              ],
                              memories: draft.fresh,
                            ),
                          ],
                        ],
                      ),
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _thumb({String? url, Uint8List? bytes, required VoidCallback onRemove}) {
    final scheme = Theme.of(context).colorScheme;
    return SizedBox(
      width: 72,
      height: 72,
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: bytes != null
                ? Image.memory(bytes, width: 72, height: 72, fit: BoxFit.cover)
                : url == null
                    ? ColoredBox(color: scheme.surfaceContainerHighest, child: const SizedBox(width: 72, height: 72))
                    : Image.network(url, width: 72, height: 72, fit: BoxFit.cover),
          ),
          Positioned(
            top: 2,
            right: 2,
            child: Material(
              color: scheme.surface,
              shape: const CircleBorder(),
              child: InkWell(
                customBorder: const CircleBorder(),
                onTap: widget.enabled ? onRemove : null,
                child: const Padding(
                  padding: EdgeInsets.all(2),
                  child: Icon(Icons.close, size: 16),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _FormatButton extends StatelessWidget {
  const _FormatButton({required this.tooltip, required this.icon, required this.onPressed});

  final String tooltip;
  final IconData icon;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: Icon(icon),
    );
  }
}

void _wrap(TextEditingController controller, String before, String after) {
  final value = controller.value;
  final text = value.text;
  var start = value.selection.start;
  var end = value.selection.end;
  if (start < 0 || end < 0) {
    start = text.length;
    end = text.length;
  }
  final selected = text.substring(start, end);
  final middle = selected.isEmpty ? 'text' : selected;
  final next = text.replaceRange(start, end, '$before$middle$after');
  controller.value = TextEditingValue(
    text: next,
    selection: TextSelection(
      baseOffset: start + before.length,
      extentOffset: start + before.length + middle.length,
    ),
  );
}

void _insertLink(TextEditingController controller) {
  final value = controller.value;
  final text = value.text;
  var start = value.selection.start;
  var end = value.selection.end;
  if (start < 0 || end < 0) {
    start = text.length;
    end = text.length;
  }
  final selected = text.substring(start, end);
  final label = selected.isEmpty ? 'text' : selected;
  final next = text.replaceRange(start, end, '[$label](https://)');
  final urlStart = start + label.length + 3;
  controller.value = TextEditingValue(
    text: next,
    selection: TextSelection(baseOffset: urlStart, extentOffset: urlStart + 'https://'.length),
  );
}

void _insertList(TextEditingController controller) {
  final value = controller.value;
  final text = value.text;
  var start = value.selection.start;
  var end = value.selection.end;
  if (start < 0 || end < 0) {
    start = text.length;
    end = text.length;
  }
  final lineStart = start == 0 ? 0 : text.lastIndexOf('\n', start - 1) + 1;
  final next = text.replaceRange(lineStart, lineStart, '- ');
  controller.value = TextEditingValue(
    text: next,
    selection: TextSelection.collapsed(offset: end + 2),
  );
}
