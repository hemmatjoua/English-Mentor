import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AiTutorService {
  static Future<String?> replyOnline({
    required String scenarioTitle,
    required String userSaid,
    required List<String> history,
    required List<String> learnedVocabulary,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString('gemini_api_key')?.trim() ?? '';
    if (apiKey.isEmpty) return null;

    final baseUrl = (prefs.getString('gemini_base_url')?.trim().isNotEmpty ?? false)
        ? prefs.getString('gemini_base_url')!.trim().replaceAll(RegExp(r'/+$'), '')
        : 'https://generativelanguage.googleapis.com';

    final uri = Uri.parse('$baseUrl/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey');
    final vocabSlice = learnedVocabulary.take(30).join(', ');

    final prompt = '''You are a friendly English tutor having a natural, unlimited conversation in the topic: "$scenarioTitle".
The student is learning English and knows these words/phrases: [$vocabSlice].
Respond naturally in 1-2 short sentences using mostly vocabulary at their level, and ask an engaging follow-up question.
History: ${history.join(' | ')}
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
          .timeout(const Duration(seconds: 10));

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
