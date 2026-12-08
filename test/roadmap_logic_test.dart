import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:see_app/domain/attendance_record.dart';
import 'package:see_app/domain/attendee_login_policy.dart';
import 'package:see_app/domain/certificate_access.dart';
import 'package:see_app/domain/content.dart';
import 'package:see_app/domain/device_token_policy.dart';
import 'package:see_app/domain/programme.dart';
import 'package:see_app/domain/reminder_plan.dart';
import 'package:see_app/domain/session_cap.dart';

void main() {
  test('session phase follows the clock', () {
    final start = DateTime.utc(2026, 12, 10, 4);
    final end = DateTime.utc(2026, 12, 10, 5);
    expect(sessionPhase(start, end, DateTime.utc(2026, 12, 10, 3, 59)), SessionPhase.upcoming);
    expect(sessionPhase(start, end, DateTime.utc(2026, 12, 10, 4)), SessionPhase.live);
    expect(sessionPhase(start, end, DateTime.utc(2026, 12, 10, 4, 59)), SessionPhase.live);
    expect(sessionPhase(start, end, DateTime.utc(2026, 12, 10, 5)), SessionPhase.done);
  });

  test('reminders skip the past and keep meals', () {
    final clock = DateTime.utc(2026, 12, 10, 3);
    final plan = planReminders([
      ProgrammeSession(
        id: 'lunch',
        title: 'Lunch',
        track: 'Meal',
        room: 'Hall',
        startsAt: DateTime.utc(2026, 12, 10, 6, 30),
        endsAt: DateTime.utc(2026, 12, 10, 7, 30),
        dayKey: '2026-12-10',
        sortOrder: 1,
        published: true,
      ),
      ProgrammeSession(
        id: 'past',
        title: 'Past talk',
        track: 'Technical',
        room: 'Hall',
        startsAt: DateTime.utc(2026, 12, 10, 2),
        endsAt: DateTime.utc(2026, 12, 10, 2, 30),
        dayKey: '2026-12-10',
        sortOrder: 0,
        published: true,
      ),
    ], clock);
    expect(plan, hasLength(1));
    expect(plan.single.title, 'Meal: Lunch');
    expect(plan.single.when, DateTime.utc(2026, 12, 10, 6));
  });

  test('certificate access checks the author and the campus network', () {
    const allow = ['10.0.0.0/8'];
    final stranger = decideCertificate(
      signedIn: true,
      presentingAuthor: false,
      clientIp: '10.2.3.4',
      allowlist: allow,
    );
    final away = decideCertificate(
      signedIn: true,
      presentingAuthor: true,
      clientIp: '8.8.8.8',
      allowlist: allow,
    );
    final onCampus = decideCertificate(
      signedIn: true,
      presentingAuthor: true,
      clientIp: '10.2.3.4',
      allowlist: allow,
    );
    expect(stranger.status, 403);
    expect(away.status, 403);
    expect(away.message, certificateWifiMessage);
    expect(onCampus.allowed, isTrue);
    expect(onCampus.status, 200);
    expect(ipAllowed('172.16.0.5', ['172.16.0.5']), isTrue);
    expect(ipAllowed('103.37.200.16', ['103.37.200.0/23']), isTrue);
    expect(ipAllowed('103.37.201.255', ['103.37.200.0/23']), isTrue);
    expect(ipAllowed('8.8.8.8', ['103.37.200.0/23']), isFalse);
  });

  test('a third device revokes the oldest session', () {
    final older = DeviceSession(id: 'old', startedAt: DateTime.utc(2026, 1, 1));
    final newer = DeviceSession(id: 'newer', startedAt: DateTime.utc(2026, 1, 2));
    final first = admitDevice([older], limit: 2);
    expect(first.accepted, isTrue);
    expect(first.revokeIds, isEmpty);
    final third = admitDevice([older, newer], limit: 2);
    expect(third.accepted, isTrue);
    expect(third.revokeIds, ['old']);
  });

  test('login OTP path hides a missing email and only the allowlist is admin', () {
    final bad = startAttendeeLogin(wellFormed: false, hasEmail: true);
    final missingEmail = startAttendeeLogin(wellFormed: true, hasEmail: false);
    expect(bad.error, unrecognisedRegistration);
    expect(missingEmail.error, bad.error);
    expect(missingEmail.otpRequired, isFalse);
    expect(startAttendeeLogin(wellFormed: true, hasEmail: true).otpRequired, isTrue);
    expect(checkEmailOtp(matches: false, expired: false).issueTokens, isFalse);
    expect(checkEmailOtp(matches: true, expired: true).issueTokens, isFalse);
    expect(checkEmailOtp(matches: true, expired: false).issueTokens, isTrue);

    final match = organiserAccess(
      registrationEmail: 'DarshanThakare05@gmail.com',
      allowlistEmail: 'darshanthakare05@gmail.com',
      allowlistCanManage: true,
    );
    expect(match.admin, isTrue);
    expect(match.canManageAdmins, isTrue);
    final otherAddress = organiserAccess(
      registrationEmail: 'someone@example.com',
      allowlistEmail: 'darshanthakare05@gmail.com',
      allowlistCanManage: true,
    );
    expect(otherAddress.admin, isFalse);
    final notListed = organiserAccess(
      registrationEmail: 'someone@example.com',
      allowlistEmail: null,
      allowlistCanManage: false,
    );
    expect(notListed.admin, isFalse);
    expect(notListed.canManageAdmins, isFalse);
  });

  test('attendance record rejects non-admins and reports duplicates', () {
    expect(decideAttendanceRecord(isAdmin: false, duplicate: false).status, 403);
    final first = decideAttendanceRecord(isAdmin: true, duplicate: false);
    expect(first.status, 200);
    expect(first.alreadyRecorded, isFalse);
    expect(decideAttendanceRecord(isAdmin: true, duplicate: true).alreadyRecorded, isTrue);
    expect(countsByActivity(['day1', 'day1', 'onsite_registration']), {'day1': 2, 'onsite_registration': 1});
  });

  test('capacity remaining follows the board formula', () {
    expect(remainingSlots(capacity: 100, registered: 40), 60);
    expect(remainingSlots(capacity: 10, registered: 10), 0);
    expect(remainingSlots(capacity: 0, registered: 4), 0);
    expect(remainingSlots(capacity: 5, registered: 8), 0);
  });

  test('device tokens are stored only for a signed-in user', () {
    expect(shouldStoreDeviceToken(signedIn: false, token: 'abc'), isFalse);
    expect(shouldStoreDeviceToken(signedIn: true, token: '  '), isFalse);
    expect(shouldStoreDeviceToken(signedIn: true, token: 'token'), isTrue);
  });

  test('roadmap migration does not delete registrations', () {
    final sql = File('supabase/migrations/20261206120000_conference_content.sql').readAsStringSync().toLowerCase();
    expect(sql.contains('delete from public.registrations'), isFalse);
    expect(sql.contains('drop table public.registrations'), isFalse);
    expect(sql.contains('truncate'), isFalse);
    expect(sql.contains('registration_capacity_board'), isTrue);
    expect(sql.contains('details_verified'), isTrue);
  });
}
