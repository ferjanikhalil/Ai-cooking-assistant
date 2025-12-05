import 'package:google_generative_ai/google_generative_ai.dart';

/// Service class to handle Google Gemini AI operations
/// Provides methods for chat functionality and AI-powered cooking assistance
class GeminiService {
  // Gemini API key - Get yours from: https://makersuite.google.com/app/apikey
  static const String _apiKey = 'YOUR_GEMINI_API_KEY_HERE';
  
  // Gemini model instance
  late final GenerativeModel _model;
  
  // Chat session for maintaining conversation context
  ChatSession? _chatSession;
  
  /// Initialize Gemini service
  GeminiService() {
    // Initialize the Gemini model with gemini-pro
    _model = GenerativeModel(
      model: 'gemini-pro',
      apiKey: _apiKey,
    );
  }
  
  /// Start a new chat session with optional conversation history
  void startChat({List<Content>? history}) {
    _chatSession = _model.startChat(history: history ?? []);
  }
  
  /// Send a message in the current chat session
  /// 
  /// Parameters:
  /// - message: User's message text
  /// 
  /// Returns: AI response text
  /// Throws: Exception if chat session is not started or if API call fails
  Future<String> sendMessage(String message) async {
    try {
      if (_chatSession == null) {
        // Start a new chat session if not exists
        startChat();
      }
      
      // Send message and get response
      final response = await _chatSession!.sendMessage(
        Content.text(message),
      );
      
      // Extract text from response
      final text = response.text;
      
      if (text == null || text.isEmpty) {
        throw Exception('Empty response from AI');
      }
      
      return text;
    } catch (e) {
      throw Exception('Failed to send message: ${e.toString()}');
    }
  }
  
  /// Get cooking assistance based on ingredients or recipe query
  /// 
  /// This is a specialized method for cooking-related queries
  Future<String> getCookingAssistance(String query) async {
    try {
      // Create a cooking-specific prompt
      final prompt = '''You are an expert AI cooking assistant. 
Help the user with their cooking question or request: "$query"

Provide helpful, practical cooking advice. If they ask about recipes, 
include ingredients and step-by-step instructions. Be friendly and encouraging.''';
      
      final response = await _model.generateContent([Content.text(prompt)]);
      
      final text = response.text;
      
      if (text == null || text.isEmpty) {
        throw Exception('Empty response from AI');
      }
      
      return text;
    } catch (e) {
      throw Exception('Failed to get cooking assistance: ${e.toString()}');
    }
  }
  
  /// Get recipe suggestions based on available ingredients
  Future<String> getRecipeSuggestions(List<String> ingredients) async {
    try {
      final ingredientsList = ingredients.join(', ');
      
      final prompt = '''You are an expert AI cooking assistant.
The user has these ingredients: $ingredientsList

Please suggest 3-5 delicious recipes they can make with these ingredients.
For each recipe, provide:
1. Recipe name
2. Brief description
3. Additional ingredients needed (if any)
4. Estimated cooking time

Be creative and practical!''';
      
      final response = await _model.generateContent([Content.text(prompt)]);
      
      final text = response.text;
      
      if (text == null || text.isEmpty) {
        throw Exception('Empty response from AI');
      }
      
      return text;
    } catch (e) {
      throw Exception('Failed to get recipe suggestions: ${e.toString()}');
    }
  }
  
  /// Get cooking tips for a specific recipe or technique
  Future<String> getCookingTips(String topic) async {
    try {
      final prompt = '''You are an expert AI cooking assistant.
Provide helpful cooking tips and techniques about: "$topic"

Include practical advice, common mistakes to avoid, and pro tips.''';
      
      final response = await _model.generateContent([Content.text(prompt)]);
      
      final text = response.text;
      
      if (text == null || text.isEmpty) {
        throw Exception('Empty response from AI');
      }
      
      return text;
    } catch (e) {
      throw Exception('Failed to get cooking tips: ${e.toString()}');
    }
  }
  
  /// Clear chat history and start fresh
  void clearChat() {
    _chatSession = null;
  }
  
  /// Get chat history from current session
  List<Content>? getChatHistory() {
    return _chatSession?.history.toList();
  }
}
