import 'package:flutter/foundation.dart';
import 'package:intl/intl.dart';

import '../../../../config.dart';
import '../../../../data/conference_repository.dart';
import '../../../../domain/conference_calendar.dart';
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
  final _time = DateFormat('d MMM, h:mm a');

  ScanActivity activity = ScanActivity.onsiteRegistration;
  bool preview = false;
  bool working = false;
  RegistrationProfile? profile;
  QrPayload? payload;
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
    notifyListeners();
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
    notifyListeners();
    final current = profile;
    if (current != null) _loadMarks(current.id);
  }

  /// Returns true when the text contains a valid 18SEE code shape.
  Future<bool> lookup(String raw) async {
    final parsed = QrPayload.tryParse(raw);
    if (parsed == null) {
      final sample = QrPayload.clipRaw(raw);
      error = sample.isEmpty
          ? 'That QR code is not an 18SEE registration number.'
          : 'That QR code is not an 18SEE registration number. Read: $sample';
      profile = null;
      notifyListeners();
      return false;
    }
    if (!ConferenceCalendar.isEnabled(activity, now, preview: preview)) {
      error = '${activity.label} is not open today.';
      notifyListeners();
      return true;
    }
    working = true;
    error = null;
    alert = null;
    notifyListeners();
    try {
      final found = await _repository.registrationByCode(parsed.code);
      if (found == null || !found.detailsVerified) {
        profile = null;
        error = 'That registration number was not recognised.';
        return true;
      }
      if (parsed.spouse && !found.hasSpouse) {
        profile = null;
        error = 'This registration has no spouse.';
        return true;
      }
      profile = found;
      payload = parsed;
      await _loadMarks(found.id);
      final existing = marks[parsed.spouse ? ScanPerson.spouse : ScanPerson.participant];
      if (existing != null) {
        alert = _alert(found, existing);
      }
      return true;
    } catch (_) {
      error = 'The registration could not be opened.';
      return true;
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
    } catch (_) {
      error = 'The scan could not be saved.';
    } finally {
      working = false;
      notifyListeners();
    }
  }

  Future<String?> exportCsv() async {
    try {
      final recorded = await _repository.scans();
      final people = await _repository.registrationsByIds(recorded.map((scan) => scan.registrationId));
      return await _repository.exportCsv(recorded, people, organiserNames);
    } catch (_) {
      error = 'The attendance list could not be prepared.';
      notifyListeners();
      return null;
    }
  }

  PersonMark? markFor(ScanPerson person) {
    final current = profile;
    if (current == null) return null;
    if (person == ScanPerson.spouse && !current.hasSpouse) return null;
    final scan = marks[person];
    return PersonMark(
      name: current.displayName(person),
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

  String _alert(RegistrationProfile person, AttendanceScan scan) {
    final who = organiserNames[scan.scannedBy] ?? 'an organiser';
    return '${person.displayName(scan.person)} was already scanned at ${_time.format(scan.scannedAt)} by $who.';
  }
}
