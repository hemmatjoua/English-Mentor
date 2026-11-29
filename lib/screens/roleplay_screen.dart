import 'package:flutter/material.dart';
import '../data/curriculum_data.dart';
import '../models/lesson_models.dart';
import '../services/voice_service.dart';
import '../services/error_analyzer.dart';
import '../services/ai_tutor_service.dart';
import '../services/db_service.dart';
import '../utils/responsive.dart';
import '../widgets/bidi_text.dart';

class _TurnRecord {
  final String speaker;
  final String text;
  final ErrorFeedback? feedback;

  _TurnRecord({required this.speaker, required this.text, this.feedback});
}

class RoleplayScreen extends StatefulWidget {
  const RoleplayScreen({super.key});

  @override
  State<RoleplayScreen> createState() => _RoleplayScreenState();
}

class _RoleplayScreenState extends State<RoleplayScreen> {
  RoleplayScenario _scenario = CurriculumData.scenarios.first;
  int _stepIdx = 0;
  int _hintLevel = 0;
  bool _userStartsFirst = false;
  bool _sessionActive = false;
  bool _listening = false;
  bool _showSummary = false;
  String? _aiStatusNote;
  final List<_TurnRecord> _transcript = [];

  @override
  void dispose() {
    VoiceService.instance.stopAll();
    super.dispose();
  }

  Future<void> _startContinuousConversation() async {
    setState(() {
      _sessionActive = true;
      _showSummary = false;
      _stepIdx = 0;
      _hintLevel = 0;
      _transcript.clear();
    });

    if (_userStartsFirst) {
      await _listenUserTurn();
    } else {
      await _playBotTurnAndListen();
    }
  }

  Future<void> _playBotTurnAndListen() async {
    if (!_sessionActive) return;
    final step = _scenario.steps[_stepIdx % _scenario.steps.length];
    setState(() => _transcript.add(_TurnRecord(speaker: 'طرف مقابل', text: step.botEn)));
    await VoiceService.instance.speak(step.botEn);
    if (_sessionActive) await _listenUserTurn();
  }

  Future<void> _listenUserTurn() async {
    if (!_sessionActive) return;
    setState(() => _listening = true);
    await VoiceService.instance.startListening(
      onResult: (spoken, isFinal) async {
        if (!isFinal || !_sessionActive || spoken.trim().isEmpty) return;
        setState(() => _listening = false);
        await _handleUserUtterance(spoken.trim());
      },
    );
  }

  Future<void> _handleUserUtterance(String text) async {
    final fb = ErrorAnalyzer.analyze(text);
    if (fb.hasError) {
      await DbService.instance.logErrorAndAdapt(fb.category, text, fb.naturalAlternativeEn);
    }
    setState(() => _transcript.add(_TurnRecord(speaker: 'شما', text: text, feedback: fb)));

    final cards = await DbService.instance.getAllCards();
    final learnedVocab = cards.map((c) => c.frontEn).toList();

    final onlineReply = await AiTutorService.replyOnline(
      scenarioTitle: _scenario.titleFa,
      userSaid: text,
      history: _transcript.map((t) => '${t.speaker}: ${t.text}').toList(),
      learnedVocabulary: learnedVocab,
    );

    if (onlineReply.replyText != null && _sessionActive) {
      setState(() {
        _aiStatusNote = 'متصل به هوش مصنوعی آزاد (Gemini)';
        _transcript.add(_TurnRecord(speaker: 'هوش مصنوعی (آزاد)', text: onlineReply.replyText!));
      });
      await VoiceService.instance.speak(onlineReply.replyText!);
      if (_sessionActive) await _listenUserTurn();
      return;
    }

    if (onlineReply.errorMessageFa != null && mounted) {
      setState(() => _aiStatusNote = '${onlineReply.errorMessageFa} (در حال استفاده از حالت آفلاین)');
    }
    _stepIdx += 1;
    _hintLevel = 0;
    await _playBotTurnAndListen();
  }

