import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../domain/qr_payload.dart';

class AttendeeLoginChallenge {
  const AttendeeLoginChallenge({required this.emailHint});

  final String emailHint;
}

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  /// Returns a challenge when the server wants an email code. Returns null
  /// when a session was already stored.
  Future<AttendeeLoginChallenge?> startAttendeeLogin(String raw) async {
    final code = QrPayload.participantCode(raw);
    if (code == null) {
      throw AppFailure('Enter your registration number, like 18SEE-4821.');
    }
    final data = await _invokeLogin({'code': code});
    if (data['otp_required'] == true) {
      final hint = data['email_hint'];
      return AttendeeLoginChallenge(emailHint: hint is String && hint.isNotEmpty ? hint : 'your email');
    }
    await _storeSession(data);
    return null;
  }

  Future<void> verifyAttendeeOtp({required String code, required String otp}) async {
    final normalised = QrPayload.participantCode(code);
    final trimmed = otp.trim();
    if (normalised == null || trimmed.isEmpty) {
      throw AppFailure('The email code is not correct.');
    }
    final data = await _invokeLogin({'code': normalised, 'otp': trimmed});
    await _storeSession(data);
  }

  Future<Map<dynamic, dynamic>> _invokeLogin(Map<String, String> body) async {
    try {
      final response = await _client.functions.invoke('attendee-login', body: body);
      final data = response.data;
      if (data is! Map) throw AppFailure('That registration number was not recognised.');
      return data;
    } on FunctionException catch (error) {
      throw AppFailure(_functionMessage(error));
    } on AuthException catch (error) {
      throw AppFailure(error.message);
    }
  }

  Future<void> _storeSession(Map<dynamic, dynamic> data) async {
    final refresh = data['refresh_token'];
    final access = data['access_token'];
    if (refresh is! String || refresh.isEmpty) {
      throw AppFailure('That registration number was not recognised.');
    }
    await _client.auth.setSession(refresh, accessToken: access is String ? access : null);
  }

  Future<void> signInOrganiser({required String email, required String password}) async {
    final trimmed = email.trim();
    if (!trimmed.contains('@') || password.isEmpty) {
      throw AppFailure('Enter the organiser email and password.');
    }
    try {
      await _client.auth.signInWithPassword(email: trimmed, password: password);
    } on AuthException catch (error) {
      throw AppFailure(error.message);
    }
  }

  Future<void> signOut() => _client.auth.signOut();

  String _functionMessage(FunctionException error) {
    final details = error.details;
    if (details is Map && details['error'] is String) return details['error'] as String;
    if (error.status == 429) return 'Too many attempts. Wait a few minutes and try again.';
    return 'That registration number was not recognised.';
  }
}
