import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../../config.dart';
import '../../../../data/conference_repository.dart';
import '../../../../domain/attendance_csv.dart';
import '../../../../domain/conference_calendar.dart';
import '../../../core/attendance_count_board.dart';
import '../../../../domain/qr_payload.dart';
import '../../../../domain/records.dart';
import '../views/scan_result_card.dart';

class ScanViewModel extends ChangeNotifier {
  ScanViewModel({
    required ConferenceRepository repository,
    required this.organiserId,
    DateTime Function()? clock,
  })  : _repository = repository,
        _clock = clock ?? DateTime.now;

  final ConferenceRepository _repository;
  final String? organiserId;
  final DateTime Function() _clock;
  final countsBoard = AttendanceCountBoard();
  final _time = DateFormat('d MMM, h:mm a');
  RealtimeChannel? _countsChannel;

  ScanActivity activity = ScanActivity.onsiteRegistration;
  bool preview = false;
  bool working = false;
  RegistrationProfile? profile;
  QrPayload? payload;
  CouponRedemptionResult? couponResult;
  Map<ScanPerson, AttendanceScan> marks = {};
  Map<String, String> organiserNames = {};
  String? alert;
  String? error;

  DateTime get now => _clock();

  Future<void> loadSettings() async {
    try {
      preview = await _repository.attendancePreview();
      final organisers = await _repository.organisers();
      organiserNames = {for (final person in organisers) person.userId: person.fullName};
    } catch (_) {
      preview = false;
    }
    await refreshCounts();
    _countsChannel ??= _repository.watchAttendance(() {
      refreshCounts();
    });
    notifyListeners();
  }

  Future<void> refreshCounts() async {
    try {
      countsBoard.apply(await _repository.attendanceCounts(), _clock());
    } catch (_) {}
  }

  Future<void> setPreview(bool value) async {
    preview = value;
    notifyListeners();
    try {
      await _repository.setAttendancePreview(value);
    } on AppFailure catch (failure) {
      error = failure.message;
      preview = !value;
      notifyListeners();
    }
  }

  void chooseActivity(ScanActivity value) {
    if (!ConferenceCalendar.isEnabled(value, now, preview: preview)) return;
    activity = value;
    alert = null;
    couponResult = null;
    notifyListeners();
    final current = profile;
    if (current != null) {
      _loadMarks(current.id).then((_) {
        final existing = marks[ScanPerson.participant];
        alert = existing == null ? null : _alert(current, existing);
        notifyListeners();
      });
    }
  }

  /// Returns true when the server accepted the scan text (or calendar blocked it).
  Future<bool> lookup(String raw) async {
    if (raw.trim().isEmpty) {
      error = 'That QR code is not an 18SEE registration number or meal coupon.';
      profile = null;
      payload = null;
      couponResult = null;
      notifyListeners();
      return false;
    }
    if (!ConferenceCalendar.isEnabled(activity, now, preview: preview)) {
      error = '${activity.label} is not open today.';
      notifyListeners();
      return true;
    }

    final coupon = CouponPayload.tryParse(raw);
    if (coupon != null) {
      profile = null;
      payload = null;
      marks = {};
      alert = null;
      couponResult = null;
      if (!activity.isMeal) {
        error = 'Select a meal (Breakfast, Lunch, Dinner, or Banquet Dinner) before scanning a meal coupon.';
        notifyListeners();
        return true;
      }
      if (coupon.activity != activity) {
        error = 'This coupon is for ${coupon.activity.label}, not ${activity.label}.';
        notifyListeners();
        return true;
      }
      working = true;
      error = null;
      notifyListeners();
      try {
        couponResult = await _repository.lookupCoupon(code: coupon.code, activity: activity);
        return true;
      } on AppFailure catch (failure) {
        error = failure.message;
        return true;
      } catch (_) {
        error = 'The meal coupon could not be checked.';
        return true;
      } finally {
        working = false;
        notifyListeners();
      }
    }

    working = true;
    error = null;
    alert = null;
    couponResult = null;
    notifyListeners();
    try {
      final found = await _repository.lookupScanRaw(raw);
      profile = found.profile;
      payload = QrPayload(code: found.code);
      await _loadMarks(found.profile.id);
      final existing = marks[ScanPerson.participant];
      if (existing != null) {
        alert = _alert(found.profile, existing);
      }
      return true;
    } on AppFailure catch (failure) {
      profile = null;
      payload = null;
      error = failure.message;
      return false;
    } catch (_) {
      profile = null;
      payload = null;
      error = 'The registration could not be opened.';
      return true;
    } finally {
      working = false;
      notifyListeners();
    }
  }

