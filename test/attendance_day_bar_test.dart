import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:see_app/domain/conference_calendar.dart';
import 'package:see_app/ui/features/scan/views/attendance_day_bar.dart';

void main() {
  Future<void> pump(
    WidgetTester tester,
    DateTime now, {
    bool preview = false,
    ScanActivity selected = ScanActivity.onsiteRegistration,
    ValueChanged<ScanActivity>? onSelected,
  }) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AttendanceDayBar(
            now: now,
            preview: preview,
            selected: selected,
            onSelected: onSelected ?? (_) {},
          ),
        ),
      ),
    );
  }

  bool enabled(WidgetTester tester, String key) {
    final button = tester.widget<FilledButton>(find.byKey(Key(key)));
    return button.onPressed != null;
  }

  testWidgets('keeps Physical registration always open even before the symposium', (tester) async {
    await pump(tester, DateTime.utc(2026, 11, 23, 4));

    expect(find.text('Physical registration'), findsOneWidget);
    expect(enabled(tester, 'activity-onsite_registration'), isTrue);
    expect(enabled(tester, 'activity-day1'), isFalse);
    expect(enabled(tester, 'activity-day2'), isFalse);
    expect(enabled(tester, 'activity-day3'), isFalse);
  });

  testWidgets('opens Physical registration and Day 1 on 10 December 2026 with 3 meals', (tester) async {
    await pump(
      tester,
      DateTime.utc(2026, 12, 10, 4),
      selected: ScanActivity.day1Breakfast,
    );

    expect(enabled(tester, 'activity-onsite_registration'), isTrue);
    expect(enabled(tester, 'activity-day1'), isTrue);
    expect(enabled(tester, 'activity-day2'), isFalse);
    expect(enabled(tester, 'activity-day3'), isFalse);
    expect(find.byKey(const Key('meal-day1_breakfast')), findsOneWidget);
    expect(find.byKey(const Key('meal-day1_lunch')), findsOneWidget);
    expect(find.byKey(const Key('meal-day1_dinner')), findsOneWidget);
  });

  testWidgets('opens Day 2 on 11 December and Day 3 (Breakfast + Lunch only) on 12 December', (tester) async {
    await pump(tester, DateTime.utc(2026, 12, 11, 4), selected: ScanActivity.day2Lunch);
    expect(enabled(tester, 'activity-day2'), isTrue);
    expect(enabled(tester, 'activity-day1'), isFalse);
    expect(find.byKey(const Key('meal-day2_dinner')), findsOneWidget);

    await pump(tester, DateTime.utc(2026, 12, 12, 4), selected: ScanActivity.day3Breakfast);
    expect(enabled(tester, 'activity-day3'), isTrue);
    expect(enabled(tester, 'activity-day2'), isFalse);
    expect(enabled(tester, 'activity-onsite_registration'), isTrue);
    expect(find.byKey(const Key('meal-day3_breakfast')), findsOneWidget);
    expect(find.byKey(const Key('meal-day3_lunch')), findsOneWidget);
    expect(find.byKey(const Key('meal-day3_dinner')), findsNothing);
  });

  testWidgets('preview unlocks all day buttons before the symposium', (tester) async {
    await pump(tester, DateTime.utc(2026, 11, 23, 4), preview: true);
    expect(enabled(tester, 'activity-onsite_registration'), isTrue);
    expect(enabled(tester, 'activity-day1'), isTrue);
    expect(enabled(tester, 'activity-day2'), isTrue);
    expect(enabled(tester, 'activity-day3'), isTrue);
  });
}
