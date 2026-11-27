import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/voice_service.dart';
import '../widgets/bidi_text.dart';

class PlacementScreen extends StatefulWidget {
  const PlacementScreen({super.key});

  @override
  State<PlacementScreen> createState() => _PlacementScreenState();
}

class _PlacementScreenState extends State<PlacementScreen> {
  int _qIdx = 0;
  int _score = 0;

  final List<Map<String, dynamic>> _questions = [
    {
      'promptFa': 'کدام جمله برای سفارش محترمانه قهوه طبیعی‌تر است؟',
      'audio': 'Can I grab an iced coffee, please?',
      'options': ['Can I grab an iced coffee, please?', 'Give me coffee now.', 'I am want coffee.'],
      'correct': 0,
    },
    {
      'promptFa': 'معادل طبیعیِ «خیلی دوستش دارم» کدام است؟',
      'audio': 'I really like it.',
      'options': ['I very like it.', 'I really like it.', 'I am like it.'],
      'correct': 1,
    },
    {
      'promptFa': 'برای «تصمیم گرفتن» کدام فعل به کار می‌رود؟',
      'audio': 'We need to make a decision.',
      'options': ['do a decision', 'make a decision', 'say a decision'],
      'correct': 1,
    },
    {
      'promptFa': 'در مکالمه سریع، عبارت gonna مخفف چیست؟',
      'audio': 'What are you gonna do?',
      'options': ['got to', 'going to', 'want to'],
      'correct': 1,
    },
  ];

  Future<void> _answer(int selectedIdx) async {
    if (selectedIdx == _questions[_qIdx]['correct']) {
      _score += 1;
    }
    await _next();
  }

  Future<void> _next() async {
    if (_qIdx + 1 < _questions.length) {
      setState(() => _qIdx += 1);
    } else {
      final level = _score <= 1 ? 'A0 (پایه صفر)' : (_score <= 3 ? 'A1+ (مبتدی رو به جلو)' : 'A2 (آماده مکالمه)');
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('user_level', level);
      if (!mounted) return;
      await showDialog(
        context: context,
        builder: (_) => AlertDialog(
          title: const Text('نتیجه تعیین سطح کم‌استرس'),
          content: Text('سطح پیشنهادی شروع شما: $level\nمسیر ۴ روز اصلی بر همین اساس تنظیم شد.'),
          actions: [
            FilledButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('شروع مسیر'),
            ),
          ],
        ),
      );
      if (mounted) Navigator.pop(context, level);
    }
  }

  @override
  Widget build(BuildContext context) {
    final q = _questions[_qIdx];
    final options = q['options'] as List<String>;

    return Scaffold(
      appBar: AppBar(title: Text('تعیین سطح سریع (${_qIdx + 1} از ${_questions.length})')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(value: (_qIdx + 1) / _questions.length),
            const SizedBox(height: 20),
            Text(q['promptFa'] as String, style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 12),
            Align(
              alignment: Alignment.centerRight,
              child: TextButton.icon(
                onPressed: () => VoiceService.instance.speak(q['audio'] as String),
                icon: const Icon(Icons.volume_up),
                label: const Text('شنیدن صوت راهنما'),
              ),
            ),
            const SizedBox(height: 12),
            ...List.generate(options.length, (i) {
              return Padding(
                padding: const EdgeInsets.only(bottom: 10),
                child: OutlinedButton(
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 16),
                    alignment: Alignment.centerLeft,
                  ),
                  onPressed: () => _answer(i),
                  child: EnText(options[i], style: const TextStyle(fontSize: 15.5)),
                ),
              );
            }),
            const Spacer(),
            TextButton(
              onPressed: _next,
              child: const Text('این را بلد نیستم / رد شو (بدون جریمه)'),
            ),
          ],
        ),
      ),
    );
  }
}