  Future<void> redeemActiveCoupon() async {
    final current = couponResult;
    if (current == null || current.status != CouponStatus.valid || working) return;
    working = true;
    error = null;
    notifyListeners();
    try {
      couponResult = await _repository.redeemCoupon(code: current.code, activity: activity);
    } on AppFailure catch (failure) {
      error = failure.message;
    } catch (_) {
      error = 'The meal coupon could not be redeemed.';
    } finally {
      working = false;
      notifyListeners();
    }
  }

  Future<void> mark(ScanPerson person) async {
    final current = profile;
    final organiser = organiserId;
    if (current == null || organiser == null || marks.containsKey(person)) return;
    working = true;
    notifyListeners();
    try {
      final result = await _repository.recordScan(
        registrationId: current.id,
        person: person,
        activity: activity,
        organiserId: organiser,
      );
      marks = {...marks, person: result.scan};
      alert = result.alreadyRecorded ? _alert(current, result.scan) : null;
      error = null;
      if (result.counts.isNotEmpty) countsBoard.apply(result.counts, _clock());
    } catch (_) {
      error = 'The scan could not be saved.';
    } finally {
      working = false;
      notifyListeners();
    }
  }

  Future<List<AttendanceCsvFile>?> exportCsv() async {
    try {
      final recorded = await _repository.scans();
      final people = await _repository.registrationsByIds(recorded.map((scan) => scan.registrationId));
      final files = await _repository.exportCsv(recorded, people, organiserNames);
      if (files.isEmpty) {
        error = 'No attendance scans to export.';
        notifyListeners();
        return null;
      }
      return files;
    } catch (_) {
      error = 'The attendance list could not be prepared.';
      notifyListeners();
      return null;
    }
  }

  PersonMark? markFor(ScanPerson person) {
    final current = profile;
    if (current == null) return null;
    final scan = marks[person];
    return PersonMark(
      name: current.displayName,
      recorded: scan != null,
      recordedLabel: scan == null ? null : _time.format(scan.scannedAt),
    );
  }

  Future<void> _loadMarks(String registrationId) async {
    final recorded = await _repository.scans();
    marks = {
      for (final scan in recorded)
        if (scan.registrationId == registrationId && scan.activity == activity) scan.person: scan,
    };
  }

  @override
  void dispose() {
    final channel = _countsChannel;
    if (channel != null) {
      _repository.removeChannel(channel);
    }
    countsBoard.dispose();
    super.dispose();
  }

  String _alert(RegistrationProfile person, AttendanceScan scan) {
    final who = organiserNames[scan.scannedBy] ?? 'an organiser';
    if (activity == ScanActivity.pendrive) {
      return '${person.displayName} already received a pendrive at ${_time.format(scan.scannedAt)} (scanned by $who).';
    }
    if (activity == ScanActivity.certificate) {
      return '${person.displayName} already received a certificate at ${_time.format(scan.scannedAt)} (scanned by $who).';
    }
    if (activity.isMeal) {
      return '${person.displayName} already used this QR for ${activity.label} at ${_time.format(scan.scannedAt)} (scanned by $who).';
    }
    return '${person.displayName} was already physically registered at ${_time.format(scan.scannedAt)} by $who.';
  }
}
