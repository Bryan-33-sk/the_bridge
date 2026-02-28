import 'dart:math';

import '../models/support_engine.dart';

/// Service that generates support messages from local data or (later) API.
class SupportMessageService {
  static final SupportMessageService _instance = SupportMessageService._();
  factory SupportMessageService() => _instance;

  SupportMessageService._();

  final Random _random = Random();

  /// Picks a random message for the given mood and tone from the local map.
  String getLocalMessage(Mood mood, Tone tone) {
    final key = '${mood.name}_${tone.name}';
    final messages = supportMessages[key];
    if (messages == null || messages.isEmpty) {
      return 'We\'re here for you. Reach out when you\'re ready.';
    }
    final index = _random.nextInt(messages.length);
    return messages[index];
  }

  /// Personalizes a message with the user's name when provided.
  String _personalize(String message, String? userName) {
    if (userName == null || userName.trim().isEmpty) return message;
    final name = userName.trim();
    return 'Hey, $name — $message';
  }

  /// Single entry point: returns a support message (local or, when enabled, from API).
  /// [aiEnabled] when true will call [callSupportApi]; otherwise uses local messages.
  Future<String> generateSupportMessage(
    Mood mood,
    Tone tone, {
    String? userName,
    bool aiEnabled = false,
  }) async {
    if (aiEnabled) {
      try {
        final apiMessage = await callSupportApi(mood, tone, userName);
        if (apiMessage != null && apiMessage.isNotEmpty) {
          return _personalize(apiMessage, userName);
        }
      } catch (_) {
        // Fallback to local on API failure
      }
    }
    final local = getLocalMessage(mood, tone);
    return _personalize(local, userName);
  }

  /// Stub for future Gemini/OpenAI integration.
  /// When [aiEnabled] is true, replace this with a real API call and return the result.
  /// On failure or timeout, throw or return null to use local fallback in [generateSupportMessage].
  Future<String?> callSupportApi(Mood mood, Tone tone, String? userName) async {
    // TODO: Wire to Gemini or OpenAI when ready.
    // Example: final response = await http.post(apiUrl, body: {...});
    // return response.body;
    return null;
  }
}
