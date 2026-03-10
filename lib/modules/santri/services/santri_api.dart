import 'dart:convert';
import 'package:http/http.dart' as http;
import '../../../core/constants/api_constants.dart';
import '../../../core/services/auth_storage.dart';

class SantriApi {
  static Future<Map<String, dynamic>?> getSantri({
    int page = 1,
    String search = "",
    String? jk, // Tambahan filter Jenis Kelamin
    String? status, // Tambahan filter Status
    String? tahun, // Tambahan filter Tahun
  }) async {
    final token = await AuthStorage.getToken();

    try {
      // 1. Susun query parameters secara dinamis
      // Kita pakai Map dulu biar rapi, baru diconvert ke string
      Map<String, String> queryParams = {
        'page': page.toString(),
        'search': search,
      };

      // Tambahkan ke query jika user memilih filter (tidak null)
      if (jk != null && jk.isNotEmpty) queryParams['jk'] = jk;
      if (status != null && status.isNotEmpty) queryParams['status'] = status;
      if (tahun != null && tahun.isNotEmpty) queryParams['tahun'] = tahun;

      // 2. Buat URI dengan query parameters
      final uri = Uri.parse(
        "${ApiConstants.baseUrl}/santri",
      ).replace(queryParameters: queryParams);

      print("CALLING URL: $uri"); // Debugging buat mastiin filter kekirim

      final response = await http.get(
        uri,
        headers: {
          "Authorization": "Bearer $token",
          "Content-Type": "application/json",
          "Accept": "application/json",
        },
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      } else {
        print("Error: ${response.statusCode} - ${response.body}");
        return null;
      }
    } catch (e) {
      print("Exception getSantri: $e");
      return null;
    }
  }
}
