import 'dart:typed_data';

import 'package:crop_your_image/crop_your_image.dart';
import 'package:material_ui/material_ui.dart';

/// Freeform crop screen. Returns cropped bytes, the original bytes (Use full photo), or null (Cancel).
class PostCropPage extends StatefulWidget {
  const PostCropPage({super.key, required this.image});

  final Uint8List image;

  static Future<Uint8List?> open(BuildContext context, Uint8List image) {
    return Navigator.of(context).push<Uint8List>(
      MaterialPageRoute(
        fullscreenDialog: true,
        builder: (_) => PostCropPage(image: image),
      ),
    );
  }

  @override
  State<PostCropPage> createState() => _PostCropPageState();
}

class _PostCropPageState extends State<PostCropPage> {
  final _controller = CropController();
  var _busy = false;

  void _onCropped(CropResult result) {
    if (!mounted) return;
    setState(() => _busy = false);
    if (result is CropSuccess) {
      Navigator.of(context).pop(result.croppedImage);
      return;
    }
    if (result is CropFailure) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('That photo could not be cropped. Try again or use the full photo.')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Crop photo'),
        leading: IconButton(
          tooltip: 'Cancel',
          onPressed: _busy ? null : () => Navigator.of(context).pop(),
          icon: const Icon(Icons.close),
        ),
        actions: [
          TextButton(
            onPressed: _busy ? null : () => Navigator.of(context).pop(widget.image),
            child: const Text('Use full photo'),
          ),
          FilledButton(
            onPressed: _busy
                ? null
                : () {
                    setState(() => _busy = true);
                    _controller.crop();
                  },
            child: Text(_busy ? 'Cropping…' : 'Confirm'),
          ),
          const SizedBox(width: 8),
        ],
      ),
      body: ColoredBox(
        color: scheme.surfaceContainerHighest,
        child: Crop(
          image: widget.image,
          controller: _controller,
          aspectRatio: null,
          baseColor: scheme.surfaceContainerHighest,
          maskColor: Colors.black.withValues(alpha: 0.55),
          interactive: true,
          onCropped: _onCropped,
          progressIndicator: const Center(child: CircularProgressIndicator()),
        ),
      ),
    );
  }
}
