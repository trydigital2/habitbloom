import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

class LocalStorageService {
  static final LocalStorageService instance = LocalStorageService._();
  LocalStorageService._();

  SharedPreferences? _prefs;

  Future<SharedPreferences> get prefs async {
    return _prefs ??= await SharedPreferences.getInstance();
  }

  Future<Map<String, dynamic>> readMap(String key) async {
    final raw = (await prefs).getString(key);
    if (raw == null || raw.isEmpty) return <String, dynamic>{};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map
          ? Map<String, dynamic>.from(decoded)
          : <String, dynamic>{};
    } on FormatException {
      return <String, dynamic>{};
    }
  }

  Future<void> writeMap(String key, Map<String, dynamic> value) async {
    await (await prefs).setString(key, jsonEncode(value));
  }

  Future<List<Map<String, dynamic>>> readList(String key) async {
    final raw = (await prefs).getStringList(key) ?? const <String>[];
    final entries = <Map<String, dynamic>>[];
    for (final item in raw) {
      try {
        final decoded = jsonDecode(item);
        if (decoded is Map) {
          entries.add(Map<String, dynamic>.from(decoded));
        }
      } on FormatException {
        continue;
      }
    }
    return entries;
  }

  Future<void> writeList(String key, List<Map<String, dynamic>> value) async {
    await (await prefs).setStringList(key, value.map(jsonEncode).toList());
  }

  Future<String?> readString(String key) async => (await prefs).getString(key);

  Future<void> writeString(String key, String value) async {
    await (await prefs).setString(key, value);
  }

  Future<bool> readBool(String key, {bool fallback = false}) async {
    return (await prefs).getBool(key) ?? fallback;
  }

  Future<void> writeBool(String key, bool value) async {
    await (await prefs).setBool(key, value);
  }

  Future<void> remove(String key) async {
    await (await prefs).remove(key);
  }

  Future<void> removeWhere(String prefix) async {
    final storage = await prefs;
    final keys = storage
        .getKeys()
        .where((key) => key.startsWith(prefix))
        .toList();
    for (final key in keys) {
      await storage.remove(key);
    }
  }
}
