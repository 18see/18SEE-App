import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:see_app/data/place_cache.dart';
import 'package:see_app/domain/content.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:see_app/ui/features/info/content_scaffold.dart';
import 'package:see_app/ui/features/info/views/campus_view.dart';
import 'package:see_app/ui/features/info/views/capacity_view.dart';
import 'package:see_app/ui/features/info/views/faq_view.dart';
import 'package:see_app/ui/features/info/views/medical_view.dart';

import 'support/localized.dart';

void main() {
  testWidgets('an FAQ row expands to the answer', (tester) async {
    final model = ContentViewModel<FaqItem>(() async => const [
          FaqItem(id: '1', question: 'Which airport?', answer: 'Dehradun is the nearest airport.', sortOrder: 1),
        ]);
    await model.load();
    await tester.pumpWidget(localized(FaqView(model: model)));
    await tester.pumpAndSettle();
    expect(find.text('Dehradun is the nearest airport.'), findsNothing);
    expect(find.byType(Divider), findsNothing);
    await tester.tap(find.text('Which airport?'));
    await tester.pumpAndSettle();
    expect(find.text('Dehradun is the nearest airport.'), findsOneWidget);
    expect(find.byType(Divider), findsNothing);
  });

  testWidgets('tapping a campus place opens its map', (tester) async {
    final opened = <String>[];
    final model = ContentViewModel<CampusPlace>(() async => const [
          CampusPlace(
            id: 'venue',
            name: 'Department of Earthquake Engineering',
            category: 'venue',
            description: 'Symposium venue.',
            phone: null,
            mapsUrl: 'https://maps.example/venue',
            sortOrder: 1,
          ),
        ]);
    await model.load();
    await tester.pumpWidget(localized(CampusView(model: model, onOpen: (url) async => opened.add(url))));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('campus-map-card')), findsOneWidget);
    await tester.tap(find.byKey(const Key('campus-map-card')));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('campus-map-viewer')), findsOneWidget);
    Navigator.of(tester.element(find.byKey(const Key('campus-map-viewer')))).pop();
    await tester.pumpAndSettle();
    await tester.tap(find.text('Department of Earthquake Engineering'));
    expect(opened, ['https://maps.example/venue']);
  });

  testWidgets('campus empty and error states', (tester) async {
    final empty = ContentViewModel<CampusPlace>(() async => const []);
    await empty.load();
    await tester.pumpWidget(localized(CampusView(model: empty, onOpen: (_) async {})));
    await tester.pumpAndSettle();
    expect(find.text('No places published yet.'), findsOneWidget);

    final failed = ContentViewModel<CampusPlace>(() async => throw StateError('offline'));
    await failed.load();
    await tester.pumpWidget(localized(CampusView(model: failed, onOpen: (_) async {})));
    await tester.pumpAndSettle();
    expect(find.text('This could not be loaded.'), findsOneWidget);
  });

  testWidgets('medical shows a phone link', (tester) async {
    final opened = <String>[];
    final model = ContentViewModel<CampusPlace>(() async => const [
          CampusPlace(
            id: 'er',
            name: 'Institute Hospital emergency',
            category: 'medical',
            description: '24×7',
            phone: '01332-284260',
            mapsUrl: '',
            sortOrder: 1,
          ),
        ]);
    await model.load();
    await tester.pumpWidget(localized(MedicalView(model: model, onOpen: (url) async => opened.add(url))));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('call-01332-284260')), findsOneWidget);
    await tester.tap(find.byKey(const Key('call-01332-284260')));
    expect(opened, ['tel:01332-284260']);
  });

  test('a database edit replaces the cached medical contacts', () async {
    SharedPreferences.setMockInitialValues({});
    final preferences = await SharedPreferences.getInstance();
    final cache = PlaceCache(preferences, category: 'medical');
    CampusPlace place(String phone) {
      return CampusPlace(
        id: 'er',
        name: 'Institute Hospital emergency',
        category: 'medical',
        description: '24×7',
        phone: phone,
        mapsUrl: '',
        sortOrder: 1,
      );
    }

    var current = place('01332-284260');
    final first = ContentViewModel<CampusPlace>(
      () async => [current],
      readCache: cache.read,
      writeCache: cache.write,
    );
    await first.load();
    expect(first.items.single.phone, '01332-284260');

    current = place('01332-271234');
    await first.load();
    expect(first.items.single.phone, '01332-271234');

    final reopened = ContentViewModel<CampusPlace>(
      () async => [current],
      readCache: cache.read,
      writeCache: cache.write,
    );
    await reopened.load();
    expect(reopened.items.single.phone, '01332-271234');
    expect(reopened.items.single.description, '24×7');
  });

  testWidgets('capacity shows filled and remaining, including full and unset', (tester) async {
    final model = ContentViewModel<CapacityRow>(() async => const [
          CapacityRow(categoryKey: 'student', label: 'Students', capacity: 100, registered: 40),
          CapacityRow(categoryKey: 'full', label: 'Full hall', capacity: 10, registered: 10),
          CapacityRow(categoryKey: 'open', label: 'Unset', capacity: 0, registered: 0),
        ]);
    await model.load();
    await tester.pumpWidget(localized(CapacityView(model: model)));
    await tester.pumpAndSettle();
    expect(find.text('40 registered'), findsOneWidget);
    expect(find.text('60 remaining'), findsOneWidget);
    expect(find.text('Registered'), findsWidgets);
    expect(find.text('Remaining'), findsWidgets);
    expect(find.text('Full'), findsOneWidget);
    expect(find.text('Capacity not set'), findsWidgets);
  });
}
