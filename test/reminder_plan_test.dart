import 'package:flutter_test/flutter_test.dart';
import 'package:see_app/domain/programme.dart';
import 'package:see_app/domain/reminder_plan.dart';

void main() {
  test('planReminders gives starred sessions a 15-minute lead and meals 30-minute lead', () {
    final now = DateTime.utc(2026, 12, 10, 6, 0);
    final sessions = [
      ProgrammeSession(
        id: 'pl-1',
        title: 'PL 1 · Seismic Zonation',
        track: 'Plenary Session – I',
        room: 'CBRI Auditorium',
        startsAt: DateTime.utc(2026, 12, 10, 7, 0),
        endsAt: DateTime.utc(2026, 12, 10, 8, 0),
        dayKey: '2026-12-10',
        sortOrder: 41,
        published: true,
      ),
      ProgrammeSession(
        id: 'lunch',
        title: 'Lunch',
        track: 'Meal',
        room: '',
        startsAt: DateTime.utc(2026, 12, 10, 8, 15),
        endsAt: DateTime.utc(2026, 12, 10, 9, 15),
        dayKey: '2026-12-10',
        sortOrder: 50,
        published: true,
      ),
    ];

    final plan = planReminders(sessions, now, starredIds: {'pl-1'});
    expect(plan.length, 2);

    expect(plan[0].title, 'Starred: PL 1 · Seismic Zonation');
    expect(plan[0].when, DateTime.utc(2026, 12, 10, 6, 45));
    expect(plan[0].body, contains('15 minutes'));
    expect(plan[0].body, contains('CBRI Auditorium'));

    expect(plan[1].title, 'Meal: Lunch');
    expect(plan[1].when, DateTime.utc(2026, 12, 10, 7, 45));
    expect(plan[1].body, contains('30 minutes'));
  });
}
