import 'dart:convert';
import 'package:cat_image_app/constants/base_url.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  

  static Future<Map<String, dynamic>> login(
    String email,
    String password, {
    bool rememberMe = false,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$BASE_URL/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({'email': email, 'password': password}),
          )
          .timeout(Duration(seconds: 5));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final token = data['token'];

        if (token != null) {
          final prefs = await SharedPreferences.getInstance();
          await prefs.setString('auth_token', token);

          if (rememberMe) {
            
            await prefs.setInt('user_id', data['user']['id']);
            await prefs.setString('user_name', data['user']['name']);
            await prefs.setString('user_email', data['user']['email']);
          }

          return {'token': token, 'user': data['user']};
        }

        return {'error': 'Token not found in response.'};
      } else {
        final body = jsonDecode(response.body);
        return {'error': body['message'] ?? 'Login Failed'};
      }
    } catch (e) {
      return {'error': 'Could not connect to server. Please try again later.'};
    }
  }

  static Future<Map<String, dynamic>> register(
    String name,
    String email,
    String password,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$BASE_URL/register'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'name': name,
              'email': email,
              'password': password,
            }),
          )
          .timeout(Duration(seconds: 5));

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      } else {
        final body = jsonDecode(response.body);
        return {'error': body['message'] ?? 'Registeration Failed'};
      }
    } catch (e) {
      return {'error': 'Could not connect to server. Please try again later.'};
    }
  }

  static Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove('auth_token');
    await prefs.remove('user_id');
    await prefs.remove('user_name');
    await prefs.remove('user_email');
  }
}
