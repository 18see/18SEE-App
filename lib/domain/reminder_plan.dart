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

/// Plans local reminders for future published sessions.
/// Starred sessions get a prioritized 15-minute lead; meals and other sessions use [lead] (default 30 min).
List<PlannedReminder> planReminders(
  List<ProgrammeSession> sessions,
  DateTime clock, {
  Duration lead = const Duration(minutes: 30),
  Duration starredLead = const Duration(minutes: 15),
  Set<String> starredIds = const {},
}) {
  final now = clock.toUtc();
  final planned = <PlannedReminder>[];
  for (final session in sessions) {
    if (!session.published) continue;
    final starred = starredIds.contains(session.id);
    final meal = isMealSession(session);
    final effectiveLead = starred ? starredLead : lead;
    final when = session.startsAt.toUtc().subtract(effectiveLead);
    if (!when.isAfter(now)) continue;
    final mins = effectiveLead.inMinutes;
    final roomSuffix = session.room.isNotEmpty ? ' · ${session.room}' : '';
    planned.add(
      PlannedReminder(
        id: session.id.hashCode & 0x7fffffff,
        title: starred
            ? 'Starred: ${session.title}'
            : meal
                ? 'Meal: ${session.title}'
                : session.title,
        body: starred
            ? 'Starts in $mins minutes$roomSuffix.'
            : meal
                ? 'Starts in $mins minutes.'
                : 'Session starts in $mins minutes$roomSuffix.',
        when: when,
      ),
    );
  }
  planned.sort((a, b) => a.when.compareTo(b.when));
  return planned;
}
