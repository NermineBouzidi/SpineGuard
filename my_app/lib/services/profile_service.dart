import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/user.dart';

class ProfileService {
  final String baseUrl = "http://10.0.2.2:5000/api/users";

  Future<void> completeProfile({
    required String token,
    required User user,
  }) async {
    final response = await http.put(
      Uri.parse("$baseUrl/profile"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $token",
      },
      body: jsonEncode(user.toProfileJson()),
    );

    if (response.statusCode != 200) {
      throw Exception("Failed to update profile");
    }
  }
}
