import 'dart:async';
import 'package:flutter/material.dart';
import '../models/lesson_models.dart';
import '../services/db_service.dart';
import '../services/fsrs_engine.dart';
import '../services/voice_service.dart';
import '../widgets/bidi_text.dart';

enum ReviewMode { listening, activeReverse, cloze, bookmarkedOnly }

class ReviewScreen extends StatefulWidget {
  const ReviewScreen({super.key});

  @override
  State<ReviewScreen> createState() => _ReviewScreenState();
}

class _ReviewScreenState extends State<ReviewScreen> {
  List<SrsCard> _cards = [];
  int _idx = 0;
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

  Future<void> _load() async {
    final all = await DbService.instance.getAllCards();
    final filtered = _mode == ReviewMode.bookmarkedOnly ? all.where((c) => c.isBookmarked).toList() : all;
    if (mounted) {
      setState(() {
        _cards = filtered.isEmpty ? all : filtered;
        _idx = 0;
      });
    }
  }

  void _toggleHandsFree() {
    setState(() => _handsFree = !_handsFree);
    _handsFreeTimer?.cancel();
    if (_handsFree && _cards.isNotEmpty) {
      VoiceService.instance.speak(_handsFreeRepeat > 1 ? '${_cards[_idx].frontEn}. ${_cards[_idx].frontEn}' : _cards[_idx].frontEn);
      _handsFreeTimer = Timer.periodic(const Duration(seconds: 6), (_) {
        if (!mounted || !_handsFree) return;
        setState(() => _idx = (_idx + 1) % _cards.length);
        VoiceService.instance.speak(_handsFreeRepeat > 1 ? '${_cards[_idx].frontEn}. ${_cards[_idx].frontEn}' : _cards[_idx].frontEn);
      });
    }
  }

  Future<void> _rate(FsrsRating rating) async {
    var updated = FsrsEngine.schedule(_cards[_idx], rating);
    if (_mode == ReviewMode.activeReverse && (rating == FsrsRating.good || rating == FsrsRating.easy)) {
      updated = updated.copyWith(isActiveMastered: true);
    }
    await DbService.instance.upsertCard(updated);
    await DbService.instance.logTodayActivity(5);
    setState(() {
      _cards[_idx] = updated;
      _showAnswer = false;
      _clozeCtrl.clear();
      _idx = (_idx + 1) % _cards.length;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (_cards.isEmpty) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final card = _cards[_idx];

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
        padding: const EdgeInsets.all(16),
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
                  _showAnswer = false;
                  _load();
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  card.isActiveMastered ? 'سطح: دانش فعال' : 'سطح: شناخت منفعل',
                  style: TextStyle(color: card.isActiveMastered ? const Color(0xFF15803D) : const Color(0xFF475569), fontWeight: FontWeight.w600),
                ),
                IconButton(
                  icon: Icon(card.isBookmarked ? Icons.star : Icons.star_border, color: Colors.amber[700]),
                  onPressed: () async {
                    final updated = card.copyWith(isBookmarked: !card.isBookmarked);
                    await DbService.instance.upsertCard(updated);
                    setState(() => _cards[_idx] = updated);
                  },
                ),
              ],
            ),
            Expanded(
              child: Card(
                elevation: 0,
                shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16), side: const BorderSide(color: Color(0xFFE2E8F0))),
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (_mode == ReviewMode.activeReverse) ...[
                        const Text('معادل انگلیسی این عبارت را بساز/بگو:', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                        const SizedBox(height: 10),
                        Text(card.backFa, textAlign: TextAlign.center, style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                      ] else if (_mode == ReviewMode.listening) ...[
                        const Text('گوش بده و معنی را حدس بزن:', style: TextStyle(fontSize: 13, color: Color(0xFF64748B))),
                        const SizedBox(height: 12),
                        IconButton.filled(onPressed: () => VoiceService.instance.speak(card.frontEn), icon: const Icon(Icons.volume_up, size: 32)),
                      ] else if (_mode == ReviewMode.cloze) ...[
                        EnText(card.clozeEn, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                        const SizedBox(height: 12),
                        Directionality(
                          textDirection: TextDirection.ltr,
                          child: TextField(controller: _clozeCtrl, decoration: const InputDecoration(border: OutlineInputBorder(), hintText: 'Missing word...')),
                        ),
                      ] else ...[
                        EnText(card.frontEn, textAlign: TextAlign.center, style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
                      ],
                      if (_showAnswer) ...[
                        const Divider(height: 28),
                        EnText(card.frontEn, textAlign: TextAlign.center, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold, color: Color(0xFF1E3A8A))),
                        const SizedBox(height: 6),
                        Text(card.backFa, style: const TextStyle(fontSize: 16)),
                        const SizedBox(height: 6),
                        Text(card.collocationNote, style: const TextStyle(color: Color(0xFF0F766E), fontSize: 13)),
                        IconButton(onPressed: () => VoiceService.instance.speak(card.frontEn), icon: const Icon(Icons.volume_up)),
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
                  Expanded(child: OutlinedButton(onPressed: () => _rate(FsrsRating.again), child: Text('دوباره\n${FsrsEngine.previewInterval(card, FsrsRating.again)}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5)))),
                  const SizedBox(width: 6),
                  Expanded(child: OutlinedButton(onPressed: () => _rate(FsrsRating.hard), child: Text('سخت\n${FsrsEngine.previewInterval(card, FsrsRating.hard)}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5)))),
                  const SizedBox(width: 6),
                  Expanded(child: FilledButton(onPressed: () => _rate(FsrsRating.good), child: Text('خوب\n${FsrsEngine.previewInterval(card, FsrsRating.good)}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5)))),
                  const SizedBox(width: 6),
                  Expanded(child: FilledButton.tonal(onPressed: () => _rate(FsrsRating.easy), child: Text('آسان\n${FsrsEngine.previewInterval(card, FsrsRating.easy)}', textAlign: TextAlign.center, style: const TextStyle(fontSize: 11.5)))),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
