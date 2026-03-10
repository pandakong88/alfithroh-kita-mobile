import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';

class AuthApi {
  static Future<Map<String, dynamic>> login(
    String email,
    String password,
  ) async {
    try {
      print("API LOGIN DIPANGGIL");

      final url = "${ApiConstants.baseUrl}/login";
      print("URL: $url");

      final response = await http
          .post(
            Uri.parse(url),
            headers: {"Content-Type": "application/json"},
            body: jsonEncode({"email": email, "password": password}),
          )
          .timeout(const Duration(seconds: 10));

      print("STATUS: ${response.statusCode}");
      print("BODY: ${response.body}");

      return jsonDecode(response.body);
    } catch (e) {
      print("ERROR API: $e");

      return {"success": false, "message": "Tidak dapat terhubung ke server"};
    }
  }
}
