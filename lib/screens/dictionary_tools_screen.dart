import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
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
  bool _listening = false;
  List<String> _recentSearches = [];
  final TextEditingController _searchCtrl = TextEditingController();
  final TextEditingController _customSentenceCtrl = TextEditingController();
  List<String> _analyzedTokens = [];

  @override
  void initState() {
    super.initState();
    _loadRecent();
  }

  @override
  void dispose() {
    _searchCtrl.dispose();
    _customSentenceCtrl.dispose();
    super.dispose();
  }

  Future<void> _loadRecent() async {
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() => _recentSearches = prefs.getStringList('recent_dict_searches') ?? []);
    }
  }

  Future<void> _saveSearch(String term) async {
    if (term.trim().isEmpty) return;
    final prefs = await SharedPreferences.getInstance();
    final updated = [term.trim(), ..._recentSearches.where((e) => e != term.trim())].take(8).toList();
    await prefs.setStringList('recent_dict_searches', updated);
    if (mounted) setState(() => _recentSearches = updated);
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
        title: const Text('دیکشنری صوتی و تحلیلگر جمله'),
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
          TextField(
            controller: _searchCtrl,
            decoration: InputDecoration(
              border: const OutlineInputBorder(),
              prefixIcon: const Icon(Icons.search),
              hintText: 'جست‌وجوی کلمه، معنی یا موضوع...',
              suffixIcon: IconButton(
                icon: Icon(_listening ? Icons.mic : Icons.mic_none, color: _listening ? Colors.red : cs.primary),
                tooltip: 'جست‌وجوی صوتی',
                onPressed: () async {
                  if (_listening) {
                    await VoiceService.instance.stopListening();
                    setState(() => _listening = false);
                  } else {
                    setState(() => _listening = true);
                    await VoiceService.instance.startListening(
                      onResult: (txt, isFinal) {
                        setState(() {
                          _searchCtrl.text = txt;
                          _query = txt.trim().toLowerCase();
                          if (isFinal) {
                            _listening = false;
                            _saveSearch(txt);
                          }
                        });
                      },
                    );
                  }
                },
              ),
            ),
            onSubmitted: _saveSearch,
            onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
          ),
          if (_recentSearches.isNotEmpty) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 6,
              runSpacing: 4,
              children: _recentSearches.map((r) => ActionChip(
                    label: Text(r, style: const TextStyle(fontSize: 12)),
                    onPressed: () => setState(() {
                      _searchCtrl.text = r;
                      _query = r.toLowerCase();
                    }),
                  )).toList(),
            ),
          ],
          const SizedBox(height: 12),
          ...matches.map((w) => Card(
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
                        onPressed: () async {
                          await DbService.instance.addCustomWordToFsrs(w);
                          if (context.mounted) ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${w.word} به مرور اضافه شد.')));
                        },
                      ),
                    ],
                  ),
                ),
              )),
          const Divider(height: 28),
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
              IconButton(onPressed: () => VoiceService.instance.speak(_customSentenceCtrl.text), icon: const Icon(Icons.volume_up)),
            ],
          ),
          if (_analyzedTokens.isNotEmpty)
            Wrap(
              spacing: 6,
              runSpacing: 6,
              children: _analyzedTokens.map((tok) {
                final found = CurriculumData.dictionary[tok];
                return Chip(label: Text(found != null ? '$tok: ${found.persianMeaning}' : tok));
              }).toList(),
            ),
        ],
      ),
    );
  }
}
