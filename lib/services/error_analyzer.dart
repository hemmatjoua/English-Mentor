enum WordDiffState { match, wrong, missing }

class WordDiffToken {
  final String word;
  final WordDiffState state;
  const WordDiffToken(this.word, this.state);
}

class ErrorFeedback {
  final bool hasError;
  final String explanationFa;
  final String naturalAlternativeEn;
  final String category;
  final List<WordDiffToken> diffTokens;

  const ErrorFeedback({
    required this.hasError,
    required this.explanationFa,
    required this.naturalAlternativeEn,
    required this.category,
    this.diffTokens = const [],
  });
}

class ErrorAnalyzer {
  static ErrorFeedback analyze(String input, {String? expected}) {
    final clean = input.trim();
    final lower = clean.toLowerCase();

    if (lower.contains('very like') || lower.contains('very love')) {
      return const ErrorFeedback(
        hasError: true,
        category: 'تداخل ترجمه فارسی (قید شدت)',
        explanationFa: 'قبل از فعل‌های احساسی مثل like و love به جای very از really استفاده کن.',
        naturalAlternativeEn: 'I really like it.',
      );
    }

    if (lower.contains('do a decision') || lower.contains('do decision')) {
      return const ErrorFeedback(
        hasError: true,
        category: 'همایند اشتباه (Collocation)',
        explanationFa: 'برای «تصمیم گرفتن» به جای do از فعل make استفاده می‌شود.',
        naturalAlternativeEn: 'I need to make a decision.',
      );
    }

    if (lower.contains('do a mistake') || lower.contains('do mistake')) {
      return const ErrorFeedback(
        hasError: true,
        category: 'همایند اشتباه (Collocation)',
        explanationFa: 'برای «اشتباه کردن» همیشه از make a mistake استفاده کن.',
        naturalAlternativeEn: 'Everyone makes mistakes.',
      );
    }

    if (lower.contains('i am agree') || lower.contains("i'm agree")) {
      return const ErrorFeedback(
        hasError: true,
        category: 'فعل اضافی to be',
        explanationFa: 'agree خودش فعل است و نیازی به am ندارد. بگو I agree.',
        naturalAlternativeEn: 'I agree with you.',
      );
    }

    if (RegExp(r'\b(he|she|it)\s+(go|like|want|need|work|live)\b').hasMatch(lower)) {
      return const ErrorFeedback(
        hasError: true,
        category: 'حذف s سوم‌شخص مفرد',
        explanationFa: 'بعد از he / she / it در حال ساده، فعل باید s بگیرد (مثل goes یا likes).',
        naturalAlternativeEn: 'She likes coffee.',
      );
    }

    if (expected != null && expected.isNotEmpty) {
      final exTokens = _tokenize(expected);
      final inTokens = _tokenize(clean);
      final tokens = <WordDiffToken>[];
      bool anyError = false;

      for (int i = 0; i < exTokens.length; i++) {
        final expW = exTokens[i];
        if (i < inTokens.length) {
          if (inTokens[i] == expW) {
            tokens.add(WordDiffToken(expW, WordDiffState.match));
          } else {
            anyError = true;
            tokens.add(WordDiffToken('${inTokens[i]} -> $expW', WordDiffState.wrong));
          }
        } else {
          anyError = true;
          tokens.add(WordDiffToken(expW, WordDiffState.missing));
        }
      }

      if (anyError || inTokens.length != exTokens.length) {
        return ErrorFeedback(
          hasError: true,
          category: 'تحلیل کلمه‌به‌کلمه دیکته',
          explanationFa: 'کلمات سبز درست، قرمز اشتباه و نارنجی جاافتاده هستند. شکل کامل صحیح:',
          naturalAlternativeEn: expected,
          diffTokens: tokens,
        );
      }
    }

    return const ErrorFeedback(
      hasError: false,
      category: 'صحیح و طبیعی',
      explanationFa: 'عالی! جمله کاملاً دقیق و درست نوشته شده است.',
      naturalAlternativeEn: '',
    );
  }

  /// Phonetic-tolerant similarity score (0..100) for Android STT comparison
  static int phoneticSimilarity(String target, String spoken) {
    final t = _tokenize(target);
    final s = _tokenize(spoken);
    if (t.isEmpty) return 0;
    int hits = 0;
    for (final w in t) {
      final codeW = _soundex(w);
      if (s.any((sw) => sw == w || _soundex(sw) == codeW)) {
        hits++;
      }
    }
    return ((hits / t.length) * 100).round();
  }

  static String _soundex(String s) {
    if (s.isEmpty) return '';
    final clean = s.toLowerCase().replaceAll(RegExp(r'[^a-z]'), '');
    if (clean.isEmpty) return '';
    final first = clean[0];
    var rest = clean.substring(1).replaceAll(RegExp(r'[aeiouyhw]'), '');
    rest = rest
        .replaceAll(RegExp(r'[bfpv]'), '1')
        .replaceAll(RegExp(r'[cgjkqsxz]'), '2')
        .replaceAll(RegExp(r'[dt]'), '3')
        .replaceAll('l', '4')
        .replaceAll(RegExp(r'[mn]'), '5')
        .replaceAll('r', '6');
    return (first + rest).padRight(4, '0').substring(0, 4);
  }

  static List<String> _tokenize(String s) => s
      .toLowerCase()
      .replaceAll(RegExp(r"[^a-z0-9\s']"), '')
      .split(RegExp(r'\s+'))
      .where((e) => e.isNotEmpty)
      .toList();
}
