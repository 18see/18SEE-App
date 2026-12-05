import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:see_app/domain/post_photo.dart';

void main() {
  test('bakes orientation and keeps a usable JPEG under the size limit', () {
    final source = img.Image(width: 40, height: 80);
    for (final pixel in source) {
      pixel
        ..r = 20
        ..g = 80
        ..b = 160;
    }
    source.exif.imageIfd.orientation = 6;
    final encoded = Uint8List.fromList(img.encodeJpg(source, quality: 90));

    final prepared = preparePostPhoto(encoded);
    expect(prepared.error, isNull);
    expect(prepared.bytes, isNotNull);

    final decoded = img.decodeImage(prepared.bytes!);
    expect(decoded, isNotNull);
    // Orientation 6 rotates a tall buffer into a wide one.
    expect(decoded!.width, greaterThanOrEqualTo(decoded.height));
    expect(prepared.bytes!.length, lessThanOrEqualTo(postPhotoMaxBytes));
  });

  test('rejects a photo that stays over the byte limit', () {
    final source = img.Image(width: 8, height: 8);
    final encoded = Uint8List.fromList(img.encodePng(source));
    final prepared = preparePostPhoto(encoded, maxBytes: 1);
    expect(prepared.bytes, isNull);
    expect(prepared.error, 'Each photo must be 5 MB or smaller.');
  });
}
