import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shop_app/services/api_constants.dart';

class AuthService {
  static Future<String?> login(String username, String password) async {
    final url = Uri.parse("${ApiConst.baseUrl}/auth/login");
    print("LOGIN REQUEST:");
    print("URL: $url");
    print("USERNAME: $username");
    print("PASSWORD: $password");
    final response = await http.post(
      url,
      body: {
        "username": username,
        "password": password,
      },
    );
    print("📥 LOGIN RESPONSE:");
    print("Status: ${response.statusCode}");
    print("Body: ${response.body}");
    if (response.statusCode >= 200 && response.statusCode < 300) {
      final data = jsonDecode(response.body);

      final token = data["token"];
      print("✔ TOKEN: $token");
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString("token", token);
      return token;
    } else {
      print("LOGIN FAILED");
      return null;
    }
  }
}
