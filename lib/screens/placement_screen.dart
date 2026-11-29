import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/voice_service.dart';
import '../services/db_service.dart';
import '../models/lesson_models.dart';
import '../utils/responsive.dart';
import '../widgets/bidi_text.dart';

class PlacementScreen extends StatefulWidget {
  const PlacementScreen({super.key});

  @override
  State<PlacementScreen> createState() => _PlacementScreenState();
}

class _PlacementScreenState extends State<PlacementScreen> {
  int _qIdx = 0;
  final Map<String, int> _skillCorrect = {'واژگان': 0, 'گرامر': 0, 'شنیداری': 0, 'خطاهای رایج': 0};
  final Map<String, int> _skillTotal = {'واژگان': 0, 'گرامر': 0, 'شنیداری': 0, 'خطاهای رایج': 0};

  final List<Map<String, dynamic>> _questions = [
    {'skill': 'واژگان', 'promptFa': 'کدام کلمه به معنی «مهلت نهایی تحویل تکلیف» است؟', 'audio': 'deadline', 'options': ['schedule', 'deadline', 'receipt', 'بلد نیستم'], 'correct': 1},
    {'skill': 'گرامر', 'promptFa': 'کدام جمله از نظر گرامری کاملاً درست است؟', 'audio': 'She likes morning coffee.', 'options': ['She like coffee.', 'She likes coffee.', 'She is like coffee.', 'بلد نیستم'], 'correct': 1},
    {'skill': 'خطاهای رایج', 'promptFa': 'معادل طبیعی «خیلی این کلاس را دوست دارم» کدام است؟', 'audio': 'I really like this class.', 'options': ['I very like this class.', 'I really like this class.', 'I am very like this class.', 'بلد نیستم'], 'correct': 1},
    {'skill': 'شنیداری', 'promptFa': 'گوش بده؛ عبارت شنیده‌شده به چه معناست؟', 'audio': 'What are you gonna get today?', 'options': ['ساعت چنده؟', 'امروز چی سفارش میدی؟', 'کتابخانه کجاست؟', 'بلد نیستم'], 'correct': 1},
    {'skill': 'خطاهای رایج', 'promptFa': 'کدام فعل برای «تصمیم گرفتن» درست است؟', 'audio': 'make a decision', 'options': ['do a decision', 'make a decision', 'say a decision', 'بلد نیستم'], 'correct': 1},
    {'skill': 'گرامر', 'promptFa': 'جمله درست برای «من با تو موافقم» کدام است؟', 'audio': 'I agree with you.', 'options': ['I am agree with you.', 'I agree with you.', 'I agreeing with you.', 'بلد نیستم'], 'correct': 1},
    {'skill': 'واژگان', 'promptFa': 'اگر توان مالی خرید چیزی را نداریم چه می‌گوییم؟', 'audio': "I can't afford it.", 'options': ["I can't afford it.", "I can't borrow it.", "I can't receipt it.", 'بلد نیستم'], 'correct': 0},
    {'skill': 'شنیداری', 'promptFa': 'گوش بده؛ کدام مسیر را گفت؟', 'audio': 'Go straight for two blocks, then turn left.', 'options': ['مستقیم برو و بپیچ چپ', 'برگرد عقب و بپیچ راست', 'سوار اتوبوس شو', 'بلد نیستم'], 'correct': 0},
    {'skill': 'گرامر', 'promptFa': 'کدام جمله درباره گذشته درست است؟', 'audio': 'Yesterday I went to campus.', 'options': ['Yesterday I go to campus.', 'Yesterday I went to campus.', 'Yesterday I going to campus.', 'بلد نیستم'], 'correct': 1},
    {'skill': 'واژگان', 'promptFa': 'معادل بریتانیایی کلمه elevator (آسانسور) چیست؟', 'audio': 'Take the lift.', 'options': ['flat', 'lift', 'underground', 'بلد نیستم'], 'correct': 1},
    {'skill': 'خطاهای رایج', 'promptFa': 'برای بیان کاری که مدام قطع می‌شود (مثل اینترنت) کدام درست است؟', 'audio': 'The Wi-Fi keeps disconnecting.', 'options': ['The Wi-Fi keeps disconnecting.', 'The Wi-Fi stays disconnect.', 'The Wi-Fi very disconnects.', 'بلد نیستم'], 'correct': 0},
    {'skill': 'شنیداری', 'promptFa': 'گوش بده؛ فرد چه درخواستی داشت؟', 'audio': 'Could we reschedule for Thursday?', 'options': ['لغو کامل قرار', 'جابه‌جایی قرار به پنج‌شنبه', 'پرسیدن آدرس کافه', 'بلد نیستم'], 'correct': 1},
  ];

