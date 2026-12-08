class AttendanceRecordDecision {
  const AttendanceRecordDecision({required this.status, required this.alreadyRecorded});

  final int status;
  final bool alreadyRecorded;
}

/// First insert is a new mark. A unique violation is "already recorded".
/// Anyone who is not an organiser is rejected.
AttendanceRecordDecision decideAttendanceRecord({required bool isAdmin, required bool duplicate}) {
  if (!isAdmin) {
    return const AttendanceRecordDecision(status: 403, alreadyRecorded: false);
  }
  if (duplicate) {
    return const AttendanceRecordDecision(status: 200, alreadyRecorded: true);
  }
  return const AttendanceRecordDecision(status: 200, alreadyRecorded: false);
}

Map<String, int> countsByActivity(Iterable<String> activities) {
  final counts = <String, int>{};
  for (final activity in activities) {
    counts[activity] = (counts[activity] ?? 0) + 1;
  }
  return counts;
}
