import 'package:flutter_test/flutter_test.dart';
import 'package:see_app/domain/attendance_csv.dart';
import 'package:see_app/domain/conference_calendar.dart';

void main() {
  AttendanceExportRow row({
    required ScanActivity activity,
    required String name,
    required String code,
  }) {
    return AttendanceExportRow(
      activity: activity,
      person: ScanPerson.participant,
      name: name,
      participantCode: code,
      badgeName: name,
      affiliation: 'IITR',
      category: 'Delegate',
      scannedAt: DateTime.utc(2026, 12, 11, 10),
      scannedBy: 'Organiser',
    );
  }

  test('attendanceCsvFiles emits one complete CSV per activity', () {
    final files = attendanceCsvFiles([
      row(activity: ScanActivity.certificate, name: 'Zed', code: '18SEE-0002'),
      row(activity: ScanActivity.pendrive, name: 'Ann', code: '18SEE-0001'),
      row(activity: ScanActivity.certificate, name: 'Ann', code: '18SEE-0001'),
      row(activity: ScanActivity.pendrive, name: 'Bob', code: '18SEE-0003'),
    ]);

    expect(files.map((file) => file.fileName).toList(), [
      '18see-pendrive.csv',
      '18see-certificate.csv',
    ]);

    expect(files[0].contents.split('\n').where((line) => line.isNotEmpty).length, 3);
    expect(files[0].contents, contains('Ann'));
    expect(files[0].contents, contains('Bob'));
    expect(files[0].contents, isNot(contains('Zed')));

    expect(files[1].contents.split('\n').where((line) => line.isNotEmpty).length, 3);
    expect(files[1].contents, contains('Ann'));
    expect(files[1].contents, contains('Zed'));
    expect(files[1].contents, isNot(contains('Bob')));
  });

  test('attendanceCsvFiles skips activities with no rows', () {
    final files = attendanceCsvFiles([
      row(activity: ScanActivity.onsiteRegistration, name: 'Ann', code: '18SEE-0001'),
    ]);
    expect(files, hasLength(1));
    expect(files.single.fileName, '18see-onsite-registration.csv');
  });
}
