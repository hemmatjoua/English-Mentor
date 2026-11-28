import 'dart:io';
import 'package:flutter_tts/flutter_tts.dart';
import 'package:speech_to_text/speech_to_text.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:record/record.dart';
import 'package:audioplayers/audioplayers.dart';
import 'package:path_provider/path_provider.dart';

class VoiceService {
  VoiceService._();
  static final VoiceService instance = VoiceService._();

  final FlutterTts _tts = FlutterTts();
  final SpeechToText _stt = SpeechToText();
  final AudioRecorder _recorder = AudioRecorder();
  final AudioPlayer _player = AudioPlayer();

  SharedPreferences? _prefs;
  bool _sttAvailable = false;
  bool hasUsVoice = true;
  bool hasUkVoice = true;

  /// UI speed multiplier: 0.6 (very slow), 0.8 (slow), 1.0 (normal), 1.2 (fast)
  double speedMultiplier = 1.0;
  String accentLocale = 'en-US';
  String? lastRecordedPath;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    accentLocale = _prefs!.getString('accent_locale') ?? 'en-US';
    if (accentLocale != 'en-US' && accentLocale != 'en-GB') {
      accentLocale = 'en-US';
    }
    speedMultiplier = _prefs!.getDouble('speed_multiplier') ?? 1.0;
    await _applyTtsSettings();
    await _tts.awaitSpeakCompletion(true);
    await checkInstalledVoices();
    _sttAvailable = await _stt.initialize();
  }

  Future<void> checkInstalledVoices() async {
    try {
      hasUsVoice = await _tts.isLanguageAvailable('en-US') == true;
      hasUkVoice = await _tts.isLanguageAvailable('en-GB') == true;
    } catch (_) {}
  }

  double _toEngineRate(double mult) => (mult * 0.48).clamp(0.22, 0.75);

  Future<void> _applyTtsSettings() async {
    await _tts.setLanguage(accentLocale);
    await _tts.setSpeechRate(_toEngineRate(speedMultiplier));
    await _tts.setPitch(1.0);
  }

  Future<void> setAccent(String locale) async {
    accentLocale = (locale == 'en-GB') ? 'en-GB' : 'en-US';
    await _prefs?.setString('accent_locale', accentLocale);
    await _tts.setLanguage(accentLocale);
  }

  Future<void> setSpeedMultiplier(double mult) async {
    speedMultiplier = mult.clamp(0.6, 1.2);
    await _prefs?.setDouble('speed_multiplier', speedMultiplier);
    await _tts.setSpeechRate(_toEngineRate(speedMultiplier));
  }

  Future<void> speak(String text, {double? overrideMultiplier}) async {
    await _tts.stop();
    await _tts.setLanguage(accentLocale);
    await _tts.setSpeechRate(_toEngineRate(overrideMultiplier ?? speedMultiplier));
    await _tts.speak(text);
  }

  Future<void> stopAll() async {
    await _tts.stop();
    await _player.stop();
    if (_stt.isListening) {
      await _stt.stop();
    }
  }

  Future<void> startRecordingSample() async {
    if (await _recorder.hasPermission()) {
      final dir = await getTemporaryDirectory();
      final path = '${dir.path}/user_pronunciation_${DateTime.now().millisecondsSinceEpoch}.m4a';
      await _recorder.start(const RecordConfig(), path: path);
      lastRecordedPath = path;
    }
  }

  Future<String?> stopRecordingSample() async {
    final path = await _recorder.stop();
    if (path != null) lastRecordedPath = path;
    return lastRecordedPath;
  }

  Future<void> playLastRecording() async {
    if (lastRecordedPath != null && File(lastRecordedPath!).existsSync()) {
      await _player.stop();
      await _player.play(DeviceFileSource(lastRecordedPath!));
    }
  }

  bool get isSttAvailable => _sttAvailable;

  Future<void> startListening({
    required void Function(String recognized, bool isFinal) onResult,
  }) async {
    if (!_sttAvailable) {
      _sttAvailable = await _stt.initialize();
    }
    if (!_sttAvailable) return;
    await _stt.listen(
      localeId: accentLocale,
      listenFor: const Duration(seconds: 20),
      pauseFor: const Duration(seconds: 2),
      onResult: (res) => onResult(res.recognizedWords, res.finalResult),
    );
  }

  Future<void> stopListening() async {
    await _stt.stop();
  }
}
