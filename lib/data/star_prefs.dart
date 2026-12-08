import 'package:shared_preferences/shared_preferences.dart';

/// Stars saved on this phone for one registration, so they survive a restart
/// even before the next network read. The server copy is the shared source.
class StarPrefs {
  StarPrefs(this._preferences, {required this.registrationId});

  final SharedPreferences _preferences;
  final String registrationId;

  static String keyFor(String registrationId) => 'session_stars_$registrationId';

  Future<Set<String>> load() async {
    return _preferences.getStringList(keyFor(registrationId))?.toSet() ?? {};
  }

  Future<void> replace(Set<String> ids) async {
    await _preferences.setStringList(keyFor(registrationId), ids.toList());
  }

  Future<void> setStarred(String id, bool starred) async {
    final next = await load();
    if (starred) {
      next.add(id);
    } else {
      next.remove(id);
    }
    await replace(next);
  }
}
