import 'dart:convert';
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/lesson_models.dart';
import '../data/curriculum_data.dart';

class DbService {
  DbService._();
  static final DbService instance = DbService._();

  Database? _db;

  Future<void> init() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'english_mentor_v4.db');
    _db = await openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE cards (
            id TEXT PRIMARY KEY,
            front_en TEXT,
            back_fa TEXT,
            example_en TEXT,
            cloze_en TEXT,
            cloze_answer TEXT,
            collocation_note TEXT,
            is_active_mastered INTEGER,
            is_bookmarked INTEGER,
            stability REAL,
            difficulty REAL,
            reps INTEGER,
            lapses INTEGER,
            due_date TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE activity_logs (
            day_key TEXT PRIMARY KEY,
            minutes INTEGER,
            is_core_day INTEGER
          )
        ''');
        await db.execute('''
          CREATE TABLE error_history (
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            category TEXT,
            user_input TEXT,
            correction TEXT,
            created_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE lesson_notes (
            lesson_id TEXT PRIMARY KEY,
            note_text TEXT,
            updated_at TEXT
          )
        ''');
        await db.execute('''
          CREATE TABLE lesson_progress (
            lesson_id TEXT PRIMARY KEY,
            completed INTEGER,
            exam_score INTEGER,
            completed_at TEXT
          )
        ''');
      },
    );
    await _db!.execute('CREATE INDEX IF NOT EXISTS idx_cards_due ON cards(due_date)');
    await _db!.execute('CREATE INDEX IF NOT EXISTS idx_err_cat ON error_history(category)');
    await _ensureFirstLaunchDate();
    await _seedInitialCards();
  }

  Future<void> _ensureFirstLaunchDate() async {
    final prefs = await SharedPreferences.getInstance();
    if (!prefs.containsKey('first_launch_date')) {
      await prefs.setString('first_launch_date', formatDayKey(DateTime.now()));
    }
    if (!prefs.containsKey('core_weekdays')) {
      await prefs.setStringList('core_weekdays', ['7', '2', '4', '5']);
    }
  }

  static String formatDayKey(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Future<DateTime> getFirstLaunchDate() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString('first_launch_date') ?? formatDayKey(DateTime.now());
    return DateTime.parse(raw);
  }

  Future<Set<int>> getCoreWeekdays() async {
    final prefs = await SharedPreferences.getInstance();
    final list = prefs.getStringList('core_weekdays') ?? ['7', '2', '4', '5'];
    return list.map(int.parse).toSet();
  }

  Future<void> toggleCoreWeekday(int weekday) async {
    final prefs = await SharedPreferences.getInstance();
    final current = await getCoreWeekdays();
    if (current.contains(weekday)) {
      if (current.length > 1) current.remove(weekday);
    } else {
      current.add(weekday);
    }
    await prefs.setStringList('core_weekdays', current.map((e) => e.toString()).toList());
  }

  Future<void> _seedInitialCards() async {
    final count = Sqflite.firstIntValue(await _db!.rawQuery('SELECT COUNT(*) FROM cards'));
    if (count == 0) {
      final batch = _db!.batch();
      final nowIso = DateTime.now().toIso8601String();
      for (final seed in CurriculumData.lessons.first.srsSeeds) {
        batch.insert('cards', {
          'id': seed.id,
          'front_en': seed.frontEn,
          'back_fa': seed.backFa,
          'example_en': seed.exampleEn,
          'cloze_en': seed.clozeEn,
          'cloze_answer': seed.clozeAnswer,
          'collocation_note': seed.collocationNote,
          'is_active_mastered': 0,
          'is_bookmarked': 0,
          'stability': 1.0,
          'difficulty': 4.5,
          'reps': 0,
          'lapses': 0,
          'due_date': nowIso,
        });
      }
      await batch.commit(noResult: true);
    }
  }

  Future<void> feedLessonCardsToFsrs(LessonItem lesson) async {
    final batch = _db!.batch();
    final nowIso = DateTime.now().toIso8601String();
    for (final seed in lesson.srsSeeds) {
      batch.insert(
        'cards',
        {
          'id': seed.id,
          'front_en': seed.frontEn,
          'back_fa': seed.backFa,
          'example_en': seed.exampleEn,
          'cloze_en': seed.clozeEn,
          'cloze_answer': seed.clozeAnswer,
          'collocation_note': seed.collocationNote,
          'is_active_mastered': 0,
          'is_bookmarked': 0,
          'stability': 1.0,
          'difficulty': 4.5,
          'reps': 0,
          'lapses': 0,
          'due_date': nowIso,
        },
        conflictAlgorithm: ConflictAlgorithm.ignore,
      );
    }
    await batch.commit(noResult: true);
  }

  Future<void> addCustomWordToFsrs(WordInfo info) async {
    await upsertCard(SrsCard(
      id: 'dict_${info.word.toLowerCase()}',
      frontEn: info.word,
      backFa: info.persianMeaning,
      exampleEn: info.exampleEn,
      clozeEn: info.exampleEn.replaceAll(RegExp(info.word, caseSensitive: false), '___'),
      clozeAnswer: info.word,
      collocationNote: info.nuanceNote,
      isActiveMastered: false,
      isBookmarked: false,
      stability: 1.0,
      difficulty: 4.5,
      reps: 0,
      lapses: 0,
      dueDate: DateTime.now(),
    ));
  }

  Future<List<SrsCard>> getAllCards() async {
    final rows = await _db!.query('cards', orderBy: 'due_date ASC');
    return rows.map((r) {
      return SrsCard(
        id: r['id'] as String,
        frontEn: r['front_en'] as String,
        backFa: r['back_fa'] as String,
        exampleEn: r['example_en'] as String,
        clozeEn: r['cloze_en'] as String,
        clozeAnswer: r['cloze_answer'] as String,
        collocationNote: r['collocation_note'] as String,
        isActiveMastered: (r['is_active_mastered'] as int) == 1,
        isBookmarked: (r['is_bookmarked'] as int) == 1,
        stability: (r['stability'] as num).toDouble(),
        difficulty: (r['difficulty'] as num).toDouble(),
        reps: r['reps'] as int,
        lapses: r['lapses'] as int,
        dueDate: DateTime.parse(r['due_date'] as String),
      );
    }).toList();
  }

  Future<List<SrsCard>> getDueCards({DateTime? now}) async {
    final all = await getAllCards();
    final cutoff = (now ?? DateTime.now()).add(const Duration(minutes: 1));
    return all.where((c) => !c.dueDate.isAfter(cutoff)).toList();
  }

  Future<void> upsertCard(SrsCard c) async {
    await _db!.insert(
      'cards',
      {
        'id': c.id,
        'front_en': c.frontEn,
        'back_fa': c.backFa,
        'example_en': c.exampleEn,
        'cloze_en': c.clozeEn,
        'cloze_answer': c.clozeAnswer,
        'collocation_note': c.collocationNote,
        'is_active_mastered': c.isActiveMastered ? 1 : 0,
        'is_bookmarked': c.isBookmarked ? 1 : 0,
        'stability': c.stability,
        'difficulty': c.difficulty,
        'reps': c.reps,
        'lapses': c.lapses,
        'due_date': c.dueDate.toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> logTodayActivity(int addMinutes) async {
    if (addMinutes <= 0) return;
    final now = DateTime.now();
    final key = formatDayKey(now);
    final coreDays = await getCoreWeekdays();
    final isCore = coreDays.contains(now.weekday) ? 1 : 0;

    final existing = await _db!.query('activity_logs', where: 'day_key = ?', whereArgs: [key]);
    final prevMin = existing.isNotEmpty ? (existing.first['minutes'] as int) : 0;

    await _db!.insert(
      'activity_logs',
      {'day_key': key, 'minutes': prevMin + addMinutes, 'is_core_day': isCore},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Map<String, int>> getActivityMap() async {
    final rows = await _db!.query('activity_logs');
    return {for (final r in rows) r['day_key'] as String: r['minutes'] as int};
  }

  Future<void> markLessonCompleted(String lessonId, int score) async {
    await _db!.insert(
      'lesson_progress',
      {
        'lesson_id': lessonId,
        'completed': 1,
        'exam_score': score,
        'completed_at': DateTime.now().toIso8601String(),
      },
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<Set<String>> getCompletedLessons() async {
    final rows = await _db!.query('lesson_progress', where: 'completed = 1');
    return rows.map((r) => r['lesson_id'] as String).toSet();
  }

  Future<void> logErrorAndAdapt(String category, String userInput, String correction) async {
    await _db!.insert('error_history', {
      'category': category,
      'user_input': userInput,
      'correction': correction,
      'created_at': DateTime.now().toIso8601String(),
    });

    final count = Sqflite.firstIntValue(
      await _db!.rawQuery('SELECT COUNT(*) FROM error_history WHERE category = ?', [category]),
    );
    if ((count ?? 0) >= 2 && correction.isNotEmpty) {
      final remId = 'rem_${category.hashCode}';
      await upsertCard(SrsCard(
        id: remId,
        frontEn: correction,
        backFa: 'تمرین جبرانی: $category',
        exampleEn: correction,
        clozeEn: correction,
        clozeAnswer: correction.split(' ').last,
        collocationNote: 'تزریق خودکار بر اساس خطای پرتکرار شما',
        isActiveMastered: false,
        isBookmarked: true,
        stability: 0.8,
        difficulty: 6.5,
        reps: 0,
        lapses: 1,
        dueDate: DateTime.now(),
      ));
    }
  }

  Future<List<Map<String, dynamic>>> getRecentErrors() async {
    return _db!.query('error_history', orderBy: 'id DESC', limit: 15);
  }

  Future<void> saveLessonNote(String lessonId, String text) async {
    await _db!.insert(
      'lesson_notes',
      {'lesson_id': lessonId, 'note_text': text, 'updated_at': DateTime.now().toIso8601String()},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String> getLessonNote(String lessonId) async {
    final rows = await _db!.query('lesson_notes', where: 'lesson_id = ?', whereArgs: [lessonId]);
    if (rows.isEmpty) return '';
    return rows.first['note_text'] as String? ?? '';
  }

  Future<String> exportBackupJson() async {
    final cards = await _db!.query('cards');
    final logs = await _db!.query('activity_logs');
    final lessons = await _db!.query('lesson_progress');
    return jsonEncode({'cards': cards, 'activity_logs': logs, 'lesson_progress': lessons});
  }

  Future<void> importBackupJson(String raw) async {
    final data = jsonDecode(raw) as Map<String, dynamic>;
    final batch = _db!.batch();
    for (final c in (data['cards'] as List? ?? [])) {
      batch.insert('cards', Map<String, dynamic>.from(c), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final l in (data['activity_logs'] as List? ?? [])) {
      batch.insert('activity_logs', Map<String, dynamic>.from(l), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    for (final p in (data['lesson_progress'] as List? ?? [])) {
      batch.insert('lesson_progress', Map<String, dynamic>.from(p), conflictAlgorithm: ConflictAlgorithm.replace);
    }
    await batch.commit(noResult: true);
  }
}
