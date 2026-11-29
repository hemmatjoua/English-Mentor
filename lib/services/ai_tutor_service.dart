import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AiReplyResult {
  final String? replyText;
  final String? errorMessageFa;
  const AiReplyResult({this.replyText, this.errorMessageFa});
}

class AiTutorService {
  static Future<AiReplyResult> testConnection() async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString('gemini_api_key')?.trim() ?? '';
    if (apiKey.isEmpty) {
      return const AiReplyResult(errorMessageFa: 'کلید Gemini API وارد نشده است.');
    }
    final baseUrl = (prefs.getString('gemini_base_url')?.trim().isNotEmpty ?? false)
        ? prefs.getString('gemini_base_url')!.trim().replaceAll(RegExp(r'/+$'), '')
        : 'https://generativelanguage.googleapis.com';
    final uri = Uri.parse('$baseUrl/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey');
    try {
      final res = await http
          .post(
            uri,
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'contents': [
                {
                  'parts': [
                    {'text': 'Say OK in one word.'}
                  ]
                }
              ]
            }),
          )
          .timeout(const Duration(seconds: 10));
      if (res.statusCode == 200) {
        return const AiReplyResult(replyText: 'اتصال با موفقیت برقرار شد و کلادفلر/جمنای فعال است!');
      }
      return AiReplyResult(errorMessageFa: 'خطای سرور (${res.statusCode}): کلید یا آدرس کلادفلر را بررسی کن.');
    } catch (e) {
      return const AiReplyResult(errorMessageFa: 'خطای شبکه/فیلترشکن: ارتباط با سرور برقرار نشد.');
    }
  }

  static Future<AiReplyResult> replyOnline({
    required String scenarioTitle,
    required String userSaid,
    required List<String> history,
    required List<String> learnedVocabulary,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final apiKey = prefs.getString('gemini_api_key')?.trim() ?? '';
    if (apiKey.isEmpty) {
      return const AiReplyResult(errorMessageFa: 'حالت آفلاین فعال است (کلید API تنظیم نشده).');
    }

    final baseUrl = (prefs.getString('gemini_base_url')?.trim().isNotEmpty ?? false)
        ? prefs.getString('gemini_base_url')!.trim().replaceAll(RegExp(r'/+$'), '')
        : 'https://generativelanguage.googleapis.com';

    final uri = Uri.parse('$baseUrl/v1beta/models/gemini-2.5-flash:generateContent?key=$apiKey');
    final vocabSlice = learnedVocabulary.take(35).join(', ');

    final prompt = '''You are a friendly English tutor having a natural conversation on: "$scenarioTitle".
Known student vocabulary: [$vocabSlice].
Reply naturally to what the student actually said ("$userSaid") in 1-2 clear sentences and ask a natural follow-up.
History: ${history.join(' | ')}''';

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
          return AiReplyResult(replyText: text?.trim());
        }
      }
      return AiReplyResult(errorMessageFa: 'خطای اتصال AI (کد ${res.statusCode}).');
    } catch (_) {
      return const AiReplyResult(errorMessageFa: 'ارتباط با کلادفلر/جمنای برقرار نشد.');
    }
  }
}
