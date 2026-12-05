import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:see_app/ui/core/post_photo_gallery.dart';

Uint8List _solid(int r, int g, int b) {
  final image = img.Image(width: 12, height: 8);
  for (final pixel in image) {
    pixel
      ..r = r
      ..g = g
      ..b = b;
  }
  return Uint8List.fromList(img.encodeJpg(image, quality: 80));
}

void main() {
  testWidgets('one photo has no page counter', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PostPhotoGallery(memories: [_solid(10, 20, 30)]),
        ),
      ),
    );
    expect(find.textContaining('/'), findsNothing);
  });

  testWidgets('two photos show a slider counter and dots', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PostPhotoGallery(
            memories: [_solid(200, 0, 0), _solid(0, 0, 180)],
          ),
        ),
      ),
    );
    expect(find.text('1 / 2'), findsOneWidget);
    expect(find.byType(PageView), findsOneWidget);
    await tester.fling(find.byType(PageView), const Offset(-400, 0), 1000);
    await tester.pumpAndSettle();
    expect(find.text('2 / 2'), findsOneWidget);
  });
}
