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
  double _speedMult = VoiceService.instance.speedMultiplier;

  bool _recordingSample = false;
  bool _hasRecordedSample = false;
  bool _listeningStt = false;
  String _spokenText = '';
  int _speakIdx = 0;
  late bool _showTranslations;

  int _puzzleIdx = 0;
  final List<String> _selectedPuzzle = [];
  late List<String> _availablePuzzle;
  bool? _puzzleCorrect;

  int _dictIdx = 0;
  final TextEditingController _dictCtrl = TextEditingController();
  ErrorFeedback? _dictFeedback;

  final TextEditingController _noteCtrl = TextEditingController();
  final Map<int, int> _examAnswers = {};
  bool? _examPassed;

  int _elapsedSeconds = 0;
  Timer? _focusTimer;

  @override
  void initState() {
    super.initState();
    _showTranslations = widget.lesson.order <= 16;
    _tabs = TabController(length: 6, vsync: this);
    _tabs.addListener(() {
      if (_tabs.indexIsChanging) {
        VoiceService.instance.stopAll();
      }
    });
    _availablePuzzle = List<String>.from(widget.lesson.puzzleSets[0])..shuffle();
    _focusTimer = Timer.periodic(const Duration(seconds: 1), (_) {
      if (mounted) setState(() => _elapsedSeconds++);
    });
    DbService.instance.getLessonNote(widget.lesson.id).then((txt) {
      if (mounted) _noteCtrl.text = txt;
    });
  }

  @override
  void dispose() {
    _focusTimer?.cancel();
    _tabs.dispose();
    _dictCtrl.dispose();
    _noteCtrl.dispose();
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
                          child: EnText(
                            '${info.word}  ${_accent == "en-GB" ? info.ipaUk : info.ipaUs}',
                            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                          ),
                        ),
                        IconButton(
                          onPressed: () => VoiceService.instance.speak(info.word),
                          icon: const Icon(Icons.volume_up),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text('معنی: ${info.persianMeaning}', style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    Text('نکته: ${info.nuanceNote}', style: const TextStyle(fontSize: 14)),
                    const SizedBox(height: 10),
                    EnText(info.exampleEn, style: const TextStyle(fontWeight: FontWeight.w600)),
                    Text(info.exampleFa, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                    const SizedBox(height: 10),
                    FilledButton.tonalIcon(
                      onPressed: () async {
                        await DbService.instance.addCustomWordToFsrs(info);
                        if (mounted) {
                          Navigator.pop(context);
                          ScaffoldMessenger.of(context).showSnackBar(
                            SnackBar(content: Text('کلمه ${info.word} به صف مرور FSRS اضافه شد.')),
                          );
                        }
                      },
                      icon: const Icon(Icons.add),
                      label: const Text('افزودن به مرور FSRS'),
                    ),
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
        title: Text(widget.lesson.titleFa, style: const TextStyle(fontSize: 15.5)),
        actions: [
          PopupMenuButton<String>(
            tooltip: 'تغییر لهجه و متن',
            icon: Text(_accent == 'en-GB' ? 'UK' : 'US', style: const TextStyle(fontWeight: FontWeight.bold)),
            onSelected: (loc) async {
              await VoiceService.instance.setAccent(loc);
              setState(() => _accent = loc);
            },
            itemBuilder: (_) => const [
              PopupMenuItem(value: 'en-US', child: Text('آمریکایی (US) + متن US')),
              PopupMenuItem(value: 'en-GB', child: Text('بریتانیایی (UK) + متن UK')),
            ],
          ),
        ],
        bottom: TabBar(
          controller: _tabs,
          isScrollable: true,
          tabs: const [
            Tab(text: '۱. واژگان پایه'),
            Tab(text: '۲. گرامر ساده'),
            Tab(text: '۳. مکالمه و داستان'),
            Tab(text: '۴. گفتاری'),
            Tab(text: '۵. نوشتاری و دیکته'),
            Tab(text: '۶. آزمون درس'),
          ],
        ),
      ),
      body: SafeArea(
        top: false,
        child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
            child: Row(
              children: [
                const Text('سرعت:', style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600)),
                const SizedBox(width: 8),
                Expanded(
                  child: SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: SegmentedButton<double>(
                      segments: const [
                        ButtonSegment(value: 0.6, label: Text('0.6x')),
                        ButtonSegment(value: 0.8, label: Text('0.8x')),
                        ButtonSegment(value: 1.0, label: Text('1.0x')),
                        ButtonSegment(value: 1.2, label: Text('1.2x')),
                      ],
                      selected: {_speedMult},
                      onSelectionChanged: (s) async {
                        await VoiceService.instance.setSpeedMultiplier(s.first);
                        setState(() => _speedMult = s.first);
                      },
                    ),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: TabBarView(
              controller: _tabs,
              children: [
                _buildVocabTab(),
                _buildGrammarTab(),
                _buildDialogueStoryTab(),
                _buildSpeakingTab(),
                _buildWritingTab(),
                _buildGateExamTab(),
              ],
            ),
          ),
        ],
      ),
      ),
    );
  }

  Widget _buildVocabTab() {
    return ListView(
      padding: Responsive.pagePadding(context).copyWith(bottom: 36),
      children: [
        const Text('گام اول: پیش‌زمینه واژگان (قبل از مکالمه)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        ...widget.lesson.vocabPreview.map((v) {
          final txt = _accent == 'en-GB' ? v.enUk : v.enUs;
          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            child: ListTile(
              title: EnText(txt, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16.5)),
              subtitle: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(v.fa, style: const TextStyle(fontWeight: FontWeight.w600)),
                  Text(v.tipFa, style: TextStyle(fontSize: 12.5, color: Theme.of(context).colorScheme.primary)),
                ],
              ),
              trailing: IconButton(
                icon: const Icon(Icons.volume_up),
                onPressed: () => VoiceService.instance.speak(txt),
              ),
            ),
          );
        }),
        const SizedBox(height: 12),
        FilledButton(onPressed: () => _tabs.animateTo(1), child: const Text('ادامه به گرامر ساده')),
      ],
    );
  }

  Widget _buildGrammarTab() {
    return ListView(
      padding: Responsive.pagePadding(context).copyWith(bottom: 36),
      children: [
        Text(widget.lesson.grammarTitleFa, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Card(
          elevation: 0,
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(widget.lesson.grammarExplainFa,
                    style: TextStyle(fontSize: 15.5, color: Theme.of(context).colorScheme.onPrimaryContainer)),
                const SizedBox(height: 14),
                EnText(widget.lesson.grammarExampleEn,
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.onPrimaryContainer)),
                const SizedBox(height: 8),
                FilledButton.tonalIcon(
                  onPressed: () => VoiceService.instance.speak(widget.lesson.grammarExampleEn),
                  icon: const Icon(Icons.volume_up),
                  label: const Text('شنیدن مثال'),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 16),
        FilledButton(onPressed: () => _tabs.animateTo(2), child: const Text('حالا آماده‌ای! برو به مکالمه و داستان')),
      ],
    );
  }

  Widget _buildDialogueStoryTab() {
    final storyList = _accent == 'en-GB' ? widget.lesson.storyEnUk : widget.lesson.storyEnUs;
    final reg = widget.lesson.registerVariant;

    return ListView(
      padding: Responsive.pagePadding(context).copyWith(bottom: 36),
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Expanded(child: Text('حالت غوطه‌وری: لمس هر کلمه = دیکشنری', style: TextStyle(fontSize: 13))),
            TextButton.icon(
              onPressed: () => setState(() => _showTranslations = !_showTranslations),
              icon: Icon(_showTranslations ? Icons.visibility_off_outlined : Icons.visibility_outlined, size: 18),
              label: Text(_showTranslations ? 'مخفی‌کردن ترجمه' : 'نمایش ترجمه'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        ...widget.lesson.lines.map((line) {
          final txt = line.textForAccent(_accent);
          return Card(
            elevation: 0,
            margin: const EdgeInsets.only(bottom: 10),
            child: Padding(
              padding: const EdgeInsets.all(14),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(line.speaker, style: TextStyle(fontWeight: FontWeight.bold, color: Theme.of(context).colorScheme.primary)),
                      IconButton(icon: const Icon(Icons.volume_up_outlined), onPressed: () => VoiceService.instance.speak(txt)),
                    ],
                  ),
                  Directionality(
                    textDirection: TextDirection.ltr,
                    child: RichText(
                      text: TextSpan(
                        style: TextStyle(fontSize: 16.5, color: Theme.of(context).colorScheme.onSurface, height: 1.5),
                        children: txt.split(' ').map((w) {
                          return TextSpan(text: '$w ', recognizer: TapGestureRecognizer()..onTap = () => _showTouchDictionary(w));
                        }).toList(),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  if (_showTranslations) Text(line.fa, style: TextStyle(color: Theme.of(context).colorScheme.onSurfaceVariant)),
                ],
              ),
            ),
          );
        }),
        const SizedBox(height: 14),
        const Text('داستان کوتاه و مرور صوتی آرام قبل از خواب', style: TextStyle(fontSize: 16.5, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Wrap(
                  spacing: 8,
                  children: [
                    FilledButton.tonalIcon(
                      onPressed: () => VoiceService.instance.speak(storyList.join(' ')),
                      icon: const Icon(Icons.play_arrow),
                      label: const Text('پخش داستان'),
                    ),
                    OutlinedButton.icon(
                      onPressed: () => VoiceService.instance.speak(storyList.join(' ... '), overrideMultiplier: 0.7),
                      icon: const Icon(Icons.bedtime_outlined),
                      label: const Text('مرور آرام قبل خواب'),
                    ),
                  ],
                ),
                const SizedBox(height: 10),
                ...List.generate(storyList.length, (i) => Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          EnText(storyList[i], style: const TextStyle(fontWeight: FontWeight.w500)),
                          if (_showTranslations) Text(widget.lesson.storyFa[i], style: TextStyle(fontSize: 13, color: Theme.of(context).colorScheme.onSurfaceVariant)),
                        ],
                      ),
                    )),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          elevation: 0,
          child: Padding(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(reg.meaningFa, style: const TextStyle(fontWeight: FontWeight.bold)),
                const SizedBox(height: 6),
                EnText('Formal: ${reg.formalEn}'),
                EnText('Neutral: ${reg.neutralEn}'),
                EnText('Casual: ${reg.casualEn}'),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        FilledButton(onPressed: () => _tabs.animateTo(3), child: const Text('ادامه به بخش گفتاری')),
      ],
    );
  }

  Widget _buildSpeakingTab() {
    final targets = widget.lesson.lines.take(4).map((l) => l.textForAccent(_accent)).toList();
    final target = targets[_speakIdx % targets.length];
    final sim = _spokenText.isEmpty ? 0 : ErrorAnalyzer.phoneticSimilarity(target, _spokenText);

    return ListView(
      padding: Responsive.pagePadding(context).copyWith(bottom: 36),
      children: [
        Text('تمرین گفتاری (${_speakIdx + 1} از ${targets.length})', style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        EnText(target, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilledButton.tonalIcon(
              onPressed: () => VoiceService.instance.speak(target),
              icon: const Icon(Icons.volume_up),
              label: const Text('۱. گوینده'),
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
        const Divider(height: 28),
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
          label: Text(_listeningStt ? 'توقف شنود' : 'شروع تشخیص تلفظ (با مقایسه آوایی)'),
        ),
        if (_spokenText.isNotEmpty) ...[
          const SizedBox(height: 12),
          EnText('Heard: $_spokenText', style: const TextStyle(fontWeight: FontWeight.w600)),
          const SizedBox(height: 6),
          Text('میزان شباهت آوایی: $sim٪',
              style: TextStyle(fontWeight: FontWeight.bold, color: sim >= 70 ? Colors.green : Colors.orange)),
        ],
        const SizedBox(height: 16),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            TextButton(
              onPressed: () => setState(() {
                _speakIdx = (_speakIdx + 1) % targets.length;
                _spokenText = '';
              }),
              child: const Text('جمله گفتاری بعدی'),
            ),
            FilledButton(onPressed: () => _tabs.animateTo(4), child: const Text('ادامه به بخش نوشتاری')),
          ],
        ),
      ],
    );
  }

  Widget _buildWritingTab() {
    final cs = Theme.of(context).colorScheme;
    final dictSentence = widget.lesson.dictationSentences[_dictIdx % widget.lesson.dictationSentences.length];

    return ListView(
      padding: Responsive.pagePadding(context).copyWith(bottom: 36),
      children: [
        Text('۱. پازل جمله (${_puzzleIdx + 1} از ${widget.lesson.puzzleSets.length})',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 10),
        Container(
          constraints: const BoxConstraints(minHeight: 54),
          padding: const EdgeInsets.all(10),
          decoration: BoxDecoration(
            color: cs.surfaceContainerHighest,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: cs.outlineVariant),
          ),
          child: Directionality(
            textDirection: TextDirection.ltr,
            child: Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _selectedPuzzle.asMap().entries.map((e) {
                return ActionChip(
                  label: Text(e.value),
                  onPressed: () => setState(() {
                    _availablePuzzle.add(_selectedPuzzle.removeAt(e.key));
                    _puzzleCorrect = null;
                  }),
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
                label: Text(e.value),
                onPressed: () => setState(() => _selectedPuzzle.add(_availablePuzzle.removeAt(e.key))),
              );
            }).toList(),
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            FilledButton.tonal(
              onPressed: () {
                final built = _selectedPuzzle.join(' ').trim();
                setState(() => _puzzleCorrect = built == widget.lesson.puzzleAnswers[_puzzleIdx]);
              },
              child: const Text('بررسی'),
            ),
            const SizedBox(width: 10),
            TextButton(
              onPressed: () => setState(() {
                _puzzleIdx = (_puzzleIdx + 1) % widget.lesson.puzzleSets.length;
                _selectedPuzzle.clear();
                _availablePuzzle = List<String>.from(widget.lesson.puzzleSets[_puzzleIdx])..shuffle();
                _puzzleCorrect = null;
              }),
              child: const Text('پازل بعدی'),
            ),
          ],
        ),
        if (_puzzleCorrect != null)
          Text(
            _puzzleCorrect! ? 'آفرین! کاملاً درست است.' : 'شکل درست: ${widget.lesson.puzzleAnswers[_puzzleIdx]}',
            style: TextStyle(color: _puzzleCorrect! ? Colors.green : cs.error, fontWeight: FontWeight.bold),
          ),
        const Divider(height: 28),
        Text('۲. دیکته دقیق کلمه‌به‌کلمه (${_dictIdx + 1} از ${widget.lesson.dictationSentences.length})',
            style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        Row(
          children: [
            FilledButton.tonalIcon(
              onPressed: () => VoiceService.instance.speak(dictSentence),
              icon: const Icon(Icons.hearing),
              label: const Text('پخش صوت'),
            ),
            const SizedBox(width: 8),
            TextButton(
              onPressed: () => setState(() {
                _dictIdx = (_dictIdx + 1) % widget.lesson.dictationSentences.length;
                _dictCtrl.clear();
                _dictFeedback = null;
              }),
              child: const Text('دیکته بعدی'),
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
          child: const Text('بررسی کلمه‌به‌کلمه'),
        ),
        if (_dictFeedback != null) ...[
          const SizedBox(height: 10),
          Text(_dictFeedback!.explanationFa, style: const TextStyle(fontWeight: FontWeight.w600)),
          if (_dictFeedback!.diffTokens.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: Directionality(
                textDirection: TextDirection.ltr,
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  children: _dictFeedback!.diffTokens.map((t) {
                    final color = switch (t.state) {
                      WordDiffState.match => Colors.green,
                      WordDiffState.wrong => Colors.red,
                      WordDiffState.missing => Colors.orange,
                    };
                    return Chip(label: Text(t.word, style: TextStyle(color: color, fontWeight: FontWeight.bold)));
                  }).toList(),
                ),
              ),
            ),
          if (_dictFeedback!.naturalAlternativeEn.isNotEmpty)
            EnText('Correct: ${_dictFeedback!.naturalAlternativeEn}',
                style: TextStyle(fontWeight: FontWeight.bold, color: cs.primary)),
        ],
        const Divider(height: 28),
        const Text('۳. دفترچه یادداشت شخصی این درس', style: TextStyle(fontWeight: FontWeight.bold)),
        const SizedBox(height: 8),
        TextField(
          controller: _noteCtrl,
          maxLines: 2,
          decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'یادداشت خودت را بنویس...'),
        ),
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
        FilledButton(onPressed: () => _tabs.animateTo(5), child: const Text('ورود به آزمون ۵ سؤالی درس')),
      ],
    );
  }

  Widget _buildGateExamTab() {
    final questions = widget.lesson.gateExam;
    return ListView(
      padding: Responsive.pagePadding(context).copyWith(bottom: 36),
      children: [
        const Text('آزمون ۵ سؤالی پایان درس (قبولی = بازشدن درس بعد)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
        const SizedBox(height: 12),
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
                  if (q.audioEn != null)
                    TextButton.icon(
                      onPressed: () => VoiceService.instance.speak(q.audioEn!),
                      icon: const Icon(Icons.volume_up),
                      label: const Text('پخش صوت'),
                    ),
                  ...List.generate(q.options.length, (optIdx) {
                    return RadioListTile<int>(
                      value: optIdx,
                      groupValue: _examAnswers[qIdx],
                      title: Text(q.options[optIdx]),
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
            final passed = score >= 4;
            if (passed) {
              await DbService.instance.markLessonCompleted(widget.lesson.id, score);
              final mins = (_elapsedSeconds ~/ 60).clamp(1, 45);
              await DbService.instance.logTodayActivity(mins);
              await DbService.instance.feedLessonCardsToFsrs(widget.lesson);
            }
            setState(() => _examPassed = passed);
          },
          child: const Text('ثبت آزمون و بازکردن درس بعدی'),
        ),
        if (_examPassed == true) ...[
          const SizedBox(height: 12),
          const Text('تبریک! قبول شدی و کلمات این درس به مرور FSRS اضافه شدند.',
              style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
          if (widget.lesson.order < CurriculumData.lessons.length)
            Padding(
              padding: const EdgeInsets.only(top: 8),
              child: FilledButton.tonal(
                onPressed: () {
                  final next = CurriculumData.lessons[widget.lesson.order];
                  Navigator.pushReplacement(context, MaterialPageRoute(builder: (_) => LessonScreen(lesson: next)));
                },
                child: const Text('رفتن به درس بعدی'),
              ),
            ),
        ] else if (_examPassed == false) ...[
          const SizedBox(height: 12),
          Text('حداقل ۴ پاسخ درست از ۵ نیاز است؛ گزینه‌ها را دوباره بررسی کن.',
              style: TextStyle(color: Theme.of(context).colorScheme.error, fontWeight: FontWeight.bold)),
        ],
      ],
    );
  }
}
