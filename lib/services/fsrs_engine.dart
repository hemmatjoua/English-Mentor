import 'dart:math';
import '../models/lesson_models.dart';

enum FsrsRating { again, hard, good, easy }

class FsrsEngine {
  static const double requestRetention = 0.9;

  static SrsCard schedule(SrsCard card, FsrsRating rating, {DateTime? now}) {
    final current = now ?? DateTime.now();
    double d = card.difficulty;
    double s = card.stability;
    int reps = card.reps;
    int lapses = card.lapses;

    if (reps == 0) {
      d = _initDifficulty(rating);
      s = _initStability(rating);
      reps = 1;
      if (rating == FsrsRating.again) lapses += 1;
    } else {
      final grade = _ratingValue(rating);
      d = (d - 0.8 * (grade - 3)).clamp(1.0, 10.0);

      if (rating == FsrsRating.again) {
        lapses += 1;
        s = max(0.5, s * 0.35);
      } else {
        final factor = switch (rating) {
          FsrsRating.hard => 1.2,
          FsrsRating.good => 2.1,
          FsrsRating.easy => 2.8,
          FsrsRating.again => 0.35,
        };
        final difficultyMod = (11.0 - d) / 10.0;
        s = max(1.0, s * (1 + (factor - 1) * difficultyMod));
        reps += 1;
      }
    }

    final intervalDays = max(
      rating == FsrsRating.again ? 0 : 1,
      (s * (log(requestRetention) / log(0.9))).round(),
    );

    final nextDue = rating == FsrsRating.again
        ? current.add(const Duration(minutes: 10))
        : current.add(Duration(days: intervalDays));

    return card.copyWith(
      stability: s,
      difficulty: d,
      reps: reps,
      lapses: lapses,
      dueDate: nextDue,
    );
  }

  static String previewInterval(SrsCard card, FsrsRating rating) {
    if (rating == FsrsRating.again) return '۱۰ دقیقه';
    final simulated = schedule(card, rating);
    final days = simulated.dueDate.difference(DateTime.now()).inDays.clamp(1, 365);
    return '$days روز';
  }

  static double _initDifficulty(FsrsRating r) => switch (r) {
        FsrsRating.again => 7.2,
        FsrsRating.hard => 6.0,
        FsrsRating.good => 4.8,
        FsrsRating.easy => 3.2,
      };

  static double _initStability(FsrsRating r) => switch (r) {
        FsrsRating.again => 0.4,
        FsrsRating.hard => 1.2,
        FsrsRating.good => 3.0,
        FsrsRating.easy => 5.5,
      };

  static int _ratingValue(FsrsRating r) => switch (r) {
        FsrsRating.again => 1,
        FsrsRating.hard => 2,
        FsrsRating.good => 3,
        FsrsRating.easy => 4,
      };
}
