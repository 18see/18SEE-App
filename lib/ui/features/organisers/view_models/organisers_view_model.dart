import 'package:flutter/foundation.dart';

import '../../../../config.dart';
import '../../../../data/conference_repository.dart';
import '../../../../domain/qr_payload.dart';
import '../../../../domain/records.dart';

class OrganisersViewModel extends ChangeNotifier {
  OrganisersViewModel(this._repository);

  final ConferenceRepository _repository;

  List<AppOrganiser> people = const [];
  bool loading = true;
  bool saving = false;
  bool lookingUpOtp = false;
  String? error;
  String? notice;
  OtpLookupResult? latestOtp;

  Future<void> load() async {
    try {
      people = await _repository.organiserAllowlist();
      error = null;
    } catch (_) {
      error = 'Organisers could not be loaded.';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  Future<bool> lookupOtp(String code) async {
    final participantCode = QrPayload.participantCode(code);
    if (participantCode == null) {
      error = 'Enter a registration number, like 18SEE-4821.';
      notice = null;
      latestOtp = null;
      notifyListeners();
      return false;
    }
    lookingUpOtp = true;
    error = null;
    notice = null;
    latestOtp = null;
    notifyListeners();
    try {
      latestOtp = await _repository.lookupLatestOtp(participantCode);
      return true;
    } on AppFailure catch (failure) {
      error = failure.message;
      return false;
    } catch (_) {
      error = 'The sign-in code could not be looked up.';
      return false;
    } finally {
      lookingUpOtp = false;
      notifyListeners();
    }
  }

  Future<bool> saveSignInEmail({required String code, required String email}) {
    final participantCode = QrPayload.participantCode(code);
    final address = email.trim().toLowerCase();
    if (participantCode == null || !address.contains('@')) {
      error = 'Enter a registration number and an email address.';
      notice = null;
      notifyListeners();
      return Future.value(false);
    }
    return _save(() async {
      await _repository.setSignInEmail(participantCode: participantCode, email: address);
      notice = 'Sign-in email saved for $participantCode.';
    });
  }

  Future<bool> grant({required String code, required String email, required bool canManageAdmins}) {
    final participantCode = QrPayload.participantCode(code);
    final address = email.trim().toLowerCase();
    if (participantCode == null || !address.contains('@')) {
      error = 'Enter a registration number and an email address.';
      notice = null;
      notifyListeners();
      return Future.value(false);
    }
    return _save(() async {
      await _repository.grantOrganiser(
        participantCode: participantCode,
        email: address,
        canManageAdmins: canManageAdmins,
      );
      notice = 'Organiser access saved for $participantCode.';
    });
  }

  Future<bool> attachCertificate({required String code, required Uint8List bytes}) {
    final participantCode = QrPayload.participantCode(code);
    if (participantCode == null || bytes.isEmpty) {
      error = 'Enter a registration number and choose a PDF.';
      notice = null;
      notifyListeners();
      return Future.value(false);
    }
    return _save(() async {
      await _repository.attachCertificate(participantCode: participantCode, bytes: bytes);
      notice = 'Certificate saved for $participantCode.';
    });
  }

  Future<bool> revoke(String participantCode) {
    return _save(() async {
      await _repository.revokeOrganiser(participantCode);
      notice = 'Organiser access removed for $participantCode.';
    });
  }

  Future<bool> _save(Future<void> Function() action) async {
    saving = true;
    error = null;
    notice = null;
    notifyListeners();
    try {
      await action();
      await load();
      return true;
    } on AppFailure catch (failure) {
      error = failure.message;
      return false;
    } catch (_) {
      error = 'The change could not be saved.';
      return false;
    } finally {
      saving = false;
      notifyListeners();
    }
  }
}