  Future<void> _endAndAnalyze() async {
    await VoiceService.instance.stopAll();
    await DbService.instance.logTodayActivity(8);
    if (mounted) {
      setState(() {
        _sessionActive = false;
        _listening = false;
        _showSummary = true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final step = _scenario.steps[_stepIdx % _scenario.steps.length];

    return Scaffold(
      appBar: AppBar(title: const Text('شبیه‌ساز مکالمه آزاد و پیوسته')),
      body: ListView(
        padding: Responsive.pagePadding(context),
        children: [
          DropdownButtonFormField<RoleplayScenario>(
            value: _scenario,
            decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'انتخاب موضوع مکالمه'),
            items: CurriculumData.scenarios
                .map((s) => DropdownMenuItem(value: s, child: Text('${s.titleFa} (${s.level})')))
                .toList(),
            onChanged: _sessionActive
                ? null
                : (s) {
                    if (s == null) return;
                    setState(() {
                      _scenario = s;
                      _stepIdx = 0;
                      _showSummary = false;
                      _transcript.clear();
                    });
                  },
          ),
          const SizedBox(height: 8),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('من مکالمه را شروع کنم'),
            value: _userStartsFirst,
            onChanged: _sessionActive ? null : (v) => setState(() => _userStartsFirst = v),
          ),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _sessionActive ? null : _startContinuousConversation,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('شروع مکالمه (Start)'),
                ),
              ),
              if (_sessionActive) ...[
                const SizedBox(width: 10),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: _endAndAnalyze,
                    icon: const Icon(Icons.stop),
                    label: const Text('پایان و تحلیل'),
                  ),
                ),
              ],
            ],
          ),
          if (_listening) ...[
            const SizedBox(height: 12),
            const LinearProgressIndicator(),
            const SizedBox(height: 6),
            Text('میکروفون روشن است... آزادانه صحبت کن', style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600)),
          ],
          if (_sessionActive) ...[
            const SizedBox(height: 10),
            OutlinedButton.icon(
              onPressed: () => setState(() => _hintLevel = (_hintLevel + 1).clamp(1, 3)),
              icon: const Icon(Icons.lightbulb_outline),
              label: Text(_hintLevel == 0 ? 'راهنمای پله‌پله' : 'پله $_hintLevel از ۳'),
            ),
            if (_hintLevel >= 1) Text('پله ۱: ${step.hint1Fa}', style: TextStyle(color: cs.secondary)),
            if (_hintLevel >= 2) EnText('Keywords: ${step.hint2Keywords}', style: TextStyle(color: cs.primary)),
            if (_hintLevel >= 3) EnText('Model: ${step.hint3FullEn}', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
          if (_aiStatusNote != null) ...[
            const SizedBox(height: 8),
            Text(_aiStatusNote!, style: TextStyle(fontSize: 12.5, color: cs.primary, fontWeight: FontWeight.w600)),
          ],
          const SizedBox(height: 14),
          ..._transcript.map((t) {
            final isUser = t.speaker == 'شما';
            return Card(
              elevation: 0,
              color: isUser ? cs.secondaryContainer : cs.primaryContainer,
              margin: const EdgeInsets.only(bottom: 8),
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(t.speaker, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12.5)),
                    const SizedBox(height: 4),
                    EnText(t.text, style: const TextStyle(fontSize: 15.5)),
                  ],
                ),
              ),
            );
          }),
          if (_showSummary) ...[
            const Divider(height: 28),
            Text('کارنامه تحلیل مکالمه شما', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: cs.primary)),
            const SizedBox(height: 10),
            ..._transcript.where((t) => t.speaker == 'شما').map((u) {
              final fb = u.feedback!;
              return Card(
                elevation: 0,
                color: fb.hasError ? cs.errorContainer : cs.secondaryContainer,
                margin: const EdgeInsets.only(bottom: 8),
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      EnText('گفته شما: ${u.text}', style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text('${fb.category}: ${fb.explanationFa}'),
                      if (fb.naturalAlternativeEn.isNotEmpty)
                        EnText('پیشنهاد طبیعی: ${fb.naturalAlternativeEn}',
                            style: TextStyle(color: cs.primary, fontWeight: FontWeight.bold)),
                    ],
                  ),
                ),
              );
            }),
          ],
        ],
      ),
    );
  }
}
