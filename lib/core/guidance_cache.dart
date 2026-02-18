import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class GuidanceCache {
  static String _key(String label) => "guidance_${label.toLowerCase()}";

  static Future<void> save(String modelLabel, Map<String, dynamic> guidance) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key(modelLabel), jsonEncode(guidance));
  }

  static Future<Map<String, dynamic>?> load(String modelLabel) async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key(modelLabel));
    if (raw == null) return null;
    return jsonDecode(raw) as Map<String, dynamic>;
  }
}