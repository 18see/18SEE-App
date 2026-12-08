import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

class LocaleController extends ChangeNotifier {
  LocaleController(this._preferences);

  final SharedPreferences _preferences;
  SharedPreferences get preferences => _preferences;
  static const storageKey = 'locale_override';

  /// Null follows the phone language, then English when that language is missing.
  Locale? get override {
    final code = _preferences.getString(storageKey);
    if (code == null || code.isEmpty || code == 'system') return null;
    return Locale(code);
  }

  Future<void> use(Locale? locale) async {
    if (locale == null) {
      await _preferences.setString(storageKey, 'system');
    } else {
      await _preferences.setString(storageKey, locale.languageCode);
    }
    notifyListeners();
  }
}
