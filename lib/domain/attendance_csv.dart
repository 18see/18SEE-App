import 'conference_calendar.dart';

class AttendanceExportRow {
  const AttendanceExportRow({
    required this.activity,
    required this.person,
    required this.name,
    required this.participantCode,
    required this.badgeName,
    required this.affiliation,
    required this.category,
    required this.scannedAt,
    required this.scannedBy,
  });

  final ScanActivity activity;
  final ScanPerson person;
  final String name;
  final String participantCode;
  final String badgeName;
  final String affiliation;
  final String category;
  final DateTime scannedAt;
  final String scannedBy;
}

class AttendanceCsvFile {
  const AttendanceCsvFile({required this.fileName, required this.contents});

  final String fileName;
  final String contents;
}

/// One CSV file per activity that has rows, ordered by [ScanActivity] index.
List<AttendanceCsvFile> attendanceCsvFiles(List<AttendanceExportRow> rows) {
  final byActivity = <ScanActivity, List<AttendanceExportRow>>{};
  for (final row in rows) {
    (byActivity[row.activity] ??= []).add(row);
  }
  final files = <AttendanceCsvFile>[];
  for (final activity in ScanActivity.values) {
    final group = byActivity[activity];
    if (group == null || group.isEmpty) continue;
    files.add(
      AttendanceCsvFile(
        fileName: '18see-${activity.storageValue.replaceAll('_', '-')}.csv',
        contents: attendanceCsv(group),
      ),
    );
  }
  return files;
}

String attendanceCsv(List<AttendanceExportRow> rows) {
  final sorted = [...rows]..sort((left, right) {
      final activity = left.activity.index.compareTo(right.activity.index);
      if (activity != 0) return activity;
      return left.name.toLowerCase().compareTo(right.name.toLowerCase());
    });
  final lines = <String>[
    [
      'Activity',
      'Person',
      'Name',
      'Participant code',
      'Badge name',
      'Affiliation',
      'Category',
      'Scanned at',
      'Scanned by',
    ].map(_csvCell).join(','),
    for (final row in sorted)
      [
        row.activity.label,
        row.person.label,
        row.name,
        row.participantCode,
        row.badgeName,
        row.affiliation,
        row.category,
        row.scannedAt.toIso8601String(),
        row.scannedBy,
      ].map(_csvCell).join(','),
  ];
  return '${lines.join('\n')}\n';
}

String _csvCell(String value) {
  if (value.contains(',') || value.contains('"') || value.contains('\n')) {
    return '"${value.replaceAll('"', '""')}"';
  }
  return value;
}
