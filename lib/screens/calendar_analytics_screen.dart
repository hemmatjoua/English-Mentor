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
  int _selectedMonth = 1; // 1 = days 1..30, 2 = days 31..60, 3 = days 61..90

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
    final cs = Theme.of(context).colorScheme;
    final today = DateTime(DateTime.now().year, DateTime.now().month, DateTime.now().day);
    final offsetDays = (_selectedMonth - 1) * 30;
    final monthDays = List.generate(30, (i) => _startDate.add(Duration(days: offsetDays + i)));

    int monthMinutes = 0;
    int monthAttended = 0;
    int monthCoreMissed = 0;
    for (final d in monthDays) {
      final key = DbService.formatDayKey(d);
      final mins = _activity[key] ?? 0;
      if (mins > 0) {
        monthMinutes += mins;
        monthAttended++;
      } else if (d.isBefore(today) && _coreDays.contains(d.weekday)) {
        monthCoreMissed++;
      }
    }

    return Scaffold(
      appBar: AppBar(title: const Text('تحلیل ماهانه و نمودار ۳۰ روزه')),
      body: RefreshIndicator(
        onRefresh: _load,
        child: ListView(
          padding: Responsive.pagePadding(context),
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<int>(
                segments: List.generate(
                  9,
                  (i) => ButtonSegment(value: i + 1, label: Text('ماه ${i + 1}')),
                ),
                selected: {_selectedMonth},
                onSelectionChanged: (s) => setState(() => _selectedMonth = s.first),
              ),
            ),
            const SizedBox(height: 14),
            Card(
              elevation: 0,
              color: cs.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('آمار دقیق ماه $_selectedMonth (از تاریخ ${DbService.formatDayKey(monthDays.first)})',
                        style: TextStyle(fontWeight: FontWeight.bold, color: cs.onPrimaryContainer)),
                    const SizedBox(height: 6),
                    Text('حضور: $monthAttended روز • غیبت روز اصلی: $monthCoreMissed روز • مجموع: $monthMinutes دقیقه',
                        style: TextStyle(color: cs.onPrimaryContainer)),
                    const SizedBox(height: 4),
                    Text('واژگان فعال: $_activeWords | شناخت منفعل: $_passiveWords',
                        style: TextStyle(color: cs.onPrimaryContainer)),
                    const SizedBox(height: 10),
                    Text('پیشرفت مسیر ۹ ماهه (A0 تا C1): $_doneLessons از ${CurriculumData.lessons.length} درس',
                        style: TextStyle(color: cs.onPrimaryContainer, fontWeight: FontWeight.w600)),
                    const SizedBox(height: 6),
                    LinearProgressIndicator(value: _doneLessons / CurriculumData.lessons.length),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            const Text('تقویم ۳۰ روزه (سبز = انجام‌شده | ضربدر = غیبت روز اصلی | خط تیره = اختیاری)',
                style: TextStyle(fontSize: 12.5)),
            const SizedBox(height: 10),
            GridView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 6,
                crossAxisSpacing: 8,
                mainAxisSpacing: 8,
                childAspectRatio: 0.9,
              ),
              itemCount: monthDays.length,
              itemBuilder: (_, i) {
                final d = monthDays[i];
                final key = DbService.formatDayKey(d);
                final mins = _activity[key] ?? 0;
                final isCore = _coreDays.contains(d.weekday);

                Color bg = cs.surfaceContainerHighest;
                Widget icon = Text('-', style: TextStyle(color: cs.onSurfaceVariant));

                if (mins > 0) {
                  bg = Colors.green.withValues(alpha: 0.22);
                  icon = const Icon(Icons.check, color: Colors.green, size: 18);
                } else if (d.isBefore(today) && isCore) {
                  bg = cs.errorContainer;
                  icon = Icon(Icons.close, color: cs.onErrorContainer, size: 16);
                }

                return Container(
                  decoration: BoxDecoration(
                    color: bg,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: key == DbService.formatDayKey(today) ? cs.primary : cs.outlineVariant,
                      width: key == DbService.formatDayKey(today) ? 2 : 1,
                    ),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('روز ${offsetDays + i + 1}', style: const TextStyle(fontSize: 10, fontWeight: FontWeight.w600)),
                      const SizedBox(height: 2),
                      icon,
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 20),
            const Text('نمودار میله‌ای دقیقه تمرین در این ماه', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
            const SizedBox(height: 10),
            Container(
              height: 150,
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest,
                borderRadius: BorderRadius.circular(12),
                border: Border.all(color: cs.outlineVariant),
              ),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: monthDays.map((d) {
                  final key = DbService.formatDayKey(d);
                  final mins = _activity[key] ?? 0;
                  final h = (mins.clamp(0, 45) / 45) * 105;
                  return Expanded(
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 1.5),
                      child: Container(
                        height: mins > 0 ? (h < 8 ? 8 : h) : 3,
                        decoration: BoxDecoration(
                          color: mins > 0 ? cs.primary : cs.outlineVariant,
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
