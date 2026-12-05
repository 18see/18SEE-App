import 'package:flutter/foundation.dart';

import '../../../../config.dart';
import '../../../../domain/qr_payload.dart';

enum LoginDoor { participant, organiser }

class LoginViewModel extends ChangeNotifier {
  LoginViewModel({
    required Future<void> Function(String code) signInWithCode,
    required Future<void> Function({required String email, required String password}) signInOrganiser,
  })  : _signInWithCode = signInWithCode,
        _signInOrganiser = signInOrganiser;

  final Future<void> Function(String code) _signInWithCode;
  final Future<void> Function({required String email, required String password}) _signInOrganiser;

  LoginDoor door = LoginDoor.participant;
  bool submitting = false;
  String? error;

  void choose(LoginDoor value) {
    if (door == value) return;
    door = value;
    error = null;
    notifyListeners();
  }

  Future<bool> signInParticipant(String raw) {
    final code = QrPayload.participantCode(raw);
    if (code == null) {
      error = 'Enter your registration number, like 18SEE-4821.';
      notifyListeners();
      return Future.value(false);
    }
    return _run(() => _signInWithCode(code));
  }

  Future<bool> signInOrganiser({required String email, required String password}) {
    return _run(() => _signInOrganiser(email: email, password: password));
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
      error = 'Sign-in did not complete. Try again.';
      return false;
    } finally {
      submitting = false;
      notifyListeners();
    }
  }
}
