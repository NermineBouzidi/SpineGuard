import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthService {
  final String baseUrl = "http://10.20.247.77:5000/api/auth";

  // STEP 1: REGISTER
  Future<Map<String, dynamic>> register({
    required String name,
    required String email,
    required String password,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/signup"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "name": name,
        "email": email,
        "password": password,
      }),
    );

    return jsonDecode(response.body);
  }

   // STEP 2: VERIFY ACCOUNT (OTP)
  Future<Map<String, dynamic>> verifyAccount({
    required String userId,
    required String otp,
    required String preAuthToken,
  }) async {
    final response = await http.post(
      Uri.parse("$baseUrl/verify-account"),
      headers: {
        "Content-Type": "application/json",
        "Authorization": "Bearer $preAuthToken",
      },
      body: jsonEncode({
        "userId": userId,
        "otp": otp,
      }),
    );

    return jsonDecode(response.body);
  }

}
