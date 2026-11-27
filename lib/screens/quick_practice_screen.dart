import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../services/voice_service.dart';
import '../models/lesson_models.dart';
import '../widgets/bidi_text.dart';

class QuickPracticeScreen extends StatefulWidget {
  const QuickPracticeScreen({super.key});

  @override
  State<QuickPracticeScreen> createState() => _QuickPracticeScreenState();
}

class _QuickPracticeScreenState extends State<QuickPracticeScreen> {
  List<SrsCard> _cards = [];
  int _idx = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final all = await DbService.instance.getAllCards();
    if (mounted) setState(() => _cards = all.take(5).toList());
  }

  @override
  Widget build(BuildContext context) {
    if (_cards.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final c = _cards[_idx];

    return Scaffold(
      appBar: AppBar(title: const Text('تمرین سبک ۲ دقیقه‌ای')),
      body: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('کارت ${_idx + 1} از ${_cards.length} (بدون تایپ، مناسب خستگی)',
                style: const TextStyle(color: Color(0xFF475569))),
            const SizedBox(height: 24),
            Expanded(
              child: Card(
                elevation: 0,
                color: const Color(0xFFEFF6FF),
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      EnText(c.frontEn,
                          textAlign: TextAlign.center,
                          style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 12),
                      IconButton.filled(
                        onPressed: () => VoiceService.instance.speak(c.frontEn),
                        icon: const Icon(Icons.volume_up),
                      ),
                      const SizedBox(height: 20),
                      Text(c.backFa, style: const TextStyle(fontSize: 19, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 8),
                      Text(c.collocationNote, style: const TextStyle(color: Color(0xFF0F766E))),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                if (_idx + 1 < _cards.length) {
                  setState(() => _idx += 1);
                  await VoiceService.instance.speak(_cards[_idx].frontEn);
                } else {
                  await DbService.instance.logTodayActivity(2);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    const SnackBar(content: Text('آفرین! تمرین ۲ دقیقه‌ای ثبت شد و ریتمت حفظ شد.')),
                  );
                  Navigator.pop(context);
                }
              },
              child: Text(_idx + 1 < _cards.length ? 'شنیدم و بلدم، بعدی' : 'تکمیل تمرین ۲ دقیقه‌ای'),
            ),
          ],
        ),
      ),
    );
  }
}
