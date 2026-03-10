import 'dart:convert';
import 'package:http/http.dart' as http;

import '../../../core/constants/api_constants.dart';
import '../../../core/services/auth_storage.dart';
import '../models/wali.dart';
import '../models/santri.dart';

class WaliService {
  static Future<List<Wali>> getWalis({int page = 1, String search = ""}) async {
    final token = await AuthStorage.getToken();

    final uri = Uri.parse(
      "${ApiConstants.baseUrl}/walis?page=$page&search=$search",
    );

    final response = await http.get(
      uri,
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      List data = json['data'];

      return data.map((e) => Wali.fromJson(e)).toList();
    } else {
      throw Exception("Gagal mengambil data wali");
    }
  }

  static Future<Map<String, dynamic>> getWaliDetail(int id) async {
    final token = await AuthStorage.getToken();

    final uri = Uri.parse("${ApiConstants.baseUrl}/walis/$id");

    final response = await http.get(
      uri,
      headers: {"Authorization": "Bearer $token", "Accept": "application/json"},
    );

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);

      final data = json['data'];

      List santriList = data['santris'];

      return {
        "wali": Wali.fromJson(data),
        "santris": santriList.map((e) => Santri.fromJson(e)).toList(),
      };
    } else {
      throw Exception("Gagal mengambil detail wali");
    }
  }
}
