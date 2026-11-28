import 'package:flutter/material.dart';
import '../data/curriculum_data.dart';
import '../services/db_service.dart';
import '../services/voice_service.dart';
import '../utils/responsive.dart';
import '../widgets/bidi_text.dart';
import 'settings_screen.dart';

class DictionaryToolsScreen extends StatefulWidget {
  const DictionaryToolsScreen({super.key});

  @override
  State<DictionaryToolsScreen> createState() => _DictionaryToolsScreenState();
}

class _DictionaryToolsScreenState extends State<DictionaryToolsScreen> {
  String _query = '';
  final TextEditingController _customSentenceCtrl = TextEditingController();
  List<String> _analyzedTokens = [];

  @override
  void dispose() {
    _customSentenceCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final matches = CurriculumData.dictionary.values.where((w) {
      if (_query.isEmpty) return true;
      return w.word.toLowerCase().contains(_query) || w.persianMeaning.contains(_query) || w.category.contains(_query);
    }).take(25).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('دیکشنری جامع و تحلیلگر جمله'),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen())),
          ),
        ],
      ),
      body: ListView(
        padding: Responsive.pagePadding(context),
        children: [
          const Text('تحلیلگر جمله دلخواه (کپی از یوتیوب/مقاله)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          Directionality(
            textDirection: TextDirection.ltr,
            child: TextField(
              controller: _customSentenceCtrl,
              decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Paste any English sentence here...'),
            ),
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              FilledButton.tonal(
                onPressed: () {
                  final tokens = _customSentenceCtrl.text
                      .toLowerCase()
                      .replaceAll(RegExp(r"[^a-z\s']"), '')
                      .split(RegExp(r'\s+'))
                      .where((e) => e.isNotEmpty)
                      .toList();
                  setState(() => _analyzedTokens = tokens);
                },
                child: const Text('تجزیه کلمات'),
              ),
              const SizedBox(width: 8),
              IconButton(
                onPressed: () => VoiceService.instance.speak(_customSentenceCtrl.text),
                icon: const Icon(Icons.volume_up),
              ),
            ],
          ),
          if (_analyzedTokens.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _analyzedTokens.map((tok) {
                final found = CurriculumData.dictionary[tok];
                return Chip(
                  label: Text(found != null ? '$tok: ${found.persianMeaning}' : tok),
                );
              }).toList(),
            ),
          const Divider(height: 28),
          Text('دیکشنری موضوعی (${CurriculumData.dictionary.length} کلمه و عبارت)',
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
          const SizedBox(height: 8),
          TextField(
            decoration: const InputDecoration(
              border: OutlineInputBorder(),
              prefixIcon: Icon(Icons.search),
              hintText: 'جست‌وجوی کلمه، معنی یا موضوع (مثلاً دانشگاه، خرید)...',
            ),
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          ),
          const SizedBox(height: 10),
          ...matches.map((w) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  title: EnText('${w.word}  ${w.ipaUs}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Text('${w.persianMeaning} (${w.category}) • ${w.nuanceNote}'),
                  trailing: Wrap(
                    spacing: 4,
                    children: [
                      IconButton(icon: const Icon(Icons.volume_up_outlined), onPressed: () => VoiceService.instance.speak(w.word)),
                      IconButton(
                        icon: Icon(Icons.add_circle_outline, color: cs.primary),
                        tooltip: 'افزودن به FSRS',
                        onPressed: () async {
                          await DbService.instance.addCustomWordToFsrs(w);
                          if (context.mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${w.word} به مرور اضافه شد.')));
                          }
                        },
                      ),
                    ],
                  ),
                ),
              )),
        ],
      ),
    );
  }
}
