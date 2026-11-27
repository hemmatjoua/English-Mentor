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
  final List<_TurnRecord> _transcript = [];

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
    if (!_sessionActive || _stepIdx >= _scenario.steps.length) return;
    final step = _scenario.steps[_stepIdx];
    setState(() {
      _transcript.add(_TurnRecord(speaker: 'طرف مقابل', text: step.botEn));
    });
    await VoiceService.instance.speak(step.botEn);
    if (_sessionActive) {
      await _listenUserTurn();
    }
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
    setState(() {
      _transcript.add(_TurnRecord(speaker: 'شما', text: text, feedback: fb));
    });

    // Try optional online Gemini API first, else offline branching step
    final onlineReply = await AiTutorService.replyOnline(
      scenarioTitle: _scenario.titleFa,
      userSaid: text,
      history: _transcript.map((t) => '${t.speaker}: ${t.text}').toList(),
    );

    if (onlineReply != null && _sessionActive) {
      setState(() {
        _transcript.add(_TurnRecord(speaker: 'هوش مصنوعی', text: onlineReply));
      });
      await VoiceService.instance.speak(onlineReply);
      if (_sessionActive) await _listenUserTurn();
      return;
    }

    if (_stepIdx + 1 < _scenario.steps.length) {
      _stepIdx += 1;
      _hintLevel = 0;
      await _playBotTurnAndListen();
    } else {
      await _endAndAnalyze();
    }
  }

  Future<void> _endAndAnalyze() async {
    await VoiceService.instance.stopListening();
    await VoiceService.instance.stopSpeaking();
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
    final step = _scenario.steps[_stepIdx.clamp(0, _scenario.steps.length - 1)];

    return Scaffold(
      appBar: AppBar(title: const Text('شبیه‌ساز مکالمه پیوسته')),
      body: ListView(
        padding: Responsive.pagePadding(context),
        children: [
          DropdownButtonFormField<RoleplayScenario>(
            value: _scenario,
            decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'انتخاب موقعیت واقعی'),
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
          const SizedBox(height: 10),
          SwitchListTile(
            contentPadding: EdgeInsets.zero,
            title: const Text('من مکالمه را شروع کنم'),
            subtitle: const Text('در غیر این صورت طرف مقابل ابتدا صحبت می‌کند'),
            value: _userStartsFirst,
            onChanged: _sessionActive ? null : (v) => setState(() => _userStartsFirst = v),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: FilledButton.icon(
                  onPressed: _sessionActive ? null : _startContinuousConversation,
                  icon: const Icon(Icons.play_arrow),
                  label: const Text('شروع مکالمه پیوسته (Start)'),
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
            const Text('میکروفون فعال است... الان صحبت کن (بعد از مکث خودکار ادامه می‌یابد)',
                style: TextStyle(color: Color(0xFF1D4ED8), fontWeight: FontWeight.w600)),
          ],
          if (_sessionActive) ...[
            const SizedBox(height: 12),
            OutlinedButton.icon(
              onPressed: () => setState(() => _hintLevel = (_hintLevel + 1).clamp(1, 3)),
              icon: const Icon(Icons.lightbulb_outline),
              label: Text(_hintLevel == 0 ? 'گیر کردم! راهنمای پله‌پله' : 'پله بعدی راهنما ($_hintLevel از ۳)'),
            ),
            if (_hintLevel >= 1) Text('پله ۱: ${step.hint1Fa}', style: const TextStyle(color: Color(0xFF0F766E))),
            if (_hintLevel >= 2) EnText('Keywords: ${step.hint2Keywords}', style: const TextStyle(color: Color(0xFF1D4ED8))),
            if (_hintLevel >= 3) EnText('Model: ${step.hint3FullEn}', style: const TextStyle(fontWeight: FontWeight.bold)),
          ],
          const SizedBox(height: 16),
          ..._transcript.map((t) {
            final isUser = t.speaker == 'شما';
            return Card(
              elevation: 0,
              color: isUser ? const Color(0xFFF0FDF4) : const Color(0xFFEFF6FF),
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
            const Text('کارنامه تحلیل مکالمه شما', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
            const SizedBox(height: 10),
            ..._transcript.where((t) => t.speaker == 'شما').map((u) {
              final fb = u.feedback!;
              return Card(
                elevation: 0,
                color: fb.hasError ? const Color(0xFFFEF2F2) : const Color(0xFFECFDF5),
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
                            style: const TextStyle(color: Color(0xFF1E3A8A), fontWeight: FontWeight.bold)),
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
