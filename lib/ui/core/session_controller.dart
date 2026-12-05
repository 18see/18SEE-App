import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SessionController extends ChangeNotifier {
  SessionController(this._client) {
    _user = _client.auth.currentUser;
    _subscription = _client.auth.onAuthStateChange.listen((state) {
      _user = state.session?.user;
      notifyListeners();
    });
  }

  final SupabaseClient _client;
  late final StreamSubscription<AuthState> _subscription;
  User? _user;

  User? get user => _user;
  bool get isSignedIn => _user != null;
  String get role => _user?.appMetadata['role'] as String? ?? '';
  bool get isAdmin => role == 'admin';
  bool get isAttendee => role == 'attendee';

  bool get canManageAdmins {
    final value = _user?.appMetadata['can_manage_admins'];
    return value == true || value == 'true';
  }

  String? get registrationId {
    final value = _user?.appMetadata['registration_id'];
    return value is String && value.isNotEmpty ? value : null;
  }

  String? get userId => _user?.id;

  @override
  void dispose() {
    _subscription.cancel();
    super.dispose();
  }
}
