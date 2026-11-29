import 'package:flutter/material.dart';
import '../models/lesson_models.dart';
import '../services/db_service.dart';
import '../services/voice_service.dart';
import '../utils/responsive.dart';
import '../widgets/bidi_text.dart';

class QuickPracticeScreen extends StatefulWidget {
  final int minutes;
  final LessonItem lesson;
  const QuickPracticeScreen({super.key, required this.minutes, required this.lesson});

  @override
  State<QuickPracticeScreen> createState() => _QuickPracticeScreenState();
}

class _QuickPracticeScreenState extends State<QuickPracticeScreen> {
  late List<VocabPreviewItem> _items;
  int _idx = 0;
  bool _showMeaning = false;
  late final DateTime _startedAt;

  @override
  void initState() {
    super.initState();
    _startedAt = DateTime.now();
    _items = widget.minutes <= 5
        ? List<VocabPreviewItem>.from(widget.lesson.vocabPreview)
        : [
            ...widget.lesson.vocabPreview,
            ...widget.lesson.lines.take(4).map((l) => VocabPreviewItem(
                  enUs: l.enUs,
                  enUk: l.enUk,
                  fa: l.fa,
                  exampleEn: l.enUs,
                  tipFa: l.connectedSpeechTip ?? widget.lesson.grammarTitleFa,
                )),
          ];
  }

  @override
  void dispose() {
    VoiceService.instance.stopAll();
    super.dispose();
  }

  Future<void> _advance({bool repeatLater = false}) async {
    if (repeatLater) {
      _items.add(_items[_idx]);
    }
    if (_idx + 1 < _items.length) {
      setState(() {
        _idx += 1;
        _showMeaning = false;
      });
      final txt = VoiceService.instance.accentLocale == 'en-GB' ? _items[_idx].enUk : _items[_idx].enUs;
      await VoiceService.instance.speak(txt, overrideMultiplier: 0.85);
    } else {
      final realMins = DateTime.now().difference(_startedAt).inMinutes.clamp(1, widget.minutes);
      await DbService.instance.logTodayActivity(realMins);
      await DbService.instance.feedLessonCardsToFsrs(widget.lesson);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('آفرین! $realMins دقیقه تمرین واقعی در تقویم ثبت شد.')),
      );
      Navigator.pop(context);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final current = _items[_idx];
    final enText = VoiceService.instance.accentLocale == 'en-GB' ? current.enUk : current.enUs;

    return Scaffold(
      appBar: AppBar(title: Text(widget.minutes <= 5 ? 'مرور سوایپی: ${widget.lesson.topicFa}' : 'مینی‌درس: ${widget.lesson.topicFa}')),
      body: SafeArea(
        top: false,
        child: Padding(
          padding: Responsive.pagePadding(context).copyWith(bottom: 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              LinearProgressIndicator(value: (_idx + 1) / _items.length),
              const SizedBox(height: 10),
              Text(
                'کارت ${_idx + 1} از ${_items.length} • بکش به راست (بلدم) یا چپ (تکرار شود)',
                style: TextStyle(color: cs.onSurfaceVariant, fontSize: 13),
              ),
              const SizedBox(height: 16),
              Expanded(
                child: Dismissible(
                  key: ValueKey('$_idx-${current.enUs}'),
                  onDismissed: (dir) => _advance(repeatLater: dir == DismissDirection.startToEnd ? false : true),
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 24),
                    decoration: BoxDecoration(color: Colors.green.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
                    child: const Text('بلدم!', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold, fontSize: 18)),
                  ),
                  secondaryBackground: Container(
                    alignment: Alignment.centerLeft,
                    padding: const EdgeInsets.only(left: 24),
                    decoration: BoxDecoration(color: Colors.orange.withValues(alpha: 0.2), borderRadius: BorderRadius.circular(16)),
                    child: const Text('تکرار شود', style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold, fontSize: 18)),
                  ),
                  child: Card(
                    color: cs.primaryContainer,
                    child: Padding(
                      padding: const EdgeInsets.all(24),
                      child: Center(
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            EnText(enText,
                                textAlign: TextAlign.center,
                                style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold, color: cs.onPrimaryContainer)),
                            const SizedBox(height: 14),
                            IconButton.filled(
                              onPressed: () => VoiceService.instance.speak(enText, overrideMultiplier: 0.85),
                              icon: const Icon(Icons.volume_up),
                            ),
                            const SizedBox(height: 18),
                            if (_showMeaning) ...[
                              Text(current.fa, style: TextStyle(fontSize: 18.5, fontWeight: FontWeight.w600, color: cs.onPrimaryContainer)),
                              const SizedBox(height: 8),
                              Text(current.tipFa, style: TextStyle(color: cs.secondary)),
                            ] else
                              TextButton(
                                onPressed: () => setState(() => _showMeaning = true),
                                child: const Text('نمایش معنی و نکته'),
                              ),
                          ],
                        ),
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(child: OutlinedButton(onPressed: () => _advance(repeatLater: true), child: const Text('تکرار شود'))),
                  const SizedBox(width: 10),
                  Expanded(child: FilledButton(onPressed: () => _advance(repeatLater: false), child: const Text('بلدم، بعدی'))),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
