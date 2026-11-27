import 'dart:async';
import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import '../models/lesson_models.dart';
import '../data/curriculum_data.dart';
import '../services/voice_service.dart';
import '../services/error_analyzer.dart';
import '../services/db_service.dart';
import '../utils/responsive.dart';
import '../widgets/bidi_text.dart';

class LessonScreen extends StatefulWidget {
  final LessonItem lesson;

  const LessonScreen({super.key, required this.lesson});

  @override
  State<LessonScreen> createState() => _LessonScreenState();
}

class _LessonScreenState extends State<LessonScreen> with SingleTickerProviderStateMixin {
  late TabController _tabs;
  String _accent = VoiceService.instance.accentLocale;

  // Speaking tab state
  bool _recordingSample = false;
  bool _hasRecordedSample = false;
  bool _listeningStt = false;
  String _spokenText = '';

  // Writing tab state
  final List<String> _selectedPuzzle = [];
  late List<String> _availablePuzzle;
  bool? _puzzleCorrect;
  int _dictIdx = 0;
  final TextEditingController _dictCtrl = TextEditingController();
  ErrorFeedback? _dictFeedback;

  // Gate exam state
  final Map<int, int> _examAnswers = {};
  final TextEditingController _noteCtrl = TextEditingController();
  int _elapsedSeconds = 0;
  Timer? _focusTimer;
  bool? _examPassed;

  @override
  void initState() {
    super.initState();
    _tabs = TabController(length: 4, vsync: this);
    _availablePuzzle = List<String>.from(widget.lesson.puzzleWords)..shuffle();
    _focusTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
    DbService.instance.getLessonNote(widget.lesson.id).then((txt) {
      if (mounted) _noteCtrl.text = txt;
    });
  }

  @override
  void dispose() {
    _tabs.dispose();
    _focusTimer?.cancel();
    _noteCtrl.dispose();
    _dictCtrl.dispose();
    VoiceService.instance.stopAll();
    super.dispose();
  }

