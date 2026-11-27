import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../data/curriculum_data.dart';
import '../services/db_service.dart';
import '../services/theme_service.dart';
import 'minimal_pairs_screen.dart';
import '../utils/responsive.dart';
import '../widgets/bidi_text.dart';
import 'lesson_screen.dart';
import 'settings_screen.dart';
import 'placement_screen.dart';
import 'quick_practice_screen.dart';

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
  bool _softReentry = true;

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
        _softReentry = prefs.getBool('soft_reentry_enabled') ?? true;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final isCoreDay = _coreWeekdays.contains(now.weekday);
    final nextLesson = CurriculumData.lessons.firstWhere(
      (l) => !_completedLessons.contains(l.id),
      orElse: () => CurriculumData.lessons.last,
    );

    return Scaffold(
      appBar: AppBar(
        title: const Text('برنامه امروز'),
        actions: [
          IconButton(
            icon: Icon(ThemeService.instance.mode.value == ThemeMode.dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            tooltip: 'حالت شب / روز',
            onPressed: () async {
              await ThemeService.instance.toggle();
              setState(() {});
            },
          ),
          IconButton(
            icon: const Icon(Icons.quiz_outlined),
            tooltip: 'تعیین سطح',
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
          _WeeklyRhythmHeader(
            coreWeekdays: _coreWeekdays,
            completedCount: _activity.length,
            userLevel: _userLevel,
            onToggleDay: (weekday) async {
              await DbService.instance.toggleCoreWeekday(weekday);
              _load();
            },
          ),
          const SizedBox(height: 16),
          Card(
            elevation: 0,
            color: const Color(0xFF1E3A8A),
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    isCoreDay ? 'روز اصلی برنامه (ستون هفته)' : 'روز اختیاری (شتاب‌دهنده بدون فشار)',
                    style: const TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    nextLesson.titleFa,
                    style: TextStyle(color: Colors.white, fontSize: Responsive.fontScale(context, 18.5), fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'مکالمه + داستان کوتاه + گفتاری + دیکته + آزمون پایان درس',
                    style: TextStyle(color: Colors.white70, fontSize: 13),
                  ),
                  const SizedBox(height: 16),
                  Wrap(
                    spacing: 10,
                    runSpacing: 10,
                    children: [
                      FilledButton.tonal(
                        onPressed: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => LessonScreen(lesson: nextLesson)));
                          _load();
                        },
                        child: const Text('شروع درس امروز (۲۰ دقیقه)'),
                      ),
                      OutlinedButton(
                        style: OutlinedButton.styleFrom(foregroundColor: Colors.white, side: const BorderSide(color: Colors.white54)),
                        onPressed: () async {
                          await Navigator.push(context, MaterialPageRoute(builder: (_) => const QuickPracticeScreen()));
                          _load();
                        },
                        child: const Text('خیلی خسته‌ام (۲ دقیقه)'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 20),
          OutlinedButton.icon(
            onPressed: () => Navigator.push(context, MaterialPageRoute(builder: (_) => const MinimalPairsScreen())),
            icon: const Icon(Icons.graphic_eq),
            label: const Text('تمرین تخصصی تلفظ جفت‌های کمینه (th/s, v/w)'),
          ),
          const SizedBox(height: 16),
          const Text('مسیر ۱۲ درس ماه اول (با آزمون بازشدن درس بعد)', style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
          const SizedBox(height: 10),
          ...CurriculumData.lessons.map((lesson) {
            final isDone = _completedLessons.contains(lesson.id);
            final prevDone = lesson.order == 1 || _completedLessons.contains(CurriculumData.lessons[lesson.order - 2].id);
            final unlocked = isDone || prevDone;

            return Card(
              elevation: 0,
              margin: const EdgeInsets.only(bottom: 10),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: const BorderSide(color: Color(0xFFE2E8F0))),
              child: ListTile(
                leading: Icon(
                  isDone ? Icons.check_circle : (unlocked ? Icons.play_circle_outline : Icons.lock_outline),
                  color: isDone ? const Color(0xFF15803D) : (unlocked ? const Color(0xFF1D4ED8) : Colors.grey),
                ),
                title: Text(lesson.titleFa, style: TextStyle(fontWeight: FontWeight.w600, color: unlocked ? null : Colors.grey)),
                subtitle: Text('${lesson.topicFa} • سطح ${lesson.level}'),
                trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                onTap: unlocked
                    ? () async {
                        await Navigator.push(context, MaterialPageRoute(builder: (_) => LessonScreen(lesson: lesson)));
                        _load();
                      }
                    : () {
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(content: Text('ابتدا آزمون پایان درس قبلی را قبول شو تا این درس باز شود.')),
                        );
                      },
              ),
            );
          }),
          if (_softReentry) ...[
            const SizedBox(height: 10),
            Card(
              elevation: 0,
              color: const Color(0xFFECFDF5),
              child: const Padding(
                padding: EdgeInsets.all(14),
                child: Text(
                  'حالت شروع دوباره نرم فعال است: در روزهای اختیاری هیچ جریمه‌ای نیست و غیبت در روزهای اصلی پیشرفتت را صفر نمی‌کند.',
                  style: TextStyle(fontSize: 13, color: Color(0xFF065F46)),
                ),
              ),
            ),
          ],
          const SizedBox(height: 12),
          const EnText('Target: A0 -> A2+ in 12 weeks', style: TextStyle(color: Colors.grey, fontSize: 12)),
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
    final days = [
      ('ش', 6),
      ('ی', 7),
      ('د', 1),
      ('س', 2),
      ('چ', 3),
      ('پ', 4),
      ('ج', 5),
    ];
    final compact = Responsive.isCompact(context);

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: Colors.white, borderRadius: BorderRadius.circular(12), border: Border.all(color: const Color(0xFFE2E8F0))),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Wrap(
            alignment: WrapAlignment.spaceBetween,
            spacing: 8,
            children: [
              const Text('برای تبدیل روز اصلی/اختیاری روی روز بزن:', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13.5)),
              Text('$completedCount روز ثبت‌شده • $userLevel', style: const TextStyle(color: Color(0xFF1D4ED8), fontSize: 12)),
            ],
          ),
          const SizedBox(height: 12),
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
                        backgroundColor: isCore ? const Color(0xFFDBEAFE) : const Color(0xFFF1F5F9),
                        child: Text(
                          d.$1,
                          style: TextStyle(
                            fontSize: compact ? 11 : 12,
                            fontWeight: FontWeight.bold,
                            color: isCore ? const Color(0xFF1E3A8A) : const Color(0xFF64748B),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(isCore ? 'اصلی' : 'اختیاری', style: TextStyle(fontSize: compact ? 9 : 10.5, color: const Color(0xFF64748B))),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }
}
