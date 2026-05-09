import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'http://194.233.83.59';
  static const String serverIp = '194.233.83.59';
  static String? _token;

  static Future<String?> get token async {
    if (_token != null) return _token;
    final prefs = await SharedPreferences.getInstance();
    _token = prefs.getString('token');
    return _token;
  }

  static Future<Map<String, String>> get _headers async {
    final t = await token;
    return {
      'Content-Type': 'application/json',
      if (t != null) 'Authorization': 'Bearer $t',
    };
  }

  // ─── Auth ───────────────────────────────────────────
  static Future<Map<String, dynamic>> login(
      String username, String password) async {
    final r = await http.post(
      Uri.parse('$baseUrl/auth/login'),
      headers: {'Content-Type': 'application/x-www-form-urlencoded'},
      body: 'username=$username&password=$password',
    );
    final data = jsonDecode(r.body);
    if (r.statusCode == 200) {
      _token = data['access_token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', _token!);
    }
    return data;
  }

  /// تسجيل مستخدم جديد
  static Future<Map<String, dynamic>> register({
    required String username,
    required String email,
    required String password,
    String accountType = 'real',
  }) async {
    final r = await http.post(
      Uri.parse('$baseUrl/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'email': email,
        'password': password,
        'account_type': accountType,
      }),
    );
    Map<String, dynamic> data;
    try {
      data = jsonDecode(r.body);
    } catch (_) {
      data = {};
    }
    if (r.statusCode == 200 && data['access_token'] != null) {
      _token = data['access_token'];
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('token', _token!);
    }
    return {
      ...data,
      '_status_code': r.statusCode,
    };
  }

  static Future<void> logout() async {
    _token = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('token');
  }

  // ─── User ───────────────────────────────────────────
  static Future<Map<String, dynamic>> getProfile() async {
    final r = await http.get(Uri.parse('$baseUrl/user/me'),
        headers: await _headers);
    return jsonDecode(r.body);
  }

  static Future<Map<String, dynamic>> saveApiKeys(
      String apiKey, String apiSecret) async {
    final r = await http.post(
      Uri.parse('$baseUrl/user/api-keys'),
      headers: await _headers,
      body: jsonEncode({'api_key': apiKey, 'api_secret': apiSecret}),
    );
    return jsonDecode(r.body);
  }

  static Future<Map<String, dynamic>> setTradingStatus(bool isTrading) async {
    final r = await http.post(
      Uri.parse('$baseUrl/user/trading-status'),
      headers: await _headers,
      body: jsonEncode({'is_trading': isTrading}),
    );
    return jsonDecode(r.body);
  }

  static Future<Map<String, dynamic>> getStats() async {
    final r = await http.get(Uri.parse('$baseUrl/user/stats'),
        headers: await _headers);
    return jsonDecode(r.body);
  }
}
