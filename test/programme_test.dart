import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:see_app/domain/programme.dart';
import 'package:see_app/ui/features/programme/view_models/programme_view_model.dart';
import 'package:see_app/ui/features/programme/views/programme_view.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:see_app/data/star_prefs.dart';
import 'package:see_app/ui/core/attendance_count_board.dart';

import 'support/localized.dart';

ProgrammeSession _session({
  required String id,
  required String title,
  required DateTime start,
  required DateTime end,
}) {
  return ProgrammeSession(
    id: id,
    title: title,
    track: 'Plenary',
    room: 'Hall A',
    startsAt: start,
    endsAt: end,
    dayKey: '2026-12-10',
    sortOrder: 1,
    published: true,
  );
}

void main() {
  testWidgets('live, upcoming, and done badges, and starring fills My day', (tester) async {
    final clock = DateTime.utc(2026, 12, 10, 4, 30);
    final sessions = [
      _session(
        id: 'live',
        title: 'Opening ceremony',
        start: DateTime.utc(2026, 12, 10, 4),
        end: DateTime.utc(2026, 12, 10, 5),
      ),
      _session(
        id: 'later',
        title: 'Later talk',
        start: DateTime.utc(2026, 12, 10, 6),
        end: DateTime.utc(2026, 12, 10, 7),
      ),
      _session(
        id: 'past',
        title: 'Finished talk',
        start: DateTime.utc(2026, 12, 10, 2),
        end: DateTime.utc(2026, 12, 10, 3),
      ),
    ];
    final model = ProgrammeViewModel(
      loadSessions: () async => sessions,
      loadStarred: () async => {},
      setStarred: (id, starred) async {},
      clock: () => clock,
    );
    await tester.pumpWidget(localized(ProgrammeView(viewModel: model)));
    await tester.pumpAndSettle();

    expect(find.text('Live'), findsOneWidget);
    expect(find.text('Upcoming'), findsOneWidget);
    expect(find.text('Done'), findsOneWidget);
    expect(find.text('No sessions published yet.'), findsNothing);

    await tester.tap(find.byKey(const Key('star-live')));
    await tester.pumpAndSettle();
    await tester.tap(find.text('My day'));
    await tester.pumpAndSettle();

    expect(find.text('Opening ceremony'), findsOneWidget);
    expect(find.text('Later talk'), findsNothing);
    expect(find.text('Live'), findsOneWidget);

    await tester.tap(find.byKey(const Key('star-live')));
    await tester.pumpAndSettle();
    expect(find.text('Nothing starred yet.'), findsOneWidget);
    expect(find.text('Opening ceremony'), findsNothing);
  });

  testWidgets('empty programme explains that nothing is published', (tester) async {
    final model = ProgrammeViewModel(
      loadSessions: () async => [],
      loadStarred: () async => {},
      setStarred: (id, starred) async {},
    );
    await tester.pumpWidget(localized(ProgrammeView(viewModel: model)));
    await tester.pumpAndSettle();
    expect(find.text('No sessions published yet.'), findsOneWidget);
  });

  test('stars survive a new store for the same registration', () async {
    SharedPreferences.setMockInitialValues({});
    final first = StarPrefs(await SharedPreferences.getInstance(), registrationId: 'reg-1');
    await first.setStarred('live', true);
    final second = StarPrefs(await SharedPreferences.getInstance(), registrationId: 'reg-1');
    expect(await second.load(), {'live'});
    await second.setStarred('live', false);
    expect(await StarPrefs(await SharedPreferences.getInstance(), registrationId: 'reg-1').load(), isEmpty);
  });

  test('attendance counts update from a stream without a reload', () async {
    final board = AttendanceCountBoard();
    final updates = Stream<Map<String, int>>.fromIterable([
      {'day1': 2},
    ]);
    board.listen(updates);
    await Future<void>.delayed(Duration.zero);
    expect(board.counts['day1'], 2);
    expect(board.updatedAt, isNotNull);
    board.dispose();
  });

  testWidgets('English programme fits a phone width', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final clock = DateTime.utc(2026, 12, 10, 4, 30);
    final model = ProgrammeViewModel(
      loadSessions: () async => [
        _session(
          id: 'live',
          title: 'Opening ceremony',
          start: DateTime.utc(2026, 12, 10, 4),
          end: DateTime.utc(2026, 12, 10, 5),
        ),
      ],
      loadStarred: () async => {},
      setStarred: (id, starred) async {},
      clock: () => clock,
    );
    await tester.pumpWidget(
      localized(ProgrammeView(viewModel: model)),
    );
    await tester.pumpAndSettle();

    expect(find.text('Programme'), findsOneWidget);
    expect(find.text('Live'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('day filters share one row and the same width', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    final model = ProgrammeViewModel(
      loadSessions: () async => [
        for (final day in [10, 11, 12])
          ProgrammeSession(
            id: 'day-$day',
            title: 'Talk $day',
            track: 'Technical',
            room: 'Hall A',
            startsAt: DateTime.utc(2026, 12, day, 4),
            endsAt: DateTime.utc(2026, 12, day, 5),
            dayKey: '2026-12-$day',
            sortOrder: 1,
            published: true,
          ),
      ],
      loadStarred: () async => {},
      setStarred: (id, starred) async {},
    );
    await tester.pumpWidget(localized(ProgrammeView(viewModel: model)));
    await tester.pumpAndSettle();

    final all = tester.getRect(find.byKey(const Key('day-all')));
    final last = tester.getRect(find.byKey(const Key('day-2026-12-12')));
    expect(last.top, all.top);
    expect(last.width, closeTo(all.width, 0.5));

    await tester.tap(find.byKey(const Key('day-2026-12-12')));
    await tester.pumpAndSettle();
    expect(find.text('Talk 12'), findsOneWidget);
    expect(find.text('Talk 10'), findsNothing);
    expect(tester.takeException(), isNull);
  });

  testWidgets('multi-part sessions collapse into a dropdown, allow starring subparts, and show detail sheet', (
    tester,
  ) async {
    final start = DateTime.utc(2026, 12, 10, 6, 15);
    final end = DateTime.utc(2026, 12, 10, 8, 15);
    final model = ProgrammeViewModel(
      loadSessions: () async => [
        ProgrammeSession(
          id: 'pl-1',
          title: 'PL 1 · Seismic Zonation in Greece',
          track: 'Plenary Session – I',
          room: 'CBRI Auditorium',
          startsAt: start,
          endsAt: end,
          dayKey: '2026-12-10',
          sortOrder: 41,
          published: true,
          description: 'Prof. Kyriazis Pitilakis, Aristotle University',
        ),
        ProgrammeSession(
          id: 'pl-2',
          title: 'PL 2 · Earthquake Safety In India',
          track: 'Plenary Session – I',
          room: 'CBRI Auditorium',
          startsAt: start,
          endsAt: end,
          dayKey: '2026-12-10',
          sortOrder: 42,
          published: true,
          description: 'Prof. Pradeep Ramancharla, CSIR-CBRI',
        ),
      ],
      loadStarred: () async => {},
      setStarred: (id, starred) async {},
      clock: () => DateTime.utc(2026, 12, 10, 5),
    );
    await tester.pumpWidget(localized(ProgrammeView(viewModel: model)));
    await tester.pumpAndSettle();

    // Collapsed by default: group header visible, subparts hidden.
    expect(find.text('Plenary Session – I'), findsOneWidget);
    expect(find.text('2 sessions'), findsOneWidget);
    expect(find.text('Seismic Zonation in Greece'), findsNothing);

    // Expand group.
    await tester.tap(find.byKey(const Key('group-pl-1')));
    await tester.pumpAndSettle();
    expect(find.text('PL 1'), findsOneWidget);
    expect(find.text('Seismic Zonation in Greece'), findsOneWidget);
    expect(find.text('PL 2'), findsOneWidget);

    // Tap subpart row to open detail sheet with speaker description.
    await tester.tap(find.text('Seismic Zonation in Greece'));
    await tester.pumpAndSettle();
    expect(find.text('Prof. Kyriazis Pitilakis, Aristotle University'), findsOneWidget);

    // Close sheet.
    Navigator.of(tester.element(find.text('Prof. Kyriazis Pitilakis, Aristotle University'))).pop();
    await tester.pumpAndSettle();

    // Star PL 1 and switch to My day: should appear directly without needing to expand.
    await tester.tap(find.byKey(const Key('star-pl-1')));
    await tester.pumpAndSettle();
    expect(find.text('1 starred'), findsOneWidget);

    await tester.tap(find.text('My day'));
    await tester.pumpAndSettle();
    expect(find.text('Seismic Zonation in Greece'), findsOneWidget);
    expect(find.text('Earthquake Safety In India'), findsNothing);
    expect(tester.takeException(), isNull);
  });
}
