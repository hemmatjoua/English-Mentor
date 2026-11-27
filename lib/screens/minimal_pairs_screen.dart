import 'package:flutter/material.dart';
import '../services/voice_service.dart';
import '../utils/responsive.dart';
import '../widgets/bidi_text.dart';

class MinimalPairsScreen extends StatefulWidget {
  const MinimalPairsScreen({super.key});

  @override
  State<MinimalPairsScreen> createState() => _MinimalPairsScreenState();
}

class _MinimalPairsScreenState extends State<MinimalPairsScreen> {
  final List<Map<String, String>> _pairs = const [
    {
      'title': 'تفاوت /θ/ و /s/',
      'a': 'think',
      'b': 'sink',
      'ipaA': '/θɪŋk/',
      'ipaB': '/sɪŋk/',
      'tipFa': 'برای think نوک زبان را بین دندان‌ها بگذار و هوا را بیرون بده؛ در sink زبان پشت دندان است.',
    },
    {
      'title': 'تفاوت /v/ و /w/',
      'a': 'very',
      'b': 'wary',
      'ipaA': '/ˈveri/',
      'ipaB': '/ˈweri/',
      'tipFa': 'برای very دندان بالا روی لب پایین می‌آید؛ برای wary لب‌ها گرد می‌شوند بدون تماس دندان.',
    },
    {
      'title': 'تفاوت /ɪ/ کوتاه و /iː/ کشیده',
      'a': 'ship',
      'b': 'sheep',
      'ipaA': '/ʃɪp/',
      'ipaB': '/ʃiːp/',
      'tipFa': 'کلمه ship خیلی کوتاه و سریع است؛ کلمه sheep کشیده‌تر تلفظ می‌شود.',
    },
    {
      'title': 'تفاوت /ð/ و /z/',
      'a': 'breathe',
      'b': 'breeze',
      'ipaA': '/briːð/',
      'ipaB': '/briːz/',
      'tipFa': 'برای breathe زبان بین دندان‌ها با لرزش است؛ برای breeze صدای ز عادی می‌دهیم.',
    },
  ];

  int _idx = 0;
  String? _quizTarget;
  String? _quizFeedback;

  void _startQuiz() {
    final p = _pairs[_idx];
    final target = (DateTime.now().millisecond % 2 == 0) ? p['a']! : p['b']!;
    setState(() {
      _quizTarget = target;
      _quizFeedback = null;
    });
    VoiceService.instance.speak(target, overrideRate: 0.38);
  }

  @override
  Widget build(BuildContext context) {
    final p = _pairs[_idx];
    return Scaffold(
      appBar: AppBar(title: const Text('تمرین جفت‌های کمینه (تلفظ فارسی‌زبان‌ها)')),
      body: ListView(
        padding: Responsive.pagePadding(context),
        children: [
          Text('چالش ${_idx + 1} از ${_pairs.length}: ${p['title']}',
              style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          Text(p['tipFa']!, style: const TextStyle(fontSize: 14.5)),
          const SizedBox(height: 16),
          Row(
            children: [
              Expanded(
                child: Card(
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        EnText(p['a']!, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        EnText(p['ipaA']!, style: const TextStyle(color: Colors.grey)),
                        IconButton.filledTonal(
                          onPressed: () => VoiceService.instance.speak(p['a']!, overrideRate: 0.35),
                          icon: const Icon(Icons.volume_up),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Card(
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        EnText(p['b']!, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        EnText(p['ipaB']!, style: const TextStyle(color: Colors.grey)),
                        IconButton.filledTonal(
                          onPressed: () => VoiceService.instance.speak(p['b']!, overrideRate: 0.35),
                          icon: const Icon(Icons.volume_up),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          FilledButton.icon(
            onPressed: _startQuiz,
            icon: const Icon(Icons.hearing),
            label: const Text('آزمون شنیداری: کدام کلمه پخش شد؟'),
          ),
          if (_quizTarget != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() {
                      _quizFeedback = _quizTarget == p['a'] ? 'دقیقاً درست تشخیص دادی!' : 'اشتباه بود؛ کلمه $_quizTarget پخش شد.';
                    }),
                    child: EnText(p['a']!),
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => setState(() {
                      _quizFeedback = _quizTarget == p['b'] ? 'دقیقاً درست تشخیص دادی!' : 'اشتباه بود؛ کلمه $_quizTarget پخش شد.';
                    }),
                    child: EnText(p['b']!),
                  ),
                ),
              ],
            ),
          ],
          if (_quizFeedback != null) ...[
            const SizedBox(height: 10),
            Text(_quizFeedback!, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8))),
          ],
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _idx > 0 ? () => setState(() { _idx--; _quizTarget = null; _quizFeedback = null; }) : null,
                child: const Text('قبلی'),
              ),
              FilledButton.tonal(
                onPressed: _idx + 1 < _pairs.length ? () => setState(() { _idx++; _quizTarget = null; _quizFeedback = null; }) : null,
                child: const Text('چالش بعدی'),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
