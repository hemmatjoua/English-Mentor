import 'package:flutter/material.dart';
import '../data/it_data.dart';
import '../models/lesson_models.dart';
import '../services/db_service.dart';
import '../services/voice_service.dart';
import '../utils/responsive.dart';
import '../widgets/bidi_text.dart';

class ItTrackScreen extends StatefulWidget {
  const ItTrackScreen({super.key});

  @override
  State<ItTrackScreen> createState() => _ItTrackScreenState();
}

class _ItTrackScreenState extends State<ItTrackScreen> {
  String _selectedCat = ItData.categories.first;
  String _query = '';

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final filtered = ItData.terms.where((t) {
      if (_query.isNotEmpty) {
        return t.term.toLowerCase().contains(_query) || t.meaningFa.contains(_query);
      }
      return t.category == _selectedCat;
    }).toList();

    return Scaffold(
      appBar: AppBar(title: const Text('مسیر تخصصی IT و برنامه‌نویسی')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: Responsive.pagePadding(context).copyWith(bottom: 36),
          children: [
            TextField(
              decoration: const InputDecoration(
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.search),
                hintText: 'جست‌وجوی اصطلاح IT (مثلاً endpoint، باگ، دیتابیس)...',
              ),
              onChanged: (v) => setState(() => _query = v.trim().toLowerCase()),
            ),
            const SizedBox(height: 12),
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: ItData.categories.map((cat) {
                  return Padding(
                    padding: const EdgeInsets.only(left: 8),
                    child: ChoiceChip(
                      label: Text(cat),
                      selected: _selectedCat == cat && _query.isEmpty,
                      onSelected: (_) => setState(() {
                        _selectedCat = cat;
                        _query = '';
                      }),
                    ),
                  );
                }).toList(),
              ),
            ),
            const SizedBox(height: 14),
            ...filtered.map((t) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: EnText(t.term, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(t.meaningFa, style: TextStyle(color: cs.primary, fontWeight: FontWeight.w600)),
                        EnText(t.exampleEn, style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                      ],
                    ),
                    trailing: Wrap(
                      spacing: 4,
                      children: [
                        IconButton(icon: const Icon(Icons.volume_up_outlined), onPressed: () => VoiceService.instance.speak(t.term)),
                        IconButton(
                          icon: Icon(Icons.add_circle_outline, color: cs.primary),
                          tooltip: 'افزودن به مرور FSRS',
                          onPressed: () async {
                            await DbService.instance.addCustomWordToFsrs(WordInfo(
                              word: t.term,
                              ipaUs: '/${t.term}/',
                              ipaUk: '/${t.term}/',
                              persianMeaning: t.meaningFa,
                              nuanceNote: 'اصطلاح تخصصی ${t.category}',
                              exampleEn: t.exampleEn,
                              exampleFa: t.meaningFa,
                              category: t.category,
                            ));
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('${t.term} به مرور FSRS اضافه شد.')));
                            }
                          },
                        ),
                      ],
                    ),
                  ),
                )),
            const Divider(height: 28),
            const Text('سناریوهای واقعی محیط کار IT (برای تمرین در شبیه‌ساز)', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const SizedBox(height: 8),
            ...ItData.itScenarios.map((s) => Card(
                  margin: const EdgeInsets.only(bottom: 8),
                  child: ListTile(
                    title: Text(s.titleFa, style: const TextStyle(fontWeight: FontWeight.bold)),
                    subtitle: Text('${s.settingFa} • سطح ${s.level}'),
                    trailing: IconButton(
                      icon: const Icon(Icons.volume_up),
                      onPressed: () => VoiceService.instance.speak(s.steps.first.botEn),
                    ),
                  ),
                )),
          ],
        ),
      ),
    );
  }
}
