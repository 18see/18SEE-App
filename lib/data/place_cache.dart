import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../domain/content.dart';

/// Phone copy of campus or medical rows. The database stays the source.
/// Opening the screen reads this, then replaces it with the latest query.
class PlaceCache {
  PlaceCache(this._preferences, {required this.category});

  final SharedPreferences _preferences;
  final String category;

  String get _key => 'campus_places_$category';

  Future<List<CampusPlace>> read() async {
    final raw = _preferences.getString(_key);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) return const [];
    return [
      for (final item in decoded)
        if (item is Map) CampusPlace.fromJson(Map<String, dynamic>.from(item)),
    ];
  }

  Future<void> write(List<CampusPlace> places) async {
    await _preferences.setString(_key, jsonEncode([for (final place in places) place.toJson()]));
  }
}
