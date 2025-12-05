import 'package:speech_to_text/speech_to_text.dart' as stt;
import 'package:permission_handler/permission_handler.dart';

/// Service for handling voice input and speech recognition
/// 
/// Voice Processing Flow:
/// 1. Request microphone permission from user
/// 2. Initialize speech recognition engine
/// 3. Start listening to user's voice
/// 4. Convert speech to text in real-time
/// 5. Return recognized text for recipe search
/// 
/// Technical Details:
/// - Uses speech_to_text plugin (Google Speech API on Android, Apple Speech on iOS)
/// - Supports real-time transcription with partial results
/// - Handles errors, timeouts, and permission denials
/// - Provides callbacks for UI updates (listening state, results)
class VoiceAssistantService {
  // Speech recognition instance
  late stt.SpeechToText _speech;
  
  // State tracking
  bool _isInitialized = false;
  bool _isListening = false;
  String _lastRecognizedText = '';
  
  // Getters for state
  bool get isInitialized => _isInitialized;
  bool get isListening => _isListening;
  String get lastRecognizedText => _lastRecognizedText;

  /// Initialize the speech recognition service
  /// 
  /// Must be called before using voice features
  /// Checks device capabilities and permission status
  /// 
  /// Returns: true if initialization successful, false otherwise
  Future<bool> initialize() async {
    if (_isInitialized) return true;

    try {
      _speech = stt.SpeechToText();
      
      // Initialize speech recognition
      // This checks device support and available languages
      _isInitialized = await _speech.initialize(
        onError: (error) {
          // Error handled silently in production
        },
        onStatus: (status) {
          _isListening = status == 'listening';
        },
      );
      
      return _isInitialized;
    } catch (e) {
      // Error handled silently in production
      return false;
    }
  }

  /// Check if speech recognition is available on this device
  /// 
  /// Some devices/emulators may not support speech recognition
  Future<bool> isAvailable() async {
    if (!_isInitialized) {
      await initialize();
    }
    return _speech.isAvailable;
  }

  /// Request microphone permission from user
  /// 
  /// Required before starting voice recognition
  /// Shows native permission dialog
  /// 
  /// Returns: PermissionStatus (granted, denied, permanentlyDenied, etc.)
  Future<PermissionStatus> requestPermission() async {
    // Check current permission status
    var status = await Permission.microphone.status;
    
    if (status.isDenied) {
      // Request permission if not granted
      status = await Permission.microphone.request();
    }
    
    return status;
  }

  /// Check if microphone permission is granted
  Future<bool> hasPermission() async {
    final status = await Permission.microphone.status;
    return status == PermissionStatus.granted;
  }

  /// Start listening to user's voice
  /// 
  /// Process:
  /// 1. Check initialization and permissions
  /// 2. Start speech recognition engine
  /// 3. Listen for voice input
  /// 4. Call onResult with recognized text (real-time updates)
  /// 5. Call onComplete when user stops speaking
  /// 
  /// Parameters:
  /// - onResult: Callback with partial/final recognized text
  /// - onComplete: Callback when listening session ends
  /// - localeId: Language code (e.g., 'en_US', 'es_ES')
  /// 
  /// Example:
  /// ```dart
  /// await service.startListening(
  ///   onResult: (text) => print('Heard: $text'),
  ///   onComplete: (text) => searchRecipes(text),
  /// );
  /// ```
  Future<bool> startListening({
    required Function(String) onResult,
    Function(String)? onComplete,
    String localeId = 'en_US',
  }) async {
    // Ensure service is initialized
    if (!_isInitialized) {
      final initialized = await initialize();
      if (!initialized) return false;
    }

    // Check microphone permission
    final hasPermission = await this.hasPermission();
    if (!hasPermission) {
      return false;
    }

    // Check if already listening
    if (_isListening) {
      return false;
    }

    try {
      // Start listening
      await _speech.listen(
        onResult: (result) {
          // Update last recognized text
          _lastRecognizedText = result.recognizedWords;
          
          // Call callback with partial results
          onResult(result.recognizedWords);
          
          // If recognition is finalized, call onComplete
          if (result.finalResult && onComplete != null) {
            onComplete(result.recognizedWords);
          }
        },
        listenFor: const Duration(seconds: 30), // Max listening duration
        pauseFor: const Duration(seconds: 5),   // Pause detection (silence)
        localeId: localeId,                      // Language
        listenOptions: stt.SpeechListenOptions(
          partialResults: true,                    // Get real-time updates
          cancelOnError: true,                     // Stop on error
          listenMode: stt.ListenMode.confirmation, // Wait for final result
        ),
      );
      
      _isListening = true;
      return true;
    } catch (e) {
      // Error handled silently in production
      return false;
    }
  }

  /// Stop listening to voice input
  /// 
  /// Stops speech recognition engine
  /// Finalizes any pending recognition
  Future<void> stopListening() async {
    if (!_isListening) return;
    
    try {
      await _speech.stop();
      _isListening = false;
    } catch (e) {
      // Error handled silently in production
    }
  }

  /// Cancel current listening session
  /// 
  /// Similar to stop, but discards results
  Future<void> cancelListening() async {
    if (!_isListening) return;
    
    try {
      await _speech.cancel();
      _isListening = false;
      _lastRecognizedText = '';
    } catch (e) {
      // Error handled silently in production
    }
  }

  /// Get list of available languages/locales
  /// 
  /// Returns list of locale IDs supported by the device
  /// Example: ['en_US', 'es_ES', 'fr_FR']
  Future<List<String>> getAvailableLocales() async {
    if (!_isInitialized) {
      await initialize();
    }
    
    try {
      final locales = await _speech.locales();
      return locales.map((locale) => locale.localeId).toList();
    } catch (e) {
      // Error handled silently, return default
      return ['en_US']; // Default fallback
    }
  }

  /// Dispose and cleanup resources
  /// 
  /// Call this when service is no longer needed
  /// Releases speech recognition resources
  void dispose() {
    if (_isListening) {
      _speech.stop();
    }
    _isInitialized = false;
    _isListening = false;
  }

  /// Quick helper method for one-shot voice search
  /// 
  /// Simplified API for common use case:
  /// - Start listening
  /// - Wait for user to speak
  /// - Return recognized text
  /// 
  /// Returns: Recognized text or null if failed/cancelled
  /// 
  /// Usage:
  /// ```dart
  /// final query = await service.listenForQuery();
  /// if (query != null) {
  ///   searchRecipes(query);
  /// }
  /// ```
  Future<String?> listenForQuery() async {
    String? result;
    
    final success = await startListening(
      onResult: (text) {
        // Store partial results
        result = text;
      },
      onComplete: (text) {
        // Store final result
        result = text;
      },
    );
    
    if (!success) return null;
    
    // Wait for listening to complete
    // (User stops speaking or timeout)
    while (_isListening) {
      await Future.delayed(const Duration(milliseconds: 100));
    }
    
    return result;
  }
}
