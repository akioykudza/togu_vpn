import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Thin wrapper that namespaces all keys under `togu.` and supports JSON.
class AppStorage {
  AppStorage(this._prefs);

  final SharedPreferences _prefs;

  static const _ns = 'togu.';

  Future<void> setJson(String key, Object? value) async {
    if (value == null) {
      await _prefs.remove(_ns + key);
    } else {
      await _prefs.setString(_ns + key, jsonEncode(value));
    }
  }

  T? getJson<T>(String key) {
    final raw = _prefs.getString(_ns + key);
    if (raw == null || raw.isEmpty) return null;
    try {
      return jsonDecode(raw) as T;
    } catch (_) {
      return null;
    }
  }

  Future<void> setString(String key, String? value) async {
    if (value == null) {
      await _prefs.remove(_ns + key);
    } else {
      await _prefs.setString(_ns + key, value);
    }
  }

  String? getString(String key) => _prefs.getString(_ns + key);

  Future<void> clearAll() async {
    final keys = _prefs.getKeys().where((k) => k.startsWith(_ns)).toList();
    for (final k in keys) {
      await _prefs.remove(k);
    }
  }
}
