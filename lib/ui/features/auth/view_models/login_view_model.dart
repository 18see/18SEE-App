import 'package:flutter/foundation.dart';

import '../../../../config.dart';
import '../../../../data/auth_repository.dart';
import '../../../../domain/qr_payload.dart';

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({
    required Future<AttendeeLoginChallenge?> Function(String code) signInWithCode,
    required Future<void> Function({required String code, required String otp}) verifyOtp,
  })  : _signInWithCode = signInWithCode,
        _verifyOtp = verifyOtp;

  static const invalidCode = 'invalid_code';
  static const signInFailed = 'sign_in_failed';

  final Future<AttendeeLoginChallenge?> Function(String code) _signInWithCode;
  final Future<void> Function({required String code, required String otp}) _verifyOtp;

  bool submitting = false;
  String? pendingCode;
  String? emailHint;
  String? error;

  bool get awaitingOtp => pendingCode != null;

  void clearOtp() {
    pendingCode = null;
    emailHint = null;
    error = null;
    notifyListeners();
  }

  Future<bool> signInParticipant(String raw) {
    final code = QrPayload.participantCode(raw);
    if (code == null) {
      error = invalidCode;
      notifyListeners();
      return Future.value(false);
    }
    return _run(() async {
      final challenge = await _signInWithCode(code);
      if (challenge != null) {
        pendingCode = code;
        emailHint = challenge.emailHint;
      }
    });
  }

  Future<bool> submitOtp(String otp) {
    final code = pendingCode;
    if (code == null) return Future.value(false);
    return _run(() => _verifyOtp(code: code, otp: otp));
  }

  Future<bool> _run(Future<void> Function() action) async {
    submitting = true;
    error = null;
    notifyListeners();
    try {
      await action();
      return true;
    } on AppFailure catch (failure) {
      error = failure.message;
      return false;
    } catch (_) {
      error = signInFailed;
      return false;
    } finally {
      submitting = false;
      notifyListeners();
    }
  }
}
