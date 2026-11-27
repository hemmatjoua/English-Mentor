import 'package:flutter/material.dart';
import '../services/db_service.dart';
import '../data/curriculum_data.dart';
import '../utils/responsive.dart';

class CalendarAnalyticsScreen extends StatefulWidget {
  const CalendarAnalyticsScreen({super.key});

  @override
  State<CalendarAnalyticsScreen> createState() => _CalendarAnalyticsScreenState();
}

class _CalendarAnalyticsScreenState extends State<CalendarAnalyticsScreen> {
  DateTime _startDate = DateTime.now();
  Map<String, int> _activity = {};
  Set<int> _coreDays = {7, 2, 4, 5};
  int _activeWords = 0;
  int _passiveWords = 0;
  int _doneLessons = 0;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final start = await DbService.instance.getFirstLaunchDate();
    final act = await DbService.instance.getActivityMap();
    final core = await DbService.instance.getCoreWeekdays();
    final cards = await DbService.instance.getAllCards();
    final comp = await DbService.instance.getCompletedLessons();

    if (!mounted) return;
    setState(() {
      _startDate = start;
      _activity = act;
      _coreDays = core;
      _activeWords = cards.where((c) => c.isActiveMastered).length;
      _passiveWords = cards.where((c) => !c.isActiveMastered).length;
      _doneLessons = comp.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final days = List.generate(30, (i) => _startDate.add(Duration(days: i)));
    final totalMinutes = _activity.values.fold<int>(0, (a, b) => a + b);
    final attendedCount = _activity.length;

    return Scaffold(
      appBar: AppBar(title: const Text('تقویم و نمودار ۳۰ روزه')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: Responsive.pagePadding(context),
          children: [
            Card(
              elevation: 0,
              color: const Color(0xFFEFF6FF),
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'شروع مسیر از تاریخ: ${DbService.formatDayKey(_startDate)}',
                      style: const TextStyle(fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A)),
                    ),
                    const SizedBox(height: 6),
                    Text('روزهای تیک‌خورده: $attendedCount روز • مجموع تمرین: $totalMinutes دقیقه'),
                    const SizedBox(height: 4),
                    Text('واژگان فعال: $_activeWords | شناخت منفعل: $_passiveWords'),
                    const SizedBox(height: 10),
                    Text('پیشرفت کلی مسیر ۳ ماهه (A0 تا A2+): $_doneLessons از ${CurriculumData.lessons.length} درس'),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(value: CurriculumData.lessons.isEmpty ? 0 : _doneLessons / CurriculumData.lessons.length),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('تقویم ۳۰ روزه حضور (بدون صفرشدن پیشرفت)', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 6),
            const Text(
              'سبز = تمرین انجام‌شده | ضربدر = غیبت در روز اصلی (پیشرفت حفظ می‌شود) | خط تیره = روز اختیاری',
              style: TextStyle(fontSize: 12.5, color: Color(0xFF475569)),
            ),
            const SizedBox(height: 12),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.9,
              ),
              itemCount: days.length,
              itemBuilder: (_, i) {
                final d = days[i];
                final key = DbService.formatDayKey(d);
                final mins = _activity[key] ?? 0;
                final isPastOrToday = !d.isAfter(today);
                final isCore = _coreDays.contains(d.weekday);

                Color bg = const Color(0xFFF1F5F9);
                Widget icon = const Text('-', style: TextStyle(color: Color(0xFF94A3B8)));

                if (mins > 0) {
                  bg = const Color(0xFFDCFCE7);
                  icon = const Icon(Icons.check, color: Color(0xFF15803D), size: 18);
                } else if (isPastOrToday && d.isBefore(today)) {
                  if (isCore) {
                    bg = const Color(0xFFFEE2E2);
                    icon = const Icon(Icons.close, color: Color(0xFFB91C1C), size: 16);
                  }
                }

                return Semantics(
                  label: 'روز ${i + 1}',
                  child: Container(
                    decoration: BoxDecoration(
                      color: bg,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: key == DbService.formatDayKey(today) ? const Color(0xFF1D4ED8) : const Color(0xFFE2E8F0),
                        width: key == DbService.formatDayKey(today) ? 2 : 1,
                      ),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text('روز ${i + 1}', style: const TextStyle(fontSize: 10.5, fontWeight: FontWeight.w600)),
                        const SizedBox(height: 2),
                        icon,
                      ],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 24),
            const Text('نمودار میله‌ای دقیقه تمرین در ۳۰ روز', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 12),
            Container(
              height: 160,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: const Color(0xFFE2E8F0)),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: days.map((d) {
                  final key = DbService.formatDayKey(d);
                  final mins = _activity[key] ?? 0;
                  final h = (mins.clamp(0, 45) / 45) * 110;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1.5),
                      child: Container(
                        height: mins > 0 ? (h < 8 ? 8 : h) : 3,
                        decoration: BoxDecoration(
                          color: mins > 0 ? const Color(0xFF1D4ED8) : const Color(0xFFE2E8F0),
                          borderRadius: BorderRadius.circular(3),
                        ),
                      ),
                    ),
                  );
                }).toList(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
