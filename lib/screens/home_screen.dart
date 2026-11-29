import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/curriculum_data.dart';
import '../services/db_service.dart';
import '../services/theme_service.dart';
import '../services/voice_service.dart';
import '../utils/responsive.dart';
import '../widgets/bidi_text.dart';
import 'lesson_screen.dart';
import 'settings_screen.dart';
import 'placement_screen.dart';
import 'quick_practice_screen.dart';
import 'minimal_pairs_screen.dart';
import 'phonics_screen.dart';
import 'it_track_screen.dart';
import 'idioms_game_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  Map<String, int> _activity = {};
  Set<String> _completedLessons = {};
  Set<int> _coreWeekdays = {7, 2, 4, 5};
  String _userLevel = 'A0 (پایه صفر)';
  int _selectedMonth = 1;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final act = await DbService.instance.getActivityMap();
    final comp = await DbService.instance.getCompletedLessons();
    final core = await DbService.instance.getCoreWeekdays();
    final prefs = await SharedPreferences.getInstance();
    if (mounted) {
      setState(() {
        _activity = act;
        _completedLessons = comp;
        _coreWeekdays = core;
        _userLevel = prefs.getString('user_level') ?? 'A0 (پایه صفر)';
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final now = DateTime.now();
    final isCoreDay = _coreWeekdays.contains(now.weekday);
    final nextLesson = CurriculumData.lessons.firstWhere(
      (l) => !_completedLessons.contains(l.id),
      orElse: () => CurriculumData.lessons.last,
    );
    final startIdx = (_selectedMonth - 1) * 16;
    final monthLessons = CurriculumData.lessons.skip(startIdx).take(16).toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text('برنامه امروز'),
        actions: [
          IconButton(
            icon: Icon(ThemeService.instance.modeIcon),
            tooltip: 'تم: ${ThemeService.instance.modeLabelFa}',
            onPressed: () async {
              await ThemeService.instance.cycleMode();
              setState(() {});
            },
          ),
          IconButton(
            icon: const Icon(Icons.quiz_outlined),
            tooltip: 'تعیین سطح تحلیلی',
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const PlacementScreen()));
              _load();
            },
          ),
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            tooltip: 'تنظیمات',
            onPressed: () async {
              await Navigator.push(context, MaterialPageRoute(builder: (_) => const SettingsScreen()));
              _load();
            },
          ),
        ],
      ),
      body: ListView(
        padding: Responsive.pagePadding(context),
        children: [
          if (!VoiceService.instance.hasUkVoice || !VoiceService.instance.hasUsVoice)
            Card(
              color: cs.errorContainer,
              child: Padding(
                padding: const EdgeInsets.all(12),
                child: Text(
                  'بسته صدای آفلاین برخی لهجه‌ها روی گوشی نصب نیست. از تنظیمات گوشی > Text-to-speech output صدای انگلیسی را دانلود کن.',
                  style: TextStyle(fontSize: 12.5, color: cs.onErrorContainer),
                ),
              ),
            ),
          _WeeklyRhythmHeader(
            coreWeekdays: _coreWeekdays,
            completedCount: _activity.length,
            userLevel: _userLevel,
            onToggleDay: (weekday) async {
              await DbService.instance.toggleCoreWeekday(weekday);
              _load();
            },
          ),
          const SizedBox(height: 14),
          Card(
            color: cs.primaryContainer,
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isCoreDay ? 'روز اصلی برنامه (ستون هفته)' : 'روز اختیاری (شتاب‌دهنده بدون فشار)',
                    style: TextStyle(color: cs.onPrimaryContainer.withValues(alpha: 0.75), fontSize: 13),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    nextLesson.titleFa,
                    style: TextStyle(color: cs.onPrimaryContainer, fontSize: 18, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  Text('سطح فعلی: $_userLevel • ۶ مرحله کامل',
                      style: TextStyle(color: cs.onPrimaryContainer.withValues(alpha: 0.85), fontSize: 12.5)),
                  const SizedBox(height: 14),
                  const Text('الان چقدر انرژی داری؟', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      FilledButton(
                        onPressed: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => LessonScreen(lesson: nextLesson)));
                          _load();
                        },
                        child: const Text('سرحال: درس کامل (۶ مرحله)'),
                      ),
                      FilledButton.tonal(
                        onPressed: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => QuickPracticeScreen(minutes: 10, lesson: nextLesson)));
                          _load();
                        },
                        child: const Text('معمولی: مینی‌درس فشرده'),
                      ),
                      OutlinedButton(
                        onPressed: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => QuickPracticeScreen(minutes: 5, lesson: nextLesson)));
                          _load();
                        },
                        child: const Text('خیلی خسته‌ام: مرور سوایپی'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ActionChip(
                  avatar: const Icon(Icons.terminal, size: 18),
                  label: const Text('مسیر تخصصی IT'),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const ItTrackScreen())),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(Icons.abc, size: 18),
                  label: const Text('الفبا و آواشناسی'),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const PhonicsScreen())),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(Icons.graphic_eq, size: 18),
                  label: const Text('۲۴ جفت کمینه'),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MinimalPairsScreen())),
                ),
                const SizedBox(width: 8),
                ActionChip(
                  avatar: const Icon(Icons.extension, size: 18),
                  label: const Text('اصطلاحات و بازی'),
                  onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const IdiomsGameScreen())),
                ),
              ],
            ),
          ),
          const SizedBox(height: 18),
          const Text('مسیر کامل ۹ ماهه (انتخاب ماه)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: SegmentedButton<int>(
              segments: List.generate(9, (i) => ButtonSegment(value: i + 1, label: Text('ماه ${i + 1}'))),
              selected: {_selectedMonth},
              onSelectionChanged: (s) => setState(() => _selectedMonth = s.first),
            ),
          ),
          const SizedBox(height: 12),
          ...monthLessons.map((lesson) {
            final isDone = _completedLessons.contains(lesson.id);
            final prevDone = lesson.order == 1 || _completedLessons.contains(CurriculumData.lessons[lesson.order - 2].id);
            final unlocked = isDone || prevDone;

            return Card(
              margin: const EdgeInsets.only(bottom: 8),
              child: ListTile(
                leading: Icon(
                  isDone ? Icons.check_circle : (unlocked ? Icons.play_circle_outline : Icons.lock_outline),
                  color: isDone ? Colors.green : (unlocked ? cs.primary : cs.outline),
                ),
                title: Text(lesson.titleFa, style: TextStyle(fontWeight: FontWeight.w600, color: unlocked ? null : cs.outline)),
                subtitle: Text('${lesson.topicFa} • سطح ${lesson.level}'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: unlocked
                    ? () async {
                        await Navigator.push(context, MaterialPageRoute(builder: (_) => LessonScreen(lesson: lesson)));
                        _load();
                      }
                    : () => ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('ابتدا آزمون ۵ سؤالی درس قبلی را قبول شو.')),
                        ),
              ),
            );
          }),
          const SizedBox(height: 10),
          const EnText('Target: 3 Months (A2+) -> 9 Months (C1) • 144 lessons', style: TextStyle(color: Colors.grey, fontSize: 12)),
        ],
      ),
    );
  }
}