  void _showTouchDictionary(String rawWord) {
    final clean = rawWord.toLowerCase().replaceAll(RegExp(r"[^a-z']"), '');
    final info = CurriculumData.dictionary[clean];

    showModalBottomSheet(
      context: context,
      builder: (_) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: info == null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    EnText(clean, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                    const SizedBox(height: 8),
                    const Text('برای شنیدن تلفظ دقیق دکمه زیر را بزنید.'),
                    const SizedBox(height: 12),
                    FilledButton.icon(
                      onPressed: () => VoiceService.instance.speak(clean),
                      icon: const Icon(Icons.volume_up),
                      label: const Text('پخش تلفظ'),
                    ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Expanded(
                          child: EnText('${info.word}  ${info.ipa}',
                              style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        ),
                        IconButton(
                          onPressed: () => VoiceService.instance.speak(info.word),
                          icon: const Icon(Icons.volume_up, color: Color(0xFF1D4ED8)),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text('معنی در جمله: ${info.persianMeaning}',
                        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text('تفاوت و نکته: ${info.nuanceNote}',
                        style: const TextStyle(fontSize: 14, color: Color(0xFF334155))),
                    const SizedBox(height: 10),
                    EnText(info.exampleEn, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(info.exampleFa, style: const TextStyle(color: Color(0xFF64748B))),
                  ],
                ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.lesson.titleFa} (${(_elapsedSeconds ~/ 60).toString().padLeft(2, '0')}:${(_elapsedSeconds % 60).toString().padLeft(2, '0')})'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.language),
            onSelected: (loc) async {
              await VoiceService.instance.setAccent(loc);
              setState(() => _accent = loc);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'en-US', child: Text('آمریکایی (US)')),
              PopupMenuItem(value: 'en-GB', child: Text('بریتانیایی (UK)')),
              PopupMenuItem(value: 'en-AU', child: Text('استرالیایی (AU)')),
              PopupMenuItem(value: 'en-IN', child: Text('هندی (IN)')),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: const [
            Tab(text: '۱. شنیداری و دیداری'),
            Tab(text: '۲. گفتاری و مقایسه'),
            Tab(text: '۳. نوشتاری و دیکته'),
            Tab(text: '۴. آزمون پایان درس'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabs,
        children: [
          _buildListeningReadingTab(),
          _buildSpeakingTab(),
          _buildWritingTab(),
          _buildGateExamTab(),
        ],
      ),
    );
  }

  Widget _buildListeningReadingTab() {
    final reg = widget.lesson.registerVariant;
    return ListView(
      padding: Responsive.pagePadding(context),
      children: [
        Text('لهجه فعال: ${_accent.split('-').last} • روی هر کلمه انگلیسی بزن تا دیکشنری لمسی باز شود',
            style: const TextStyle(fontSize: 13, color: Color(0xFF475569))),
        const SizedBox(height: 12),
        const Text('مکالمه کامل درس', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...widget.lesson.lines.map((line) {
          final words = line.en.split(' ');
          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFE2E8F0))),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(line.speaker, style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1D4ED8))),
                      Row(
                        children: [
                          TextButton(
                            onPressed: () => VoiceService.instance.speak(line.en, overrideRate: 0.30),
                            child: const Text('آهسته 0.7x', style: TextStyle(fontSize: 12)),
                          ),
                          IconButton(
                            icon: const Icon(Icons.volume_up_outlined),
                            onPressed: () => VoiceService.instance.speak(line.en),
                          ),
                        ],
                      ),
                    ],
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: RichText(
                      text: TextSpan(
                        style: const TextStyle(fontSize: 16.5, color: Color(0xFF0F172A), height: 1.5),
                        children: words.map((w) {
                          return TextSpan(text: '$w ', recognizer: TapGestureRecognizer()..onTap = () => _showTouchDictionary(w));
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(line.fa, style: const TextStyle(color: Color(0xFF475569))),
                  if (line.connectedSpeechTip != null) ...[
                    const SizedBox(height: 6),
                    Text('نکته گفتار متصل: ${line.connectedSpeechTip}', style: const TextStyle(fontSize: 12.5, color: Color(0xFF0F766E))),
                  ],
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 16),
        const Text('داستان کوتاه شنیداری و خواندنی', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: const Color(0xFFF8FAFC),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFE2E8F0))),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                FilledButton.tonalIcon(
                  onPressed: () => VoiceService.instance.speak(widget.lesson.storySentencesEn.join(' ')),
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('پخش کل داستان'),
                ),
                const SizedBox(height: 10),
                ...List.generate(widget.lesson.storySentencesEn.length, (i) {
                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EnText(widget.lesson.storySentencesEn[i], style: const TextStyle(fontWeight: FontWeight.w500)),
                        Text(widget.lesson.storySentencesFa[i], style: const TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                      ],
                    ),
                  );
                }),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const Text('مقایسه لحن (رسمی / روزمره / خودمونی)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          color: const Color(0xFFEFF6FF),
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reg.meaningFa, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                const Text('رسمی (ایمیل/استاد):', style: TextStyle(fontSize: 12.5, color: Color(0xFF475569))),
                EnText(reg.formalEn, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                const Text('روزمره استاندارد:', style: TextStyle(fontSize: 12.5, color: Color(0xFF475569))),
                EnText(reg.neutralEn, style: const TextStyle(fontWeight: FontWeight.w600)),
                const SizedBox(height: 6),
                const Text('محاوره‌ای و خودمونی:', style: TextStyle(fontSize: 12.5, color: Color(0xFF475569))),
                EnText(reg.casualEn, style: const TextStyle(fontWeight: FontWeight.w600, color: Color(0xFF0F766E))),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        const SizedBox(height: 12),
        const Text('دفترچه یادداشت شخصی این درس', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: _noteCtrl,
          maxLines: 2,
          decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'نکته یا مثال شخصی خودت را اینجا بنویس...'),
        ),
        const SizedBox(height: 6),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: () async {
              await DbService.instance.saveLessonNote(widget.lesson.id, _noteCtrl.text);
              if (mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('یادداشت ذخیره شد.')));
            },
            child: const Text('ذخیره یادداشت'),
          ),
        ),
        const SizedBox(height: 10),
        FilledButton(onPressed: () => _tabs.animateTo(1), child: const Text('ادامه به بخش گفتاری')),
      ],
    );
  }

  Widget _buildSpeakingTab() {
    final target = widget.lesson.lines[1].en;
    final tWords = target.toLowerCase().replaceAll(RegExp(r"[^a-z0-9\s']"), '').split(RegExp(r'\s+'));
    final sWords = _spokenText.toLowerCase().replaceAll(RegExp(r"[^a-z0-9\s']"), '').split(RegExp(r'\s+')).toSet();

    return ListView(
      padding: Responsive.pagePadding(context),
      children: [
        const Text('مقایسه مستقیم صدای خودت با گوینده اصلی', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        EnText(target, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            FilledButton.tonalIcon(
              onPressed: () => VoiceService.instance.speak(target),
              icon: const Icon(Icons.volume_up),
              label: const Text('۱. شنیدن گوینده اصلی'),
            ),
            ElevatedButton.icon(
              onPressed: () async {
                if (_recordingSample) {
                  await VoiceService.instance.stopRecordingSample();
                  setState(() {
                    _recordingSample = false;
                    _hasRecordedSample = true;
                  });
                } else {
                  await VoiceService.instance.startRecordingSample();
                  setState(() => _recordingSample = true);
                }
              },
              icon: Icon(_recordingSample ? Icons.stop : Icons.fiber_manual_record, color: Colors.red),
              label: Text(_recordingSample ? 'توقف ضبط' : '۲. ضبط صدای من'),
            ),
            if (_hasRecordedSample)
              OutlinedButton.icon(
                onPressed: () => VoiceService.instance.playLastRecording(),
                icon: const Icon(Icons.play_circle_outline),
                label: const Text('۳. شنیدن صدای خودم'),
              ),
          ],
        ),
        const Divider(height: 32),
        const Text('تشخیص گفتار و امتیاز کلمه‌به‌کلمه', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        FilledButton.icon(
          onPressed: () async {
            if (_listeningStt) {
              await VoiceService.instance.stopListening();
              setState(() => _listeningStt = false);
            } else {
              setState(() => _listeningStt = true);
              await VoiceService.instance.startListening(
                onResult: (txt, isFinal) {
                  setState(() {
                    _spokenText = txt;
                    if (isFinal) _listeningStt = false;
                  });
                },
              );
            }
          },
          icon: Icon(_listeningStt ? Icons.stop : Icons.mic),
          label: Text(_listeningStt ? 'توقف شنود' : 'شروع تشخیص تلفظ'),
        ),
        if (_spokenText.isNotEmpty) ...[
          const SizedBox(height: 12),
          Directionality(
            textDirection: TextDirection.ltr,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: tWords.map((w) {
                final ok = sWords.contains(w);
                return Chip(
                  backgroundColor: ok ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
                  label: Text(w, style: TextStyle(color: ok ? const Color(0xFF166534) : const Color(0xFF991B1B))),
                );
              }).toList(),
            ),
          ),
        ],
        const SizedBox(height: 20),
        FilledButton(onPressed: () => _tabs.animateTo(2), child: const Text('ادامه به بخش نوشتاری')),
      ],
    );
  }

  Widget _buildWritingTab() {
    final dictSentence = widget.lesson.dictationSentences[_dictIdx % widget.lesson.dictationSentences.length];

    return ListView(
      padding: Responsive.pagePadding(context),
      children: [
        const Text('۱. جمله‌سازی پازلی (Word Bank)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        Text(widget.lesson.puzzlePromptFa),
        const SizedBox(height: 10),
        Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: const Color(0xFFCBD5E1)),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _selectedPuzzle.asMap().entries.map((e) {
                return ActionChip(
                  label: Text(e.value),
                  onPressed: () {
                    setState(() {
                      _availablePuzzle.add(_selectedPuzzle.removeAt(e.key));
                      _puzzleCorrect = null;
                    });
                  },
                );
              }).toList(),
            ),
          ),
        ),
        const SizedBox(height: 10),
        Directionality(
          textDirection: TextDirection.ltr,
          child: Wrap(
            spacing: 6,
            runSpacing: 6,
            children: _availablePuzzle.asMap().entries.map((e) {
              return ActionChip(
                backgroundColor: const Color(0xFFEFF6FF),
                label: Text(e.value),
                onPressed: () {
                  setState(() {
                    _selectedPuzzle.add(_availablePuzzle.removeAt(e.key));
                  });
                },
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 10),
        FilledButton.tonal(
          onPressed: () {
            final built = _selectedPuzzle.join(' ').trim();
            setState(() => _puzzleCorrect = built == widget.lesson.puzzleAnswerEn);
          },
          child: const Text('بررسی جمله پازلی'),
        ),
        if (_puzzleCorrect != null)
          Padding(
            padding: const EdgeInsets.only(top: 8),
            child: Text(
              _puzzleCorrect! ? 'آفرین! ترتیب جمله کاملاً درست است.' : 'نزدیک بود؛ به ترتیب استاندارد انگلیسی دقت کن.',
              style: TextStyle(color: _puzzleCorrect! ? const Color(0xFF15803D) : const Color(0xFFB91C1C), fontWeight: FontWeight.bold),
            ),
          ),
        const Divider(height: 32),
        Text('۲. دیکته شنیداری (جمله ${_dictIdx + 1} از ${widget.lesson.dictationSentences.length})',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
          children: [
            FilledButton.tonalIcon(
              onPressed: () => VoiceService.instance.speak(dictSentence),
              icon: const Icon(Icons.hearing),
              label: const Text('پخش صوت دیکته'),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () {
                setState(() {
                  _dictIdx = (_dictIdx + 1) % widget.lesson.dictationSentences.length;
                  _dictCtrl.clear();
                  _dictFeedback = null;
                });
              },
              child: const Text('جمله بعدی'),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Directionality(
          textDirection: TextDirection.ltr,
          child: TextField(
            controller: _dictCtrl,
            decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Type what you hear...'),
          ),
        ),
        const SizedBox(height: 10),
        FilledButton(
          onPressed: () async {
            final fb = ErrorAnalyzer.analyze(_dictCtrl.text, expected: dictSentence);
            if (fb.hasError) {
              await DbService.instance.logErrorAndAdapt(fb.category, _dictCtrl.text, fb.naturalAlternativeEn);
            }
            setState(() => _dictFeedback = fb);
          },
          child: const Text('تحلیل خطا'),
        ),
        if (_dictFeedback != null)
          Padding(
            padding: const EdgeInsets.only(top: 10),
            child: Text('${_dictFeedback!.category}: ${_dictFeedback!.explanationFa} ${_dictFeedback!.naturalAlternativeEn}',
                style: TextStyle(color: _dictFeedback!.hasError ? const Color(0xFFB91C1C) : const Color(0xFF15803D))),
          ),
        const SizedBox(height: 20),
        FilledButton(onPressed: () => _tabs.animateTo(3), child: const Text('ورود به آزمون پایان درس')),
      ],
    );
  }

  Widget _buildGateExamTab() {
    final questions = widget.lesson.gateExam;
    return ListView(
      padding: Responsive.pagePadding(context),
      children: [
        const Text('آزمون کوتاه پایان درس (برای بازشدن درس بعدی)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 6),
        const Text('در صورت خطا هیچ قلبی کم نمی‌شود و بلافاصله می‌توانید دوباره امتحان دهید.', style: TextStyle(fontSize: 13, color: Color(0xFF475569))),
        const SizedBox(height: 14),
        ...List.generate(questions.length, (qIdx) {
          final q = questions[qIdx];
          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 12),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('سؤال ${qIdx + 1}: ${q.promptFa}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  const SizedBox(height: 6),
                  ...List.generate(q.optionsEn.length, (optIdx) {
                    return RadioListTile<int>(
                      value: optIdx,
                      groupValue: _examAnswers[qIdx],
                      title: EnText(q.optionsEn[optIdx]),
                      onChanged: (v) => setState(() => _examAnswers[qIdx] = v!),
                    );
                  }),
                ],
              ),
            ),
          );
        }),
        FilledButton(
          onPressed: () async {
            int score = 0;
            for (int i = 0; i < questions.length; i++) {
              if (_examAnswers[i] == questions[i].correctIndex) score++;
            }
            final passed = score >= questions.length;
            if (passed) {
              await DbService.instance.markLessonCompleted(widget.lesson.id, score);
              await DbService.instance.logTodayActivity(20);
              final nextOrder = widget.lesson.order;
              if (nextOrder < CurriculumData.lessons.length) {
                await DbService.instance.feedLessonCardsToFsrs(CurriculumData.lessons[nextOrder]);
              }
            }
            setState(() => _examPassed = passed);
          },
          child: const Text('ثبت آزمون و تکمیل درس'),
        ),
        if (_examPassed == true) ...[
          const SizedBox(height: 12),
          const Text('تبریک! آزمون با موفقیت قبول شد و درس بعدی باز شد.',
              style: TextStyle(color: Color(0xFF15803D), fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          if (widget.lesson.order < CurriculumData.lessons.length)
            FilledButton.tonal(
              onPressed: () {
                final nextLesson = CurriculumData.lessons[widget.lesson.order];
                Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LessonScreen(lesson: nextLesson)));
              },
              child: const Text('رفتن به درس بعدی'),
            ),
        ] else if (_examPassed == false) ...[
          const SizedBox(height: 12),
          const Text('یکی از پاسخ‌ها اشتباه بود؛ گزینه‌ها را مرور کن و دوباره بزن.',
              style: TextStyle(color: Color(0xFFB91C1C), fontWeight: FontWeight.bold)),
        ],
      ],
    );
  }
}
