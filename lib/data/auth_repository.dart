import 'package:supabase_flutter/supabase_flutter.dart';

import '../config.dart';
import '../domain/qr_payload.dart';

class AuthRepository {
  AuthRepository(this._client);

  final SupabaseClient _client;

  Future<void> signInWithParticipantCode(String raw) async {
    final code = QrPayload.participantCode(raw);
    if (code == null) {
      throw AppFailure('Enter your registration number, like 18SEE-4821.');
    }
    try {
      final response = await _client.functions.invoke('attendee-login', body: {'code': code});
      final data = response.data;
      if (data is! Map) throw AppFailure('That registration number was not recognised.');
      final refresh = data['refresh_token'];
      final access = data['access_token'];
      if (refresh is! String || refresh.isEmpty) {
        throw AppFailure('That registration number was not recognised.');
      }
      await _client.auth.setSession(refresh, accessToken: access is String ? access : null);
    } on FunctionException catch (error) {
      throw AppFailure(_functionMessage(error));
    } on AuthException catch (error) {
      throw AppFailure(error.message);
    }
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
