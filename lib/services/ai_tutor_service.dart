import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AiTutorService {
  /// Sends a dialogue turn to Gemini API (or custom proxy Base URL) if configured,
  /// returning null if offline or unconfigured so caller falls back to offline branching engine.
  static Future<String?> replyOnline({
    required String scenarioTitle,
    required String userSaid,
    required List<String> history,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString('gemini_api_key')?.trim() ?? '';
    if (apiKey.isEmpty) return null;

    final baseUrl = (prefs.getString('gemini_base_url')?.trim().isNotEmpty ?? false)
        ? prefs.getString('gemini_base_url')!.trim().replaceAll(RegExp(r'/+$'), '')
        : 'https://generativelanguage.googleapis.com';

    final uri = Uri.parse(
      '$baseUrl/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey',
    );

    final prompt = '''You are a friendly English conversation partner for an A1-A2 Persian student in the scenario: "$scenarioTitle".
Keep your reply under 18 words, natural, and ask one simple follow-up question.
Conversation so far: ${history.join(' | ')}
Student just said: "$userSaid"''';

    try {
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': prompt}
                  ]
                }
              ]
            }),
          )
          .timeout(const Duration(seconds: 8));

      if (res.statusCode == 200) {
        final data = jsonDecode(res.body) as Map<String, dynamic>;
        final candidates = data['candidates'] as List?;
        if (candidates != null && candidates.isNotEmpty) {
          final text = candidates[0]['content']['parts'][0]['text'] as String?;
          return text?.trim();
        }
      }
    } catch (_) {
      return null;
    }
    return null;
  }
}
