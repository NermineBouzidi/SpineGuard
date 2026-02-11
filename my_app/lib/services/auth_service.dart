import 'dart:convert';
import 'package:http/http.dart' as http;
import '../storage/token_storage.dart';
class AuthService {
  final String baseUrl = "http://172.20.10.4:5000/api/auth";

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

  final data = jsonDecode(response.body);

  // 🔑 SAVE JWT AFTER SUCCESSFUL VERIFICATION
  if (response.statusCode == 200 && data["token"] != null) {
    await TokenStorage.saveToken(data["token"]);
  }

  return data;
}

  // STEP 3: Set Profile 
  Future<Map<String, dynamic>> updateProfile({
  required String gender,
  required String dateOfBirth,
  required String height,
  required String weight,
  required String authToken,
}) async {
  final response = await http.post(
    Uri.parse("$baseUrl/update-profile"),
    headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer $authToken",
    },
    body: jsonEncode({
      "gender": gender,
      "dateOfBirth": dateOfBirth,
      "height": height,
      "weight": weight,
    }),
  );

  return jsonDecode(response.body);
}
// STEP 4: LOGIN
Future<Map<String, dynamic>> login({
  required String email,
  required String password,
}) async {
  final response = await http.post(
    Uri.parse("$baseUrl/login"),
    headers: {
      "Content-Type": "application/json",
    },
    body: jsonEncode({
      "email": email,
      "password": password,
    }),
  );

  final data = jsonDecode(response.body);

  // 🔑 SAVE JWT AFTER LOGIN
  if (response.statusCode == 200 && data["token"] != null) {
    await TokenStorage.saveToken(data["token"]);
  }

  return data;
}
// STEP 5: LOGOUT
Future<void> logout() async {
  await TokenStorage.clearToken();
}

// STEP 6: GET USER PROFILE
Future<Map<String, dynamic>> getUserProfile() async {
  final token = await TokenStorage.getToken();
  
  if (token == null) {
    return {"success": false, "message": "No token found"};
  }

  final response = await http.post(
    Uri.parse("$baseUrl/get-profile"),
    headers: {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    },
  );

  return jsonDecode(response.body);
}
// Get stored token (helper method)
Future<String?> getToken() async {
  return await TokenStorage.getToken();
}


}
