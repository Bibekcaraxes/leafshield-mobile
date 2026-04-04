import 'dart:convert';
import 'package:http/http.dart' as http;

import 'config.dart';
import 'token_store.dart';

class ApiClient {
  // ✅ Added timeout so app doesn't hang forever
  static const _timeout = Duration(seconds: 10);

  static Uri _u(String path) => Uri.parse("${AppConfig.baseUrl}$path");

  static Future<Map<String, String>> _headers({required bool auth}) async {
    final headers = <String, String>{};
    if (auth) {
      final token = await TokenStore.getToken();
      if (token != null) headers["Authorization"] = "Bearer $token";
    }
    return headers;
  }

  static bool isUnauthorized(http.Response res) => res.statusCode == 401;

  static Future<http.Response> postJson(
    String path,
    Map<String, dynamic> body, {
    bool auth = false,
  }) async {
    final headers = await _headers(auth: auth);
    headers["Content-Type"] = "application/json";
    return http
        .post(_u(path), headers: headers, body: jsonEncode(body))
        .timeout(_timeout); // ✅
  }

  static Future<http.Response> get(String path, {bool auth = false}) async {
    final headers = await _headers(auth: auth);
    return http.get(_u(path), headers: headers).timeout(_timeout); // ✅
  }

  static Future<http.Response> delete(String path, {bool auth = false}) async {
    final headers = await _headers(auth: auth);
    return http.delete(_u(path), headers: headers).timeout(_timeout); // ✅
  }
}