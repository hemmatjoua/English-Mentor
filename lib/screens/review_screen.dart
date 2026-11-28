import 'dart:async';
import 'package:flutter/material.dart';
import '../models/lesson_models.dart';
import '../services/db_service.dart';
import '../services/fsrs_engine.dart';
import '../services/voice_service.dart';
import '../utils/responsive.dart';
import '../widgets/bidi_text.dart';

enum ReviewMode { activeReverse, listening, cloze, bookmarkedOnly }

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  List<SrsCard> _queue = [];
  int _completedInSession = 0;
  int _initialQueueCount = 0;
  bool _showAnswer = false;
  bool _handsFree = false;
  int _handsFreeRepeat = 1;
  Timer? _handsFreeTimer;
  ReviewMode _mode = ReviewMode.activeReverse;
  final TextEditingController _clozeCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _load();
  }

  @override
  void dispose() {
    _handsFreeTimer?.cancel();
    _clozeCtrl.dispose();
    VoiceService.instance.stopAll();
    super.dispose();
  }

  Future<void> _load({bool includeFuture = false}) async {
    final list = includeFuture ? await DbService.instance.getAllCards() : await DbService.instance.getDueCards();
    final filtered = _mode == ReviewMode.bookmarkedOnly ? list.where((c) => c.isBookmarked).toList() : list;
    if (mounted) {
      setState(() {
        _queue = filtered;
        _initialQueueCount = filtered.length;
        _completedInSession = 0;
        _showAnswer = false;
      });
    }
  }

  void _toggleHandsFree() {
    setState(() => _handsFree = !_handsFree);
    _handsFreeTimer?.cancel();
    if (_handsFree && _queue.isNotEmpty) {
      int i = 0;
      VoiceService.instance.speak(_handsFreeRepeat > 1 ? '${_queue[0].frontEn}. ${_queue[0].frontEn}' : _queue[0].frontEn);
      _handsFreeTimer = Timer.periodic(const Duration(seconds: 6), (_) {
        if (!mounted || !_handsFree || _queue.isEmpty) return;
        i = (i + 1) % _queue.length;
        VoiceService.instance.speak(_handsFreeRepeat > 1 ? '${_queue[i].frontEn}. ${_queue[i].frontEn}' : _queue[i].frontEn);
      });
    }
  }

  Future<void> _rate(FsrsRating rating) async {
    final card = _queue.first;
    var updated = FsrsEngine.schedule(card, rating);
    if (_mode == ReviewMode.activeReverse && (rating == FsrsRating.good || rating == FsrsRating.easy)) {
      updated = updated.copyWith(isActiveMastered: true);
    }
    await DbService.instance.upsertCard(updated);
    await DbService.instance.logTodayActivity(2);

    final nextLabel = FsrsEngine.previewInterval(card, rating);
    setState(() {
      _queue.removeAt(0);
      if (rating == FsrsRating.again) {
        _queue.add(updated);
      } else {
        _completedInSession++;
      }
      _showAnswer = false;
      _clozeCtrl.clear();
    });

    if (mounted) {
      ScaffoldMessenger.of(context).clearSnackBars();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          duration: const Duration(seconds: 2),
          content: Text('ثبت شد! مرور بعدی این کارت: $nextLabel دیگر'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Text('مرور هوشمند FSRS'),
        actions: [
          PopupMenuButton<int>(
            tooltip: 'تکرار هندزفری',
            icon: Text('${_handsFreeRepeat}x', style: const TextStyle(fontWeight: FontWeight.bold)),
            onSelected: (v) => setState(() => _handsFreeRepeat = v),
            itemBuilder: (_) => const [
              PopupMenuItem(value: 1, child: Text('پخش ۱ بار هر عبارت')),
              PopupMenuItem(value: 2, child: Text('پخش ۲ بار هر عبارت')),
            ],
          ),
          TextButton.icon(
            onPressed: _toggleHandsFree,
            icon: Icon(_handsFree ? Icons.headphones : Icons.headphones_outlined),
            label: Text(_handsFree ? 'توقف' : 'هندزفری'),
          ),
        ],
      ),
      body: Padding(
        padding: Responsive.pagePadding(context),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: SegmentedButton<ReviewMode>(
                segments: const [
                  ButtonSegment(value: ReviewMode.activeReverse, label: Text('معکوس (فعال)')),
                  ButtonSegment(value: ReviewMode.listening, label: Text('شنیداری')),
                  ButtonSegment(value: ReviewMode.cloze, label: Text('جای خالی')),
                  ButtonSegment(value: ReviewMode.bookmarkedOnly, label: Text('ستاره‌دار')),
                ],
                selected: {_mode},
                onSelectionChanged: (s) {
                  _mode = s.first;
                  _load();
                },
              ),
            ),
            const SizedBox(height: 12),
            if (_queue.isEmpty) ...[
              Expanded(
                child: Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.check_circle_outline, size: 64, color: Colors.green),
                      const SizedBox(height: 12),
                      const Text('همه مرورهای امروز تمام شد!', style: TextStyle(fontSize: 19, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      const Text('برای یادگیری کارت‌های بیشتر، درس جدید بخوان یا مرور پیش‌دستانه را بزن.'),
                      const SizedBox(height: 16),
                      FilledButton.tonal(
                        onPressed: () => _load(includeFuture: true),
                        child: const Text('مرور پیش‌دستانه کل کارت‌ها'),
                      ),
                    ],
                  ),
                ),
              ),
            ] else ...[
              LinearProgressIndicator(
                value: _initialQueueCount == 0 ? 0 : (_completedInSession / _initialQueueCount).clamp(0.0, 1.0),
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('باقی‌مانده امروز: ${_queue.length} کارت', style: const TextStyle(fontWeight: FontWeight.bold)),
                  IconButton(
                    icon: Icon(_queue.first.isBookmarked ? Icons.star : Icons.star_border, color: Colors.amber[700]),
                    onPressed: () async {
                      final updated = _queue.first.copyWith(isBookmarked: !_queue.first.isBookmarked);
                      await DbService.instance.upsertCard(updated);
                      setState(() => _queue[0] = updated);
                    },
                  ),
                ],
              ),
              Expanded(
                child: Card(
                  elevation: 0,
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        if (_mode == ReviewMode.activeReverse) ...[
                          Text('معادل انگلیسی را بگو یا در ذهن بساز:', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                          const SizedBox(height: 10),
                          Text(_queue.first.backFa, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                        ] else if (_mode == ReviewMode.listening) ...[
                          Text('گوش بده و معنی را حدس بزن:', style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant)),
                          const SizedBox(height: 12),
                          IconButton.filled(
                            onPressed: () => VoiceService.instance.speak(_queue.first.frontEn),
                            icon: const Icon(Icons.volume_up, size: 32),
                          ),
                        ] else if (_mode == ReviewMode.cloze) ...[
                          EnText(_queue.first.clozeEn, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 12),
                          Directionality(
                            textDirection: TextDirection.ltr,
                            child: TextField(controller: _clozeCtrl, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Missing word...')),
                          ),
                        ] else ...[
                          EnText(_queue.first.frontEn, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                        ],
                        if (_showAnswer) ...[
                          const Divider(height: 28),
                          EnText(_queue.first.frontEn, textAlign: TextAlign.center, style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: cs.primary)),
                          const SizedBox(height: 6),
                          Text(_queue.first.backFa, style: const TextStyle(fontSize: 16)),
                          const SizedBox(height: 6),
                          Text(_queue.first.collocationNote, style: TextStyle(color: cs.secondary, fontSize: 13)),
                          IconButton(onPressed: () => VoiceService.instance.speak(_queue.first.frontEn), icon: const Icon(Icons.volume_up)),
                        ],
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              if (!_showAnswer)
                FilledButton(onPressed: () => setState(() => _showAnswer = true), child: const Text('نمایش پاسخ'))
              else
                Row(
                  children: [
                    Expanded(child: OutlinedButton(onPressed: () => _rate(FsrsRating.again), child: Text('دوباره\n${FsrsEngine.previewInterval(_queue.first, FsrsRating.again)}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5)))),
                    const SizedBox(width: 6),
                    Expanded(child: OutlinedButton(onPressed: () => _rate(FsrsRating.hard), child: Text('سخت\n${FsrsEngine.previewInterval(_queue.first, FsrsRating.hard)}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5)))),
                    const SizedBox(width: 6),
                    Expanded(child: FilledButton(onPressed: () => _rate(FsrsRating.good), child: Text('خوب\n${FsrsEngine.previewInterval(_queue.first, FsrsRating.good)}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5)))),
                    const SizedBox(width: 6),
                    Expanded(child: FilledButton.tonal(onPressed: () => _rate(FsrsRating.easy), child: Text('آسان\n${FsrsEngine.previewInterval(_queue.first, FsrsRating.easy)}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5)))),
                  ],
                ),
            ],
          ],
        ),
      ),
    );
  }
}
