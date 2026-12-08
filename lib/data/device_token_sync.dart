import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/device_token_policy.dart';
import 'conference_repository.dart';
import 'reminder_scheduler.dart';

/// Saves an FCM token only while someone is signed in, and schedules the
/// local meal and session reminders from the published programme.
class DeviceTokenSync {
  DeviceTokenSync(this._repository);

  /// Kept for the life of the process so token refresh stays subscribed.
  static DeviceTokenSync? retained;

  final ConferenceRepository _repository;
  StreamSubscription<String>? _refresh;
  StreamSubscription<AuthState>? _auth;

  static Future<bool> startFirebase() async {
    if (kIsWeb) return false;
    if (defaultTargetPlatform != TargetPlatform.android && defaultTargetPlatform != TargetPlatform.iOS) {
      return false;
    }
    try {
      await Firebase.initializeApp();
      return true;
    } catch (error, stack) {
      debugPrint('Firebase did not start: $error\n$stack');
      return false;
    }
  }

  void listen(SupabaseClient client) {
    if (Firebase.apps.isEmpty) return;
    retained = this;
    final messaging = FirebaseMessaging.instance;
    // onRegistered reports the installation id. The value stored for a later
    // push is the FCM registration token.
    // ignore: deprecated_member_use
    _refresh = messaging.onTokenRefresh.listen((token) {
      _store(client.auth.currentUser?.id, token);
    });
    _auth = client.auth.onAuthStateChange.listen((state) async {
      final user = state.session?.user;
      if (user == null) return;
      await _prepare(messaging, user.id);
    });
    final current = client.auth.currentUser;
    if (current != null) {
      _prepare(messaging, current.id);
    }
  }

  Future<void> _prepare(FirebaseMessaging messaging, String userId) async {
    try {
      await messaging.requestPermission(alert: true, badge: false, sound: true);
    } catch (error, stack) {
      debugPrint('Notification permission was not granted: $error\n$stack');
    }
    try {
      // ignore: deprecated_member_use
      await _store(userId, await messaging.getToken());
    } catch (error, stack) {
      debugPrint('Device token was not read: $error\n$stack');
    }
    try {
      final sessions = await _repository.publishedSessions();
      await ReminderScheduler.instance.reschedule(sessions);
    } catch (error, stack) {
      debugPrint('Reminders were not scheduled: $error\n$stack');
    }
  }

  Future<void> _store(String? userId, String? token) async {
    if (!shouldStoreDeviceToken(signedIn: userId != null && userId.isNotEmpty, token: token)) return;
    try {
      await _repository.saveDeviceToken(
        userId: userId,
        token: token!,
        platform: defaultTargetPlatform == TargetPlatform.iOS ? 'ios' : 'android',
      );
    } catch (error, stack) {
      debugPrint('Device token was not saved: $error\n$stack');
    }
  }

  void dispose() {
    _refresh?.cancel();
    _auth?.cancel();
  }
}
