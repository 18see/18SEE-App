import 'programme.dart';

class PlannedReminder {
  const PlannedReminder({required this.id, required this.title, required this.body, required this.when});

  final int id;
  final String title;
  final String body;
  final DateTime when;
}

bool isMealSession(ProgrammeSession session) {
  final text = '${session.title} ${session.track}'.toLowerCase();
  return text.contains('lunch') || text.contains('dinner') || text.contains('meal');
}

/// Local reminders 30 minutes before each future published session, including meals.
List<PlannedReminder> planReminders(
  List<ProgrammeSession> sessions,
  DateTime clock, {
  Duration lead = const Duration(minutes: 30),
}) {
  final now = clock.toUtc();
  final planned = <PlannedReminder>[];
  for (final session in sessions) {
    if (!session.published) continue;
    final when = session.startsAt.toUtc().subtract(lead);
    if (!when.isAfter(now)) continue;
    final meal = isMealSession(session);
    planned.add(
      PlannedReminder(
        id: session.id.hashCode & 0x7fffffff,
        title: meal ? 'Meal: ${session.title}' : session.title,
        body: meal ? 'Starts in 30 minutes.' : 'Session starts in 30 minutes.',
        when: when,
      ),
    );
  }
  planned.sort((a, b) => a.when.compareTo(b.when));
  return planned;
}
