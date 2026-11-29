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
    final cfUrl = prefs.getString('gemini_base_url')?.trim() ?? '';
    final apiKey = prefs.getString('gemini_api_key')?.trim() ?? '';

    if (cfUrl.isEmpty && apiKey.isEmpty) {
      return const AiReplyResult(errorMessageFa: 'لطفاً آدرس Cloudflare Worker را وارد کن.');
    }

    // Mode 1: Pure Cloudflare Worker (no Gemini key needed!)
    if (cfUrl.isNotEmpty && apiKey.isEmpty) {
      try {
        final res = await http
            .post(
              Uri.parse(cfUrl),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'prompt': 'Say OK in one word.'}),
            )
            .timeout(const Duration(seconds: 12));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          if (data['reply'] != null) {
            return const AiReplyResult(replyText: 'اتصال مستقیم کلادفلر با موفقیت برقرار شد!');
          }
        }
        return AiReplyResult(errorMessageFa: 'خطای کلادفلر (${res.statusCode}): مطمئن شو Binding با نام AI اضافه شده است.');
      } catch (_) {
        return const AiReplyResult(errorMessageFa: 'خطای شبکه: آدرس کلادفلر در دسترس نیست.');
      }
    }

    // Mode 2: Gemini (with optional Cloudflare proxy)
    final baseUrl = cfUrl.isNotEmpty ? cfUrl.replaceAll(RegExp(r'/+$'), '') : 'https://generativelanguage.googleapis.com';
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
        return const AiReplyResult(replyText: 'اتصال با موفقیت برقرار شد!');
      }
      return AiReplyResult(errorMessageFa: 'خطای سرور (${res.statusCode}).');
    } catch (_) {
      return const AiReplyResult(errorMessageFa: 'خطای شبکه: ارتباط برقرار نشد.');
    }
  }

  static Future<AiReplyResult> replyOnline({
    required String scenarioTitle,
    required String userSaid,
    required List<String> history,
    required List<String> learnedVocabulary,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    final cfUrl = prefs.getString('gemini_base_url')?.trim() ?? '';
    final apiKey = prefs.getString('gemini_api_key')?.trim() ?? '';

    if (cfUrl.isEmpty && apiKey.isEmpty) {
      return const AiReplyResult(errorMessageFa: 'حالت آفلاین فعال است.');
    }

    final vocabSlice = learnedVocabulary.take(35).join(', ');
    final prompt = '''Scenario: "$scenarioTitle". Student vocabulary: [$vocabSlice].
History: ${history.join(' | ')}
Student said: "$userSaid"
Reply naturally in 1-2 short sentences and ask a follow-up question.''';

    // Mode 1: Pure Cloudflare Workers AI
    if (cfUrl.isNotEmpty && apiKey.isEmpty) {
      try {
        final res = await http
            .post(
              Uri.parse(cfUrl),
              headers: {'Content-Type': 'application/json'},
              body: jsonEncode({'prompt': prompt}),
            )
            .timeout(const Duration(seconds: 12));
        if (res.statusCode == 200) {
          final data = jsonDecode(res.body) as Map<String, dynamic>;
          final reply = data['reply'] as String?;
          if (reply != null && reply.isNotEmpty) {
            return AiReplyResult(replyText: reply.trim());
          }
        }
        return AiReplyResult(errorMessageFa: 'خطای کلادفلر (${res.statusCode}).');
      } catch (_) {
        return const AiReplyResult(errorMessageFa: 'ارتباط با کلادفلر برقرار نشد.');
      }
    }

    // Mode 2: Gemini
    final baseUrl = cfUrl.isNotEmpty ? cfUrl.replaceAll(RegExp(r'/+$'), '') : 'https://generativelanguage.googleapis.com';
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
      return const AiReplyResult(errorMessageFa: 'ارتباط با سرور برقرار نشد.');
    }
  }
}
