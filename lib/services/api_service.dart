import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  static const String baseUrl = 'https://api.munapay.cm';

  // Format number with 237 prefix for production API
  static String _formatNumber(String numeros) {
    final cleaned = numeros.replaceAll(RegExp(r'[^0-9]'), '');
    if (cleaned.startsWith('237')) return cleaned;
    return '237$cleaned';
  }

  // Token management
  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('access_key');
  }

  static Future<void> saveToken(String token) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('access_key', token);
  }

  static Future<void> saveUser(Map<String, dynamic> user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user', jsonEncode(user));
  }

  static Future<Map<String, dynamic>?> getUser() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString('user');
    if (data == null) return null;
    return jsonDecode(data);
  }

  static Future<void> clearSession() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('access_key');
    await prefs.remove('user');
  }

  static Future<bool> isLoggedIn() async {
    final token = await getToken();
    return token != null;
  }

  // Helper for authenticated requests
  static Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      ...?token != null ? {'accesskey': token} : null,
    };
  }

  // ==================== COMPTE ====================

  // POST /api/compte/ — SignUp
  static Future<Map<String, dynamic>> signup(String numeros, {String? name, String? password}) async {
    final body = <String, dynamic>{'numeros': _formatNumber(numeros)};
    if (name != null) body['name'] = name;
    if (password != null) body['password'] = password;
    final res = await http.post(
      Uri.parse('$baseUrl/api/compte/'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(body),
    );
    return jsonDecode(res.body);
  }

  // POST /api/compte/verify — Verify OTP
  static Future<Map<String, dynamic>> verifyOtp(String numeros, String code) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/compte/verify'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'numeros': _formatNumber(numeros), 'code': code}),
    );
    return jsonDecode(res.body);
  }

  // POST /api/compte/login — Login
  static Future<Map<String, dynamic>> login(String numeros, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/compte/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'numeros': _formatNumber(numeros), 'password': password}),
    );
    final data = jsonDecode(res.body);

    // Handle both access_key and accessKey from server
    final token = data['access_key'] ?? data['accessKey'];
    if (res.statusCode == 200 && token != null) {
      await saveToken(token);
      if (data['user'] != null) {
        await saveUser(data['user']);
      } else {
        // Production API may not return user object, save numeros for later use
        await saveUser({'numeros': _formatNumber(numeros), 'id': data['id']});
      }
    }

    return data;
  }

  // POST /api/compte/request-otp — Request OTP for password reset
  static Future<Map<String, dynamic>> requestOtp(String numeros) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/compte/request-otp'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'numeros': _formatNumber(numeros)}),
    );
    return jsonDecode(res.body);
  }

  // POST /api/compte/set-password — Set initial password after signup
  static Future<Map<String, dynamic>> setPassword(String numeros, String password) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/compte/set-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'numeros': _formatNumber(numeros), 'password': password}),
    );
    final data = jsonDecode(res.body);

    final token = data['access_key'] ?? data['accessKey'];
    if (res.statusCode == 200 && token != null) {
      await saveToken(token);
      if (data['user'] != null) await saveUser(data['user']);
    }

    return data;
  }

  // PATCH /api/compte/reset-password — Reset password
  static Future<Map<String, dynamic>> resetPassword(String numeros, String code, String password) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/api/compte/reset-password'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'numeros': _formatNumber(numeros), 'code': code, 'password': password}),
    );
    return jsonDecode(res.body);
  }

  // PUT /api/compte/ — Add a phone number
  static Future<Map<String, dynamic>> addNumber(String number) async {
    final res = await http.put(
      Uri.parse('$baseUrl/api/compte/'),
      headers: await _authHeaders(),
      body: jsonEncode({'number': _formatNumber(number)}),
    );
    return jsonDecode(res.body);
  }

  // PATCH /api/compte/ — Update profile
  static Future<Map<String, dynamic>> updateProfile(Map<String, dynamic> data) async {
    final res = await http.patch(
      Uri.parse('$baseUrl/api/compte/'),
      headers: await _authHeaders(),
      body: jsonEncode(data),
    );
    return jsonDecode(res.body);
  }

  // GET /api/compte/:numeros — Get user numbers
  static Future<Map<String, dynamic>> getNumbers(String numeros) async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/compte/${_formatNumber(numeros)}'),
      headers: await _authHeaders(),
    );
    return jsonDecode(res.body);
  }

  // DELETE /api/compte/ — Delete account
  static Future<Map<String, dynamic>> deleteAccount() async {
    final res = await http.delete(
      Uri.parse('$baseUrl/api/compte/'),
      headers: await _authHeaders(),
    );
    return jsonDecode(res.body);
  }

  // ==================== CREDIT ====================

  // GET /api/credit — Get history
  static Future<List<dynamic>> getHistory() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/credit'),
      headers: await _authHeaders(),
    );
    final decoded = jsonDecode(res.body);
    if (decoded is List) return decoded;
    return [];
  }

  // POST /api/credit — Buy credit
  static Future<Map<String, dynamic>> buyCredit({
    required String sender,
    required String receiver,
    required int montant,
    String? paymentMethod,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/credit'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'sender': _formatNumber(sender),
        'receiver': _formatNumber(receiver),
        'montant': montant,
        'paymentMethod': paymentMethod,
      }),
    );
    return jsonDecode(res.body);
  }

  // ==================== FORFAIT ====================

  // GET /api/forfait — Get all forfaits
  static Future<List<dynamic>> getForfaits() async {
    final res = await http.get(
      Uri.parse('$baseUrl/api/forfait'),
      headers: await _authHeaders(),
    );
    final decoded = jsonDecode(res.body);
    if (decoded is List) return decoded;
    return [];
  }

  // POST /api/forfait/buy — Buy a forfait
  static Future<Map<String, dynamic>> buyForfait({
    required String sender,
    required String receiver,
    required String forfaitId,
    required int montant,
  }) async {
    final res = await http.post(
      Uri.parse('$baseUrl/api/forfait/buy'),
      headers: await _authHeaders(),
      body: jsonEncode({
        'sender': _formatNumber(sender),
        'receiver': _formatNumber(receiver),
        'forfaitId': forfaitId,
        'montant': montant,
      }),
    );
    return jsonDecode(res.body);
  }
}
