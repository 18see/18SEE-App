import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:image/image.dart' as img;
import 'package:material_ui/material_ui.dart';
import 'package:see_app/ui/core/post_composer.dart';
import 'package:see_app/ui/core/post_reader.dart';

void main() {
  testWidgets('bold markdown renders as bold', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Scaffold(
          body: PostReader(body: 'Please **hello** there'),
        ),
      ),
    );
    await tester.pump();

    final rich = tester.widgetList<RichText>(find.byType(RichText));
    final bold = rich.any((widget) => _spanIsBold(widget.text, 'hello'));
    expect(bold, isTrue);
  });

  testWidgets('a photo over 5 MB is rejected with the size message', (tester) async {
    final controller = PostComposerController();
    addTearDown(controller.dispose);
    final photo = Uint8List.fromList(img.encodePng(img.Image(width: 8, height: 8)));

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PostComposer(
            controller: controller,
            maxPhotos: 1,
            maxBytes: 1,
            pickBytes: () async => photo,
          ),
        ),
      ),
    );

    await tester.tap(find.byKey(const Key('add-photo')));
    await tester.pump();

    expect(find.text('Each photo must be 5 MB or smaller.'), findsOneWidget);
    expect(controller.fresh, isEmpty);
  });
}

bool _spanIsBold(InlineSpan span, String word) {
  if (span is TextSpan) {
    final style = span.style;
    final text = span.text ?? '';
    if (style?.fontWeight == FontWeight.bold && text.contains(word)) return true;
    for (final child in span.children ?? const <InlineSpan>[]) {
      if (_spanIsBold(child, word)) return true;
    }
  }
  return false;
}
