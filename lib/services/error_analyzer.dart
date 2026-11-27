class ErrorFeedback {
  final bool hasError;
  final String explanationFa;
  final String naturalAlternativeEn;
  final String category;

  const ErrorFeedback({
    required this.hasError,
    required this.explanationFa,
    required this.naturalAlternativeEn,
    required this.category,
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
        explanationFa:
            'در انگلیسی قبل از فعل‌های احساسی مثل like و love از very استفاده نمی‌کنیم؛ به جای آن really بگذار.',
        naturalAlternativeEn: 'I really like it.',
      );
    }

    if (lower.contains('do a decision') || lower.contains('do decision')) {
      return const ErrorFeedback(
        hasError: true,
        category: 'همایند اشتباه (Collocation)',
        explanationFa:
            'در انگلیسی برای «تصمیم گرفتن» به جای do از فعل make استفاده می‌شود.',
        naturalAlternativeEn: 'I need to make a decision.',
      );
    }

    if (lower.contains('do a mistake') || lower.contains('do mistake')) {
      return const ErrorFeedback(
        hasError: true,
        category: 'همایند اشتباه (Collocation)',
        explanationFa:
            'برای «اشتباه کردن» همیشه از make a mistake استفاده کن نه do.',
        naturalAlternativeEn: 'Everyone makes mistakes.',
      );
    }

    if (lower.contains('i am agree') || lower.contains("i'm agree")) {
      return const ErrorFeedback(
        hasError: true,
        category: 'فعل اضافی to be',
        explanationFa:
            'کلمه agree خودش فعل است و نیازی به am ندارد. مستقیماً بگو I agree.',
        naturalAlternativeEn: 'I agree with you.',
      );
    }

    if (RegExp(r'\b(he|she|it)\s+(go|like|want|need|work|live)\b').hasMatch(lower)) {
      return const ErrorFeedback(
        hasError: true,
        category: 'حذف s سوم‌شخص مفرد',
        explanationFa:
            'در زمان حال ساده، بعد از he / she / it فعل باید حرف s بگیرد (مثل goes یا likes).',
        naturalAlternativeEn: 'She likes coffee.',
      );
    }

    if (expected != null && expected.isNotEmpty) {
      final normIn = _normalize(clean);
      final normEx = _normalize(expected);
      if (normIn != normEx) {
        return ErrorFeedback(
          hasError: true,
          category: 'تفاوت ساختاری یا املایی',
          explanationFa: 'جمله‌ات قابل فهم است، اما شکل استاندارد و طبیعی آن این است:',
          naturalAlternativeEn: expected,
        );
      }
    }

    return const ErrorFeedback(
      hasError: false,
      category: 'صحیح و طبیعی',
      explanationFa: 'عالی! ساختار جمله کاملاً طبیعی و درست است.',
      naturalAlternativeEn: '',
    );
  }

  static String _normalize(String s) =>
      s.toLowerCase().replaceAll(RegExp(r"[^a-z0-9\s']"), '').replaceAll(RegExp(r'\s+'), ' ').trim();
}