  Future<void> _select(int idx) async {
    final q = _questions[_qIdx];
    final skill = q['skill'] as String;
    _skillTotal[skill] = (_skillTotal[skill] ?? 0) + 1;
    if (idx == q['correct']) {
      _skillCorrect[skill] = (_skillCorrect[skill] ?? 0) + 1;
    }

    if (_qIdx + 1 < _questions.length) {
      setState(() => _qIdx += 1);
    } else {
      await _finishAndDiagnose();
    }
  }

  Future<void> _finishAndDiagnose() async {
    final totalCorrect = _skillCorrect.values.fold<int>(0, (a, b) => a + b);
    final level = totalCorrect <= 3
        ? 'A0 (پایه صفر)'
        : (totalCorrect <= 7 ? 'A1 (مبتدی)' : (totalCorrect <= 10 ? 'A2 (مکالمه پایه)' : 'B1 (پیشرفته)'));

    final weakSkills = <String>[];
    final strongSkills = <String>[];
    _skillTotal.forEach((k, tot) {
      final cor = _skillCorrect[k] ?? 0;
      if (tot > 0 && (cor / tot) < 0.6) {
        weakSkills.add(k);
        DbService.instance.upsertCard(SrsCard(
          id: 'diag_${k.hashCode}',
          frontEn: k == 'گرامر' ? 'She likes coffee. / I agree.' : 'I really like it. / make a decision',
          backFa: 'تقویت جبرانی تعیین سطح ($k)',
          exampleEn: 'I really like practicing every day.',
          clozeEn: 'We need to ___ a decision.',
          clozeAnswer: 'make',
          collocationNote: 'تزریق خودکار از آزمون تعیین سطح',
          isActiveMastered: false,
          isBookmarked: true,
          stability: 0.8,
          difficulty: 6.0,
          reps: 0,
          lapses: 0,
          dueDate: DateTime.now(),
        ));
      } else {
        strongSkills.add(k);
      }
    });

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('user_level', level);
    if (!mounted) return;

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('کارنامه تحلیلی تعیین سطح'),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('امتیاز کل: $totalCorrect از ${_questions.length}', style: const TextStyle(fontWeight: FontWeight.bold)),
              Text('سطح پیشنهادی: $level', style: const TextStyle(fontWeight: FontWeight.bold)),
              const SizedBox(height: 10),
              Text('نقاط قوت: ${strongSkills.isEmpty ? "در حال ساخت پایه" : strongSkills.join("، ")}'),
              const SizedBox(height: 6),
              Text('نقاط ضعف (جبرانی فعال شد): ${weakSkills.isEmpty ? "عالی، بدون ضعف جدی!" : weakSkills.join("، ")}'),
            ],
          ),
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.pop(context), child: const Text('تایید و شروع')),
        ],
      ),
    );
    if (mounted) Navigator.pop(context, level);
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_qIdx];
    final options = q['options'] as List<String>;

    return Scaffold(
      appBar: AppBar(title: Text('تعیین سطح تحلیلی (${_qIdx + 1} از ${_questions.length})')),
      body: SafeArea(
        top: false,
        child: Padding(
        padding: Responsive.pagePadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(value: (_qIdx + 1) / _questions.length),
            const SizedBox(height: 12),
            Text('بخش: ${q['skill']}', style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Text(q['promptFa'] as String, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 10),
            if (q['audio'] != null)
              Align(
                alignment: Alignment.centerRight,
                child: FilledButton.tonalIcon(
                  onPressed: () => VoiceService.instance.speak(q['audio'] as String),
                  icon: const Icon(Icons.volume_up),
                  label: const Text('پخش صوت سؤال'),
                ),
              ),
            const SizedBox(height: 14),
            ...List.generate(options.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16)),
                  onPressed: () => _select(i),
                  child: Text(options[i], style: const TextStyle(fontSize: 15)),
                ),
              );
            }),
          ],
        ),
      ),
      ),
    );
  }
}
