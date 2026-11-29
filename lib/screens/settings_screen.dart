import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/voice_service.dart';
import '../services/db_service.dart';
import '../services/theme_service.dart';
import '../services/ai_tutor_service.dart';
import 'placement_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _accent = VoiceService.instance.accentLocale;
  double _speedMult = VoiceService.instance.speedMultiplier;
  bool _softReentryEnabled = true;
  bool _remindersEnabled = true;
  Set<int> _coreWeekdays = {7, 2, 4, 5};
  final TextEditingController _apiKeyCtrl = TextEditingController();
  final TextEditingController _baseUrlCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadPrefs();
  }

  @override
  void dispose() {
    _apiKeyCtrl.dispose();
    _baseUrlCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    final core = await DbService.instance.getCoreWeekdays();
    if (!mounted) return;
    setState(() {
      _accent = VoiceService.instance.accentLocale;
      _speedMult = VoiceService.instance.speedMultiplier;
      _softReentryEnabled = prefs.getBool('soft_reentry_enabled') ?? true;
      _remindersEnabled = prefs.getBool('reminders_enabled') ?? true;
      _coreWeekdays = core;
      _apiKeyCtrl.text = prefs.getString('gemini_api_key') ?? '';
      _baseUrlCtrl.text = prefs.getString('gemini_base_url') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final dayNames = [('شنبه', 6), ('یکشنبه', 7), ('دوشنبه', 1), ('سه‌شنبه', 2), ('چهارشنبه', 3), ('پنج‌شنبه', 4), ('جمعه', 5)];

    return Scaffold(
      appBar: AppBar(title: const Text('تنظیمات')),
      body: SafeArea(
        top: false,
        child: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          ListTile(
            leading: Icon(ThemeService.instance.modeIcon),
            title: const Text('حالت نمایش (سیستم / روز / شب)'),
            subtitle: Text('وضعیت فعلی: ${ThemeService.instance.modeLabelFa}'),
            trailing: FilledButton.tonal(
              onPressed: () async {
                await ThemeService.instance.cycleMode();
                setState(() {});
              },
              child: const Text('تغییر'),
            ),
          ),
          const Divider(height: 24),
          const Text('لهجه و سرعت صوت', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          ListTile(
            title: const Text('لهجه و متن پیش‌فرض'),
            trailing: DropdownButton<String>(
              value: _accent,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: 'en-US', child: Text('آمریکایی (US)')),
                DropdownMenuItem(value: 'en-GB', child: Text('بریتانیایی (UK)')),
              ],
              onChanged: (v) async {
                if (v == null) return;
                await VoiceService.instance.setAccent(v);
                setState(() => _accent = v);
              },
            ),
          ),
          ListTile(
            title: const Text('سرعت پخش پیش‌فرض'),
            subtitle: Slider(
              value: _speedMult,
              min: 0.6,
              max: 1.2,
              divisions: 3,
              onChanged: (v) async {
                await VoiceService.instance.setSpeedMultiplier(v);
                setState(() => _speedMult = v);
              },
            ),
            trailing: Text('${_speedMult.toStringAsFixed(1)}x'),
          ),
          OutlinedButton.icon(
            onPressed: () => VoiceService.instance.speak('Hello! Testing your selected speed and accent.'),
            icon: const Icon(Icons.volume_up),
            label: const Text('تست صدا و سرعت روی گوشی'),
          ),
          const Divider(height: 28),
          const Text('تبدیل روزهای اصلی و اختیاری', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: dayNames.map((d) {
              final isCore = _coreWeekdays.contains(d.$2);
              return FilterChip(
                label: Text('${d.$1} (${isCore ? "اصلی" : "اختیاری"})'),
                selected: isCore,
                onSelected: (_) async {
                  await DbService.instance.toggleCoreWeekday(d.$2);
                  _loadPrefs();
                },
              );
            }).toList(),
          ),
          const Divider(height: 28),
          SwitchListTile(
            title: const Text('شروع دوباره نرم پس از غیبت'),
            value: _softReentryEnabled,
            onChanged: (v) async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('soft_reentry_enabled', v);
              setState(() => _softReentryEnabled = v);
            },
          ),
          SwitchListTile(
            title: const Text('یادآور روزهای اصلی'),
            value: _remindersEnabled,
            onChanged: (v) async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('reminders_enabled', v);
              setState(() => _remindersEnabled = v);
            },
          ),
          const Divider(height: 28),
          const Text('مکالمه آزاد آنلاین (فقط با کلادفلر — بدون نیاز به جمنای)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(controller: _apiKeyCtrl, decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Gemini API Key (اختیاری - اگر فقط کلادفلر داری خالی بگذار)')),
          ),
          const SizedBox(height: 10),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(controller: _baseUrlCtrl, decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'آدرس Cloudflare Worker (کافی است همین را وارد کنی)')),
          ),
          const SizedBox(height: 8),
          FilledButton.tonal(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('gemini_api_key', _apiKeyCtrl.text.trim());
              await prefs.setString('gemini_base_url', _baseUrlCtrl.text.trim());
              final testRes = await AiTutorService.testConnection();
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    backgroundColor: testRes.replyText != null ? Colors.green : Colors.red,
                    content: Text(testRes.replyText ?? testRes.errorMessageFa ?? 'خطای نامشخص'),
                  ),
                );
              }
            },
            child: const Text('ذخیره و تست اتصال کلادفلر / جمنای'),
          ),
          const Divider(height: 28),
          const Text('پشتیبان‌گیری آفلاین (JSON)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final jsonStr = await DbService.instance.exportBackupJson();
                    await Clipboard.setData(ClipboardData(text: jsonStr));
                    if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('در کلیپ‌بورد کپی شد!')));
                  },
                  icon: const Icon(Icons.copy),
                  label: const Text('کپی بکاپ'),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final clip = await Clipboard.getData('text/plain');
                    if (clip?.text != null && clip!.text!.isNotEmpty) {
                      await DbService.instance.importBackupJson(clip.text!);
                      if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('بکاپ بازیابی شد!')));
                    }
                  },
                  icon: const Icon(Icons.restore),
                  label: const Text('بازیابی'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          ListTile(
            leading: const Icon(Icons.quiz_outlined),
            title: const Text('اجرای مجدد آزمون تعیین سطح تحلیلی'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlacementScreen())),
          ),
        ],
      ),
      ),
    );
  }
}
