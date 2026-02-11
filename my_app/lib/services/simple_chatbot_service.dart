import 'dart:convert';
import 'package:http/http.dart' as http;

/// Simple chatbot service using Google Gemini API (FREE)
/// Get your API key from: https://makersuite.google.com/app/apikey
class SimpleChatbotService {
  // TODO: Replace with your actual Gemini API key
  static const String _apiKey = 'AIzaSyD2AGgOYn1n4_ajpNboZGBI5SYidZbanEU';
  
  // Gemini API endpoint
  static const String _baseUrl = 'https://generativelanguage.googleapis.com/v1beta/models/gemini-pro:generateContent';

  /// Send message to chatbot and get response
  Future<String> sendMessage(String userMessage) async {
    try {
      final url = Uri.parse('$_baseUrl?key=$_apiKey');
      
      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({
          'contents': [
            {
              'parts': [
                {
                  'text': '''You are a helpful support assistant for Spine Guard, a posture monitoring device.

User question: $userMessage

Please provide a helpful, concise response (2-3 sentences max). Help with:
- Device setup and calibration
- Bluetooth connectivity
- Understanding posture zones
- Battery and charging
- App features

If you don't know something specific about Spine Guard, suggest contacting support@spineguard.com'''
                }
              ]
            }
          ]
        }),
      ).timeout(const Duration(seconds: 30));

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final text = data['candidates'][0]['content']['parts'][0]['text'];
        return text.trim();
      } else if (response.statusCode == 400) {
        return 'Invalid request. Please check your API key.';
      } else if (response.statusCode == 429) {
        return 'Too many requests. Please wait a moment and try again.';
      } else {
        return 'I\'m having trouble connecting. Please try again in a moment.';
      }
    } catch (e) {
      print('Chatbot error: $e');
      return 'Sorry, I\'m experiencing technical difficulties. Please contact support@spineguard.com';
    }
  }
}