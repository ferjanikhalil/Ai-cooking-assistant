import 'dart:convert';
import 'package:http/http.dart' as http;

/// Groq AI Service - Fast and FREE AI API
class GroqService {
  // Get your FREE Groq API key from: https://console.groq.com/keys
  // Replace with your own API key
  static const String _apiKey = 'YOUR_GROQ_API_KEY_HERE';
  static const String _apiUrl = 'https://api.groq.com/openai/v1/chat/completions';
  
  /// Send message to Groq AI
  Future<String> sendMessage(String message) async {
    try {
      final response = await http.post(
        Uri.parse(_apiUrl),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer $_apiKey',
        },
        body: jsonEncode({
          'model': 'llama-3.3-70b-versatile', // Updated free model
          'messages': [
            {
              'role': 'system',
              'content': 'You are a helpful cooking assistant. Provide recipe suggestions, cooking tips, and answer food-related questions.'
            },
            {
              'role': 'user',
              'content': message
            }
          ],
          'temperature': 0.7,
          'max_tokens': 1024,
        }),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['choices'][0]['message']['content'];
      } else {
        return 'Error: ${response.body}';
      }
    } catch (e) {
      return 'Error: $e';
    }
  }
}
