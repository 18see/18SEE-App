import 'package:flutter/foundation.dart';

import '../../../../domain/programme.dart';

class ProgrammeViewModel extends ChangeNotifier {
  ProgrammeViewModel({
    required this.loadSessions,
    required this.loadStarred,
    required this.setStarred,
    this.onLoaded,
    DateTime Function()? clock,
  }) : _clock = clock ?? DateTime.now;

  final Future<List<ProgrammeSession>> Function() loadSessions;
  final Future<Set<String>> Function() loadStarred;
  final Future<void> Function(String sessionId, bool starred) setStarred;
  final void Function(List<ProgrammeSession> sessions)? onLoaded;
  final DateTime Function() _clock;

  List<ProgrammeSession> sessions = [];
  Set<String> starred = {};
  String? dayKey;
  bool myDayOnly = false;
  bool loading = true;
  String? error;

  DateTime get now => _clock();

  List<String> get days {
    final keys = sessions.map((session) => session.dayKey).where((key) => key.isNotEmpty).toSet().toList();
    keys.sort();
    return keys;
  }

  List<ProgrammeSession> get visible {
    final filtered = [
      for (final session in sessions)
        if (dayKey == null || session.dayKey == dayKey)
          if (!myDayOnly || starred.contains(session.id)) session,
    ];
    filtered.sort((a, b) {
      final byTime = a.startsAt.compareTo(b.startsAt);
      if (byTime != 0) return byTime;
      return a.sortOrder.compareTo(b.sortOrder);
    });
    return filtered;
  }

  Future<void> load() async {
    loading = sessions.isEmpty;
    error = null;
    notifyListeners();
    try {
      sessions = await loadSessions();
      starred = await loadStarred();
      final keys = days;
      if (dayKey != null && !keys.contains(dayKey)) dayKey = null;
      error = null;
      onLoaded?.call(sessions);
    } catch (_) {
      error = 'load_failed';
    } finally {
      loading = false;
      notifyListeners();
    }
  }

  void chooseDay(String? key) {
    dayKey = key;
    notifyListeners();
  }

  void showMyDay(bool value) {
    myDayOnly = value;
    notifyListeners();
  }

  Future<void> toggleStar(String id) async {
    final next = !starred.contains(id);
    final updated = {...starred};
    if (next) {
      updated.add(id);
    } else {
      updated.remove(id);
    }
    starred = updated;
    notifyListeners();
    try {
      await setStarred(id, next);
    } catch (_) {
      if (next) {
        updated.remove(id);
      } else {
        updated.add(id);
      }
      starred = updated;
      error = 'load_failed';
      notifyListeners();
    }
  }
}
