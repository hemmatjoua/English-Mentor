import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/voice_service.dart';
import '../services/db_service.dart';
import 'placement_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  String _accent = VoiceService.instance.accentLocale;
  double _rate = VoiceService.instance.speechRate;
  bool _leaderboardEnabled = false;
  bool _softReentryEnabled = true;
  bool _remindersEnabled = true;
  int _dailyGoalMinutes = 20;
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
      _rate = VoiceService.instance.speechRate;
      _leaderboardEnabled = prefs.getBool('leaderboard_enabled') ?? false;
      _softReentryEnabled = prefs.getBool('soft_reentry_enabled') ?? true;
      _remindersEnabled = prefs.getBool('reminders_enabled') ?? true;
      _dailyGoalMinutes = prefs.getInt('daily_goal_minutes') ?? 20;
      _coreWeekdays = core;
      _apiKeyCtrl.text = prefs.getString('gemini_api_key') ?? '';
      _baseUrlCtrl.text = prefs.getString('gemini_base_url') ?? '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final dayNames = [
      ('شنبه', 6), ('یکشنبه', 7), ('دوشنبه', 1), ('سه‌شنبه', 2), ('چهارشنبه', 3), ('پنج‌شنبه', 4), ('جمعه', 5),
    ];

    return Scaffold(
      appBar: AppBar(title: const Text('تنظیمات')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const Text('صوت و تلفظ', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
          ListTile(
            title: const Text('لهجه پیش‌فرض گوینده'),
            trailing: DropdownButton<String>(
              value: _accent,
              underline: const SizedBox.shrink(),
              items: const [
                DropdownMenuItem(value: 'en-US', child: Text('آمریکایی (US)')),
                DropdownMenuItem(value: 'en-GB', child: Text('بریتانیایی (UK)')),
                DropdownMenuItem(value: 'en-AU', child: Text('استرالیایی (AU)')),
                DropdownMenuItem(value: 'en-IN', child: Text('هندی (IN)')),
              ],
              onChanged: (v) async {
                if (v == null) return;
                await VoiceService.instance.setAccent(v);
                setState(() => _accent = v);
              },
            ),
          ),
          ListTile(
            title: const Text('سرعت پیش‌فرض پخش صوت'),
            subtitle: Slider(
              value: _rate,
              min: 0.25,
              max: 0.65,
              divisions: 4,
              onChanged: (v) async {
                await VoiceService.instance.setRate(v);
                setState(() => _rate = v);
              },
            ),
            trailing: Text('${(_rate / 0.45).toStringAsFixed(1)}x'),
          ),
          const Divider(height: 28),
          const Text('تنظیم روزهای اصلی (اجباری) و اختیاری', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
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
            title: const Text('نمایش جدول رده‌بندی و رقابت'),
            subtitle: const Text('برای فضای بدون استرس پیش‌فرض خاموش است'),
            value: _leaderboardEnabled,
            onChanged: (v) async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('leaderboard_enabled', v);
              setState(() => _leaderboardEnabled = v);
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
          const Text('هوش مصنوعی آنلاین اختیاری (Gemini API)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: _apiKeyCtrl,
              decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Gemini API Key (Optional)'),
            ),
          ),
          const SizedBox(height: 10),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: _baseUrlCtrl,
              decoration: const InputDecoration(border: OutlineInputBorder(), labelText: 'Proxy Base URL (Optional, for Iran)'),
            ),
          ),
          const SizedBox(height: 10),
          FilledButton.tonal(
            onPressed: () async {
              final prefs = await SharedPreferences.getInstance();
              await prefs.setString('gemini_api_key', _apiKeyCtrl.text.trim());
              await prefs.setString('gemini_base_url', _baseUrlCtrl.text.trim());
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('تنظیمات AI ذخیره شد.')));
              }
            },
            child: const Text('ذخیره تنظیمات AI'),
          ),
          const Divider(height: 28),
          const Text('پشتیبان‌گیری آفلاین (JSON)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () async {
                    final jsonStr = await DbService.instance.exportBackupJson();
                    await Clipboard.setData(ClipboardData(text: jsonStr));
                    if (context.mounted) {
                      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('فایل پشتیبان در کلیپ‌بورد کپی شد!')));
                    }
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
                      if (context.mounted) {
                        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('بکاپ با موفقیت بازیابی شد!')));
                      }
                    }
                  },
                  icon: const Icon(Icons.restore),
                  label: const Text('بازیابی از کلیپ‌بورد'),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.quiz_outlined),
            title: const Text('اجرای مجدد آزمون تعیین سطح'),
            onTap: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PlacementScreen())),
          ),
        ],
      ),
    );
  }
}
