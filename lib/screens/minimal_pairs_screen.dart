import 'package:flutter/material.dart';
import '../data/curriculum_data.dart';
import '../services/voice_service.dart';
import '../utils/responsive.dart';
import '../widgets/bidi_text.dart';

class MinimalPairsScreen extends StatefulWidget {
  const MinimalPairsScreen({super.key});

  @override
  State<MinimalPairsScreen> createState() => _MinimalPairsScreenState();
}

class _MinimalPairsScreenState extends State<MinimalPairsScreen> {
  int _idx = 0;
  String? _quizTarget;
  String? _quizFeedback;
  int _quizScore = 0;
  int _quizAttempts = 0;

  void _startQuiz() {
    final p = CurriculumData.minimalPairs[_idx];
    final target = (DateTime.now().millisecond % 2 == 0) ? p.a : p.b;
    setState(() {
      _quizTarget = target;
      _quizFeedback = null;
    });
    VoiceService.instance.speak(target, overrideMultiplier: 0.8);
  }

  void _answerQuiz(String choice) {
    if (_quizTarget == null) return;
    final ok = choice == _quizTarget;
    setState(() {
      _quizAttempts++;
      if (ok) _quizScore++;
      _quizFeedback = ok ? 'دقیقاً درست تشخیص دادی!' : 'اشتباه بود؛ کلمه $_quizTarget پخش شد.';
    });
  }

  @override
  Widget build(BuildContext context) {
    final pairs = CurriculumData.minimalPairs;
    final p = pairs[_idx];
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('جفت‌های کمینه (${_idx + 1} از ${pairs.length})')),
      body: SafeArea(
        top: false,
        child: ListView(
        padding: Responsive.pagePadding(context),
        children: [
          Text(p.categoryFa, style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: cs.primary)),
          const SizedBox(height: 8),
          Text(p.tipFa, style: const TextStyle(fontSize: 14.5)),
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
                        EnText(p.a, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        EnText(p.ipaA, style: TextStyle(color: cs.onSurfaceVariant)),
                        const SizedBox(height: 8),
                        IconButton.filledTonal(
                          onPressed: () => VoiceService.instance.speak(p.a, overrideMultiplier: 0.75),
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
                        EnText(p.b, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        EnText(p.ipaB, style: TextStyle(color: cs.onSurfaceVariant)),
                        const SizedBox(height: 8),
                        IconButton.filledTonal(
                          onPressed: () => VoiceService.instance.speak(p.b, overrideMultiplier: 0.75),
                          icon: const Icon(Icons.volume_up),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 18),
          FilledButton.icon(
            onPressed: _startQuiz,
            icon: const Icon(Icons.hearing),
            label: const Text('آزمون شنیداری: کدام کلمه پخش شد؟'),
          ),
          if (_quizTarget != null) ...[
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(child: OutlinedButton(onPressed: () => _answerQuiz(p.a), child: EnText(p.a))),
                const SizedBox(width: 10),
                Expanded(child: OutlinedButton(onPressed: () => _answerQuiz(p.b), child: EnText(p.b))),
              ],
            ),
          ],
          if (_quizFeedback != null) ...[
            const SizedBox(height: 10),
            Text(_quizFeedback!, style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
            Text('امتیاز تشخیص شما: $_quizScore از $_quizAttempts', style: const TextStyle(fontSize: 13)),
          ],
          const SizedBox(height: 24),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              TextButton(
                onPressed: _idx > 0 ? () => setState(() { _idx--; _quizTarget = null; _quizFeedback = null; }) : null,
                child: const Text('جفت قبلی'),
              ),
              FilledButton.tonal(
                onPressed: _idx + 1 < pairs.length ? () => setState(() { _idx++; _quizTarget = null; _quizFeedback = null; }) : null,
                child: const Text('جفت بعدی'),
              ),
            ],
          ),
        ],
      ),
      ),
    );
  }
}
