import 'package:flutter/material.dart';
import '../services/voice_service.dart';
import '../utils/responsive.dart';
import '../widgets/bidi_text.dart';

class IdiomsGameScreen extends StatefulWidget {
  const IdiomsGameScreen({super.key});

  @override
  State<IdiomsGameScreen> createState() => _IdiomsGameScreenState();
}

class _IdiomsGameScreenState extends State<IdiomsGameScreen> {
  final List<Map<String, String>> _idioms = const [
    {'en': 'Break a leg!', 'fa': 'موفق باشی! (اصطلاح صمیمی قبل از امتحان یا ارائه)', 'ex': 'You have a presentation today? Break a leg!'},
    {'en': 'Piece of cake', 'fa': 'مثل آب خوردن / خیلی آسان', 'ex': 'The coding test was a piece of cake.'},
    {'en': 'Hit the books', 'fa': 'جدی شروع به درس خواندن کردن', 'ex': 'I have an exam tomorrow, time to hit the books.'},
    {'en': 'Under the weather', 'fa': 'کمی کسالت داشتن / ناخوش بودن', 'ex': 'I feel a bit under the weather today.'},
    {'en': 'Call it a day', 'fa': 'کار امروز را تمام کردن / بس کردن', 'ex': "We fixed the bug, let's call it a day."},
    {'en': 'Better late than never', 'fa': 'دیر رسیدن بهتر از هرگز نرسیدن است', 'ex': 'He started learning English at 25 — better late than never.'},
  ];

  final List<Map<String, String>> _gameWords = const [
    {'word': 'DEADLINE', 'hint': 'مهلت نهایی تحویل پروژه'},
    {'word': 'SCHEDULE', 'hint': 'برنامه زمانی هفتگی'},
    {'word': 'DECISION', 'hint': 'تصمیم (با فعل make می‌آید)'},
    {'word': 'DATABASE', 'hint': 'پایگاه داده در IT'},
  ];

  int _gameIdx = 0;
  final Set<String> _guessed = {};

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final target = _gameWords[_gameIdx]['word']!;
    final masked = target.split('').map((ch) => _guessed.contains(ch) ? ch : '_').join(' ');
    final won = !masked.contains('_');

    return Scaffold(
      appBar: AppBar(title: const Text('اصطلاحات، ضرب‌المثل‌ها و بازی کلمات')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: Responsive.pagePadding(context).copyWith(bottom: 36),
          children: [
            const Text('بازی حدس کلمه (تقویت املا)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            Card(
              color: cs.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Text('راهنما: ${_gameWords[_gameIdx]['hint']}', style: TextStyle(color: cs.onPrimaryContainer)),
                    const SizedBox(height: 12),
                    EnText(masked, style: TextStyle(fontSize: 26, fontWeight: FontWeight.bold, letterSpacing: 3, color: cs.onPrimaryContainer)),
                    const SizedBox(height: 12),
                    if (won) ...[
                      const Text('آفرین! کلمه را کامل حدس زدی.', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                      TextButton(
                        onPressed: () => setState(() {
                          _gameIdx = (_gameIdx + 1) % _gameWords.length;
                          _guessed.clear();
                        }),
                        child: const Text('کلمه بعدی'),
                      ),
                    ] else
                      Directionality(
                        textDirection: TextDirection.ltr,
                        child: Wrap(
                          spacing: 4,
                          runSpacing: 4,
                          alignment: WrapAlignment.center,
                          children: 'ABCDEFGHIJKLMNOPQRSTUVWXYZ'.split('').map((l) {
                            final used = _guessed.contains(l);
                            return SizedBox(
                              width: 34,
                              height: 34,
                              child: OutlinedButton(
                                style: OutlinedButton.styleFrom(padding: EdgeInsets.zero),
                                onPressed: used ? null : () => setState(() => _guessed.add(l)),
                                child: Text(l, style: const TextStyle(fontSize: 12)),
                              ),
                            );
                          }).toList(),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const Divider(height: 28),
            const Text('اصطلاحات و ضرب‌المثل‌های پرکاربرد', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ..._idioms.map((id) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: EnText(id['en']!, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(id['fa']!),
                        EnText(id['ex']!, style: TextStyle(fontSize: 12.5, color: cs.onSurfaceVariant)),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.volume_up_outlined),
                      onPressed: () => VoiceService.instance.speak(id['ex']!),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
