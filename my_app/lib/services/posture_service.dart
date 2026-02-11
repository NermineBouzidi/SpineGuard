// lib/services/posture_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../storage/token_storage.dart';

class PostureService {
  final String baseUrl = "http://172.20.10.4:5000/api/posture";

  Future<Map<String, dynamic>?> getLatestPosture() async {
    final token = await TokenStorage.getToken();


    if (token == null) {
      return null;
    }

    final response = await http.get(
      Uri.parse("$baseUrl/latest"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
    );
   

    if (response.statusCode == 200) {
      final decoded = jsonDecode(response.body);
      return decoded["data"];
    } else {
      return null;
    }
  }
}
