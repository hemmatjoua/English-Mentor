import 'package:flutter/material.dart';
import '../data/curriculum_data.dart';
import '../services/db_service.dart';
import '../utils/responsive.dart';
import '../services/voice_service.dart';
import '../widgets/bidi_text.dart';
import 'settings_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  List<Map<String, dynamic>> _errors = [];
  int _activeCount = 0;
  int _totalCards = 0;
  String _searchQuery = '';

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final errs = await DbService.instance.getRecentErrors();
    final cards = await DbService.instance.getAllCards();
    if (mounted) {
      setState(() {
        _errors = errs;
        _totalCards = cards.length;
        _activeCount = cards.where((c) => c.isActiveMastered).length;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('مرجع افعال و حافظه خطاها'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'تنظیمات',
            onPressed: () => Navigator.push(
              context,
              MaterialPageRoute(builder: (_) => const SettingsScreen()),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: Responsive.pagePadding(context),
        children: [
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text('توانایی واقعی (بدون امتیاز مصنوعی)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  const SizedBox(height: 10),
                  Text('عبارات ارتقایافته به دانش فعال: $_activeCount از $_totalCards'),
                  const SizedBox(height: 6),
                  const Text('هدف ۳ ماهه: مکالمه بقا در کافه، دانشگاه و خرید (سطح A2+)'),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Text('دیکشنری جست‌وجوپذیر کلمات و عبارات', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.search),
              hintText: 'جست‌وجوی کلمه انگلیسی یا معنی فارسی...',
            ),
            onChanged: (v) => setState(() => _searchQuery = v.trim().toLowerCase()),
          ),
          const SizedBox(height: 8),
          ...CurriculumData.dictionary.values.where((w) {
            if (_searchQuery.isEmpty) return true;
            return w.word.toLowerCase().contains(_searchQuery) || w.persianMeaning.contains(_searchQuery);
          }).take(6).map((w) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 6),
                child: ListTile(
                  title: EnText('${w.word}  ${w.ipa}', style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text('${w.persianMeaning} • ${w.nuanceNote}'),
                  trailing: IconButton(
                    icon: const Icon(Icons.volume_up_outlined),
                    onPressed: () => VoiceService.instance.speak(w.word),
                  ),
                ),
              )),
          const SizedBox(height: 20),
          const Text('مرجع سریع افعال بی‌قاعده پرکاربرد', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          Card(
            elevation: 0,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: const BorderSide(color: Color(0xFFE2E8F0)),
            ),
            child: Column(
              children: CurriculumData.irregularVerbs.map((v) {
                return ListTile(
                  dense: true,
                  title: EnText('${v['base']}  ->  ${v['past']}  ->  ${v['pp']}',
                      style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(v['fa'] ?? ''),
                );
              }).toList(),
            ),
          ),
          const SizedBox(height: 20),
          const Text('حافظه بلندمدت خطاهای شخصی (تزریق خودکار به FSRS)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          if (_errors.isEmpty)
            const Text('هنوز خطایی ثبت نشده است؛ با انجام تمرین‌های دیکته و شبیه‌ساز این بخش پر می‌شود.')
          else
            ..._errors.map((e) => Card(
                  elevation: 0,
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(e['category'] as String, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        EnText('شما: ${e['user_input']}'),
                        EnText('اصلاح: ${e['correction']}', style: const TextStyle(color: Color(0xFF0F766E))),
                      ],
                    ),
                  ),
                )),
        ],
      ),
    );
  }
}
