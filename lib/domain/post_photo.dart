import 'dart:typed_data';

import 'package:image/image.dart' as img;

const postPhotoMaxBytes = 5 * 1024 * 1024;
const postPhotoMaxEdge = 1600;
const postPhotoDisplayMaxHeight = 320.0;

class PreparedPhoto {
  const PreparedPhoto.ok(this.bytes) : error = null;

  const PreparedPhoto.fail(this.error) : bytes = null;

  final Uint8List? bytes;
  final String? error;
}

/// Shrinks a photo to a JPEG whose longest side is 1600 px.
/// Returns an error when the file is not a photo, or is still over [maxBytes].
PreparedPhoto preparePostPhoto(Uint8List bytes, {int maxBytes = postPhotoMaxBytes}) {
  if (bytes.isEmpty) {
    return const PreparedPhoto.fail('Choose a JPEG, PNG, or WebP photo.');
  }
  final decoded = img.decodeImage(bytes);
  if (decoded == null) {
    return const PreparedPhoto.fail('Choose a JPEG, PNG, or WebP photo.');
  }

  // Phone photos often store pixels sideways with an EXIF orientation tag.
  // Bake that in before resize so the JPEG displays upright everywhere.
  final oriented = img.bakeOrientation(decoded);
  final longest = oriented.width > oriented.height ? oriented.width : oriented.height;
  final img.Image resized;
  if (longest <= postPhotoMaxEdge) {
    resized = oriented;
  } else if (oriented.width >= oriented.height) {
    resized = img.copyResize(oriented, width: postPhotoMaxEdge);
  } else {
    resized = img.copyResize(oriented, height: postPhotoMaxEdge);
  }

  final jpg = img.encodeJpg(resized, quality: 80);
  if (jpg.length > maxBytes) {
    return const PreparedPhoto.fail('Each photo must be 5 MB or smaller.');
  }
  return PreparedPhoto.ok(jpg);
}
