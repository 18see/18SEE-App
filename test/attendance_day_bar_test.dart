import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:see_app/domain/conference_calendar.dart';
import 'package:see_app/ui/features/scan/views/attendance_day_bar.dart';

void main() {
  Future<void> pump(WidgetTester tester, DateTime now, {bool preview = false}) {
    return tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AttendanceDayBar(
            now: now,
            preview: preview,
            selected: ScanActivity.onsiteRegistration,
            onSelected: (_) {},
          ),
        ),
      ),
    );
  }

  bool enabled(WidgetTester tester, String key) {
    final button = tester.widget<FilledButton>(find.byKey(Key(key)));
    return button.onPressed != null;
  }

  testWidgets('opens on-site registration and day 0 on 9 December 2026', (tester) async {
    await pump(tester, DateTime.utc(2026, 12, 9, 4));

    expect(enabled(tester, 'activity-onsite_registration'), isTrue);
    expect(enabled(tester, 'activity-day0'), isTrue);
    expect(enabled(tester, 'activity-day1'), isFalse);
    expect(enabled(tester, 'activity-day2'), isFalse);
    expect(enabled(tester, 'activity-day3'), isFalse);
  });

  testWidgets('opens on-site registration and day 1 only on 10 December 2026', (tester) async {
    await pump(tester, DateTime.utc(2026, 12, 10, 4));

    expect(enabled(tester, 'activity-onsite_registration'), isTrue);
    expect(enabled(tester, 'activity-day0'), isFalse);
    expect(enabled(tester, 'activity-day1'), isTrue);
    expect(enabled(tester, 'activity-day2'), isFalse);
    expect(enabled(tester, 'activity-day3'), isFalse);
  });

  testWidgets('opens day 2 on 11 December and day 3 on 12 December', (tester) async {
    await pump(tester, DateTime.utc(2026, 12, 11, 4));
    expect(enabled(tester, 'activity-day2'), isTrue);
    expect(enabled(tester, 'activity-day1'), isFalse);

    await pump(tester, DateTime.utc(2026, 12, 12, 4));
    expect(enabled(tester, 'activity-day3'), isTrue);
    expect(enabled(tester, 'activity-day2'), isFalse);
    expect(enabled(tester, 'activity-onsite_registration'), isTrue);
  });

  testWidgets('keeps the day buttons closed before the symposium unless preview is on', (tester) async {
    await pump(tester, DateTime.utc(2026, 11, 23, 4));
    expect(enabled(tester, 'activity-day0'), isFalse);
    expect(enabled(tester, 'activity-day1'), isFalse);
    expect(enabled(tester, 'activity-onsite_registration'), isFalse);

    await pump(tester, DateTime.utc(2026, 11, 23, 4), preview: true);
    expect(enabled(tester, 'activity-day0'), isTrue);
    expect(enabled(tester, 'activity-day1'), isTrue);
    expect(enabled(tester, 'activity-day2'), isTrue);
    expect(enabled(tester, 'activity-day3'), isTrue);
    expect(enabled(tester, 'activity-onsite_registration'), isTrue);
  });
}
