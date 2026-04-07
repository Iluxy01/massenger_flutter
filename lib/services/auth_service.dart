import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../models/user.dart';
import '../utils/constants.dart';

class AuthService {
  static Future<User> login(String username, String password) async {
    final response = await http.post(
      Uri.parse('${AppConstants.serverUrl}/api/auth/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({'username': username, 'password': password}),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final user = User.fromJson(data);
      await _saveUser(user);
      return user;
    } else {
      throw Exception(data['error'] ?? 'Ошибка входа');
    }
  }

  static Future<User> register(
      String username, String displayName, String password) async {
    final response = await http.post(
      Uri.parse('${AppConstants.serverUrl}/api/auth/register'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'username': username,
        'display_name': displayName,
        'password': password,
      }),
    );

    final data = jsonDecode(response.body);

    if (response.statusCode == 200) {
      final user = User.fromJson(data);
      await _saveUser(user);
      return user;
    } else {
      throw Exception(data['error'] ?? 'Ошибка регистрации');
    }
  }

  static Future<void> _saveUser(User user) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_data', jsonEncode(user.toJson()));
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('user_data');
  }
}