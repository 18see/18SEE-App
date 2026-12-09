import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../domain/programme.dart';
import '../domain/reminder_plan.dart';
import 'conference_repository.dart';
import 'star_prefs.dart';
import 'web_notifier.dart';

enum AppAlertKind { announcement, session }

class AppAlert {
  const AppAlert({
    required this.id,
    required this.kind,
    required this.title,
    required this.body,
    required this.createdAt,
    required this.route,
    this.read = false,
  });

  final String id;
  final AppAlertKind kind;
  final String title;
  final String body;
  final DateTime createdAt;
  final String route;
  final bool read;

  AppAlert copyWith({bool? read}) => AppAlert(
    id: id,
    kind: kind,
    title: title,
    body: body,
    createdAt: createdAt,
    route: route,
    read: read ?? this.read,
  );
}

/// Coordinates live announcement alerts and upcoming starred-session reminders
/// across PWA (Web Notifications + in-app banner) and mobile.
class NotificationCenter extends ChangeNotifier {
  NotificationCenter({
    required ConferenceRepository repository,
    required SharedPreferences preferences,
    DateTime Function()? clock,
  }) : _repository = repository,
       _preferences = preferences,
       _clock = clock ?? DateTime.now;

  final ConferenceRepository _repository;
  final SharedPreferences _preferences;
  final DateTime Function() _clock;

  final List<AppAlert> _alerts = [];
  final Set<String> _seenAnnouncementIds = {};
  final Set<String> _firedSessionKeys = {};
  List<ProgrammeSession> _sessions = const [];
  Set<String> _starredIds = {};
  bool _announcementsPrimed = false;
  bool _started = false;
  bool _isAdmin = false;
  RealtimeChannel? _channel;
  Timer? _timer;
  AppAlert? _latestBanner;

  List<AppAlert> get alerts => List.unmodifiable(_alerts);
  int get unreadCount => _alerts.where((a) => !a.read).length;
  AppAlert? get latestBanner => _latestBanner;

  bool get canRequestWebPermission =>
      webNotificationsSupported && webNotificationPermission == 'default';

  String get webPermission => webNotificationPermission;

  Future<void> start({
    required String registrationId,
    required String userId,
    required bool isAdmin,
  }) async {
    _isAdmin = isAdmin;
    if (_started) return;
    _started = true;

    final starOwner = registrationId.isNotEmpty
        ? registrationId
        : (userId.isNotEmpty ? userId : 'local');
    final localStars = await StarPrefs(_preferences, registrationId: starOwner).load();
    _starredIds = {...localStars};

    if (registrationId.isNotEmpty) {
      try {
        final remote = await _repository.starredSessionIds(registrationId);
        _starredIds = {..._starredIds, ...remote};
      } catch (_) {}
    }

    await _loadInitialData();
    _channel ??= _repository.watchAnnouncements(_checkAnnouncements);
    _timer ??= Timer.periodic(const Duration(seconds: 60), (_) => checkUpcomingSessions());
    checkUpcomingSessions();
  }

  void stop() {
    _timer?.cancel();
    _timer = null;
    final channel = _channel;
    _channel = null;
    if (channel != null) _repository.removeChannel(channel);
    _started = false;
    _announcementsPrimed = false;
    _seenAnnouncementIds.clear();
    _firedSessionKeys.clear();
    _alerts.clear();
    _latestBanner = null;
    notifyListeners();
  }

  Future<void> requestBrowserPermission() async {
    await requestWebNotificationPermission();
    notifyListeners();
  }

  void updateStarred(Set<String> starredIds) {
    _starredIds = {...starredIds};
    checkUpcomingSessions();
  }

  void clearBanner() {
    if (_latestBanner == null) return;
    _latestBanner = null;
    notifyListeners();
  }

  void markAllRead() {
    var changed = false;
    for (var i = 0; i < _alerts.length; i++) {
      if (!_alerts[i].read) {
        _alerts[i] = _alerts[i].copyWith(read: true);
        changed = true;
      }
    }
    if (changed) notifyListeners();
  }

  void markRead(String alertId) {
    for (var i = 0; i < _alerts.length; i++) {
      if (_alerts[i].id == alertId && !_alerts[i].read) {
        _alerts[i] = _alerts[i].copyWith(read: true);
        notifyListeners();
        return;
      }
    }
  }

  Future<void> _loadInitialData() async {
    try {
      final anns = await _repository.announcements(includeUnpublished: false);
      for (final a in anns) {
        _seenAnnouncementIds.add(a.id);
      }
      _announcementsPrimed = true;
    } catch (_) {}

    try {
      _sessions = await _repository.publishedSessions();
    } catch (_) {}
  }

  Future<void> _checkAnnouncements() async {
    try {
      final anns = await _repository.announcements(includeUnpublished: false);
      if (!_announcementsPrimed) {
        for (final a in anns) {
          _seenAnnouncementIds.add(a.id);
        }
        _announcementsPrimed = true;
        return;
      }
      for (final a in anns) {
        if (_seenAnnouncementIds.add(a.id)) {
          final preview = a.body.trim().replaceAll(RegExp(r'\s+'), ' ');
          final body = preview.length > 120 ? '${preview.substring(0, 120)}…' : preview;
          _pushAlert(
            AppAlert(
              id: 'ann-${a.id}',
              kind: AppAlertKind.announcement,
              title: 'Announcement: ${a.title}',
              body: body.isEmpty ? 'Open Announcements to read.' : body,
              createdAt: _clock(),
              route: _isAdmin ? '/admin/announcements' : '/announcements',
            ),
          );
        }
      }
    } catch (_) {}
  }

  /// Checks starred sessions and key events starting within 15 minutes or just started.
  void checkUpcomingSessions() {
    if (_sessions.isEmpty) return;
    final now = _clock().toUtc();
    for (final session in _sessions) {
      if (!session.published) continue;
      final isStarred = _starredIds.contains(session.id);
      final isKeyEvent = isMealSession(session) || session.track.toLowerCase() == 'ceremony';
      if (!isStarred && !isKeyEvent) continue;

      final diff = session.startsAt.toUtc().difference(now);
      if (diff.inMinutes <= 15 && diff.inMinutes >= 0) {
        final key = 'soon-${session.id}';
        if (_firedSessionKeys.add(key)) {
          final mins = diff.inMinutes;
          final whenText = mins <= 1 ? 'Starting now' : 'Starts in $mins min';
          final roomText = session.room.isNotEmpty ? ' · ${session.room}' : '';
          _pushAlert(
            AppAlert(
              id: key,
              kind: AppAlertKind.session,
              title: isStarred ? 'Starred: ${session.title}' : session.title,
              body: '$whenText$roomText',
              createdAt: _clock(),
              route: _isAdmin ? '/admin/programme' : '/programme',
            ),
          );
        }
      }
    }
  }

  void _pushAlert(AppAlert alert) {
    _alerts.insert(0, alert);
    if (_alerts.length > 30) {
      _alerts.removeRange(30, _alerts.length);
    }
    _latestBanner = alert;
    showWebNotification(title: alert.title, body: alert.body);
    notifyListeners();
  }

  @override
  void dispose() {
    _timer?.cancel();
    final channel = _channel;
    if (channel != null) _repository.removeChannel(channel);
    super.dispose();
  }
}
