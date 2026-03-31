import 'dart:convert';
import 'package:shared_preferences/shared_preferences.dart';

class LocalScanQueue {
  static const _key = 'pending_scans';

  static Future<void> enqueue(Map<String, dynamic> scan) async {
    final prefs = await SharedPreferences.getInstance();
    final list = await getPending();
    list.add(scan);
    await prefs.setString(_key, jsonEncode(list));
  }

  static Future<List<Map<String, dynamic>>> getPending() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list.map((e) => e as Map<String, dynamic>).toList();
  }

  static Future<void> clear() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_key);
  }

  static Future<int> count() async {
    final list = await getPending();
    return list.length;
  }
}