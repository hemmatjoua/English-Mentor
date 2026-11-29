import 'package:flutter/material.dart';
import '../data/curriculum_data.dart';
import '../services/voice_service.dart';
import '../utils/responsive.dart';
import '../widgets/bidi_text.dart';

class PhonicsScreen extends StatelessWidget {
  const PhonicsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('آواشناسی و خواندن ترکیبات حروف')),
      body: SafeArea(
        top: false,
        child: ListView(
        padding: Responsive.pagePadding(context),
        children: [
          const Text(
            'اگر از صفر شروع می‌کنی، این ۷ الگوی کلیدی کمک می‌کنند کلمات انگلیسی را راحت‌تر بخوانی و تلفظ کنی:',
            style: TextStyle(fontSize: 14.5),
          ),
          const SizedBox(height: 12),
          ...CurriculumData.phonics.map((p) => Card(
                elevation: 0,
                margin: const EdgeInsets.only(bottom: 10),
                child: ListTile(
                  title: Text('${p.pattern}  ←  ${p.soundFa}', style: const TextStyle(fontWeight: FontWeight.bold)),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SizedBox(height: 4),
                      EnText(p.examplesEn, style: TextStyle(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      Text(p.noteFa),
                    ],
                  ),
                  trailing: IconButton(
                    icon: const Icon(Icons.volume_up),
                    onPressed: () => VoiceService.instance.speak(p.examplesEn, overrideMultiplier: 0.75),
                  ),
                ),
              )),
        ],
      ),
      ),
    );
  }
}
