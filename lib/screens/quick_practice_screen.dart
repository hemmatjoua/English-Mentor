import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../services/voice_service.dart';
import '../models/lesson_models.dart';
import '../utils/responsive.dart';
import '../widgets/bidi_text.dart';

class QuickPracticeScreen extends StatefulWidget {
  final int minutes;
  const QuickPracticeScreen({super.key, this.minutes = 5});

  @override
  State<QuickPracticeScreen> createState() => _QuickPracticeScreenState();
}

class _QuickPracticeScreenState extends State<QuickPracticeScreen> {
  List<SrsCard> _cards = [];
  int _idx = 0;
  bool _showMeaning = false;

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    VoiceService.instance.stopAll();
    super.dispose();
  }

  Future<void> _load() async {
    final all = await DbService.instance.getAllCards();
    final targetCount = widget.minutes <= 5 ? 8 : 12;
    if (mounted) setState(() => _cards = all.take(targetCount).toList());
  }

  @override
  Widget build(BuildContext context) {
    if (_cards.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final c = _cards[_idx];
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text('حالت سبک ${widget.minutes} دقیقه‌ای')),
      body: Padding(
        padding: Responsive.pagePadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LinearProgressIndicator(value: (_idx + 1) / _cards.length),
            const SizedBox(height: 10),
            Text('کارت ${_idx + 1} از ${_cards.length} (بدون تایپ، فقط گوش بده و مرور کن)',
                style: TextStyle(color: cs.onSurfaceVariant)),
            const SizedBox(height: 16),
            Expanded(
              child: Card(
                elevation: 0,
                color: cs.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      EnText(c.frontEn,
                          textAlign: TextAlign.center,
                          style: TextStyle(fontSize: 23, fontWeight: FontWeight.bold, color: cs.onPrimaryContainer)),
                      const SizedBox(height: 14),
                      IconButton.filled(
                        onPressed: () => VoiceService.instance.speak(c.frontEn, overrideMultiplier: 0.85),
                        icon: const Icon(Icons.volume_up),
                      ),
                      const SizedBox(height: 20),
                      if (_showMeaning) ...[
                        Text(c.backFa, style: TextStyle(fontSize: 19, fontWeight: FontWeight.w600, color: cs.onPrimaryContainer)),
                        const SizedBox(height: 8),
                        Text(c.collocationNote, style: TextStyle(color: cs.secondary)),
                      ] else
                        TextButton(
                          onPressed: () => setState(() => _showMeaning = true),
                          child: const Text('نمایش معنی فارسی'),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () async {
                if (_idx + 1 < _cards.length) {
                  setState(() {
                    _idx += 1;
                    _showMeaning = false;
                  });
                  await VoiceService.instance.speak(_cards[_idx].frontEn);
                } else {
                  await DbService.instance.logTodayActivity(widget.minutes);
                  if (!context.mounted) return;
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(content: Text('آفرین! تمرین ${widget.minutes} دقیقه‌ای در تقویم ثبت شد.')),
                  );
                  Navigator.pop(context);
                }
              },
              child: Text(_idx + 1 < _cards.length ? 'شنیدم، بعدی' : 'ثبت اتمام (${widget.minutes} دقیقه)'),
            ),
          ],
        ),
      ),
    );
  }
}
