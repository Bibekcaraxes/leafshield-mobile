import 'dart:convert';
import 'package:flutter/services.dart';

class OfflineDiseaseService {
  static Map<String, dynamic>? _cache;

  static Future<Map<String, dynamic>> _loadAll() async {
    if (_cache != null) return _cache!;
    final raw = await rootBundle.loadString('assets/data/diseases.json');
    _cache = jsonDecode(raw) as Map<String, dynamic>;
    return _cache!;
  }

  static Future<Map<String, dynamic>?> getByLabel(String modelLabel) async {
    final all = await _loadAll();
    return all[modelLabel] as Map<String, dynamic>?;
  }

  static Future<Map<String, dynamic>?> getBySlug(String slug) async {
    final all = await _loadAll();
    for (final entry in all.values) {
      final d = entry as Map<String, dynamic>;
      if (d['slug'] == slug) return d;
    }
    return null;
  }

  static Future<List<Map<String, dynamic>>> getAll() async {
    final all = await _loadAll();
    return all.values.map((e) => e as Map<String, dynamic>).toList();
  }
}