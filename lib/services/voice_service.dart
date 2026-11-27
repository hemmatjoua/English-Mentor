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
  double speechRate = 0.45;
  String accentLocale = 'en-US';
  String? lastRecordedPath;

  Future<void> init() async {
    _prefs = await SharedPreferences.getInstance();
    accentLocale = _prefs!.getString('accent_locale') ?? 'en-US';
    speechRate = _prefs!.getDouble('speech_rate') ?? 0.45;
    await _tts.setLanguage(accentLocale);
    await _tts.setSpeechRate(speechRate);
    await _tts.setPitch(1.0);
    await _tts.awaitSpeakCompletion(true);
    _sttAvailable = await _stt.initialize();
  }

  Future<void> setAccent(String locale) async {
    accentLocale = locale;
    await _prefs?.setString('accent_locale', locale);
    await _tts.setLanguage(locale);
  }

  Future<void> setRate(double rate) async {
    speechRate = rate;
    await _prefs?.setDouble('speech_rate', rate);
    await _tts.setSpeechRate(rate);
  }

  Future<void> speak(String text, {double? overrideRate}) async {
    await _tts.stop();
    await _tts.setLanguage(accentLocale);
    await _tts.setSpeechRate(overrideRate ?? speechRate);
    await _tts.speak(text);
  }

  Future<void> stopAll() async {
    await _tts.stop();
    await _player.stop();
    if (_stt.isListening) {
      await _stt.stop();
    }
  }

  Future<void> stopSpeaking() async {
    await _tts.stop();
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
      listenFor: const Duration(seconds: 15),
      pauseFor: const Duration(seconds: 2),
      onResult: (res) {
        onResult(res.recognizedWords, res.finalResult);
      },
    );
  }

  Future<void> stopListening() async {
    await _stt.stop();
  }
}
