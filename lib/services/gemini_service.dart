import 'dart:convert';
import 'package:http/http.dart' as http;
import 'storage_service.dart';

class GeminiService {
  // Automatically injected at build time via GitHub Secret (--dart-define)
  static const String _bundledApiKey =
      String.fromEnvironment('GEMINI_API_KEY', defaultValue: '');

  static const List<String> _models = [
    'gemini-3.5-flash-lite',
    'gemini-3.8-flash',
  ];

  static Future<String> _resolveApiKey() async {
    final userOverride = await StorageService.getGeminiApiKey();
    if (userOverride != null && userOverride.trim().isNotEmpty) {
      return userOverride.trim();
    }
    return _bundledApiKey.trim();
  }

  static Future<String> askCleo({
    required String userMessage,
    required String plannerSummary,
  }) async {
    final apiKey = await _resolveApiKey();
    if (apiKey.isEmpty) {
      return 'Cleo is currently offline because no API key was bundled in this build. You can add one in Settings if needed.';
    }

    final systemPrompt = '''
You are Cleo, the calm, friendly, intelligent AI study & productivity companion inside the Preply planner app.
Keep responses clear, concise, encouraging, and structured.
Here is the user's current schedule and tasks:
$plannerSummary
''';

    String lastError = 'Unable to connect right now.';

    for (final model in _models) {
      try {
        final uri = Uri.parse(
          'https://generativelanguage.googleapis.com/v1beta/models/$model:generateContent',
        );

        final response = await http
            .post(
              uri,
              headers: {
                'Content-Type': 'application/json',
                'x-goog-api-key': apiKey,
              },
              body: jsonEncode({
                'system_instruction': {
                  'parts': [
                    {'text': systemPrompt}
                  ]
                },
                'contents': [
                  {
                    'role': 'user',
                    'parts': [
                      {'text': userMessage}
                    ]
                  }
                ],
              }),
            )
            .timeout(const Duration(seconds: 25));

        if (response.statusCode == 200) {
          final data = jsonDecode(response.body) as Map<String, dynamic>;
          final candidates = data['candidates'] as List<dynamic>?;
          if (candidates != null && candidates.isNotEmpty) {
            final parts =
                candidates[0]['content']['parts'] as List<dynamic>?;
            if (parts != null && parts.isNotEmpty) {
              return parts[0]['text'].toString().trim();
            }
          }
        } else {
          final errJson = jsonDecode(response.body);
          lastError = errJson['error']?['message']?.toString() ??
              'HTTP ${response.statusCode}';
        }
      } catch (e) {
        lastError = e.toString();
      }
    }

    return 'Cleo ran into a connection hiccup ($lastError). Please check your internet connection and try again.';
  }
}