class _WeeklyRhythmHeader extends StatelessWidget {
  final Set<int> coreWeekdays;
  final int completedCount;
  final String userLevel;
  final Future<void> Function(int weekday) onToggleDay;

  const _WeeklyRhythmHeader({
    required this.coreWeekdays,
    required this.completedCount,
    required this.userLevel,
    required this.onToggleDay,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final days = [('ش', 6), ('ی', 7), ('د', 1), ('س', 2), ('چ', 3), ('پ', 4), ('ج', 5)];
    final compact = Responsive.isCompact(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              spacing: 8,
              children: [
                const Text('لمس هر روز = تغییر بین اصلی و اختیاری:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                Text('$completedCount روز کل • $userLevel', style: TextStyle(color: cs.primary, fontSize: 12)),
              ],
            ),
            const SizedBox(height: 10),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: days.map((d) {
                final isCore = coreWeekdays.contains(d.$2);
                return Flexible(
                  child: InkWell(
                    onTap: () => onToggleDay(d.$2),
                    borderRadius: BorderRadius.circular(12),
                    child: Column(
                      children: [
                        CircleAvatar(
                          radius: compact ? 13 : 16,
                          backgroundColor: isCore ? cs.primaryContainer : cs.surfaceContainerHighest,
                          child: Text(
                            d.$1,
                            style: TextStyle(
                              fontSize: compact ? 11 : 12,
                              fontWeight: FontWeight.bold,
                              color: isCore ? cs.onPrimaryContainer : cs.onSurfaceVariant,
                            ),
                          ),
                        ),
                        const SizedBox(height: 4),
                        Text(isCore ? 'اصلی' : 'اختیاری', style: TextStyle(fontSize: compact ? 9 : 10, color: cs.onSurfaceVariant)),
                      ],
                    ),
                  ),
                );
              }).toList(),
            ),
          ],
        ),
      ),
    );
  }
}
