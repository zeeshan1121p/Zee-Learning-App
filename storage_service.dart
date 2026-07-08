import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

/// Local persistence (IMPROVEMENT over the React prototype, which lost
/// progress on refresh). Also gives offline support: all lessons are local,
/// and progress survives restarts with no internet at all.
class StorageService {
  static const _key = 'zeeshan_academy_state_v1';

  static Future<Map<String, dynamic>?> load() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final raw = prefs.getString(_key);
      if (raw == null) return null;
      return jsonDecode(raw) as Map<String, dynamic>;
    } catch (_) {
      return null;
    }
  }

  static Future<void> save(Map<String, dynamic> state) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_key, jsonEncode(state));
    } catch (_) {}
  }

  static Future<void> clear() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_key);
    } catch (_) {}
  }
}
