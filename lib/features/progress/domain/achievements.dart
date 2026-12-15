import 'package:zhafir/features/quiz/domain/quiz_attempt.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';

enum Achievement {
  firstLevel,
  threeStars,
  firstMap,
  xp50(50),
  xp100(100),
  xp150(150);

  const Achievement([this.target]);
  final int? target;
}

class Achievements {
  Achievements(QuizHistory history) {
    final completed = <(int, String), int>{};
    var total = 0;
    for (final entry in history) {
      final key = (entry.key.grade, entry.key.path);
      if (entry.attemptNumber == 1) {
        completed[key] = (completed[key] ?? 0) + 1;
      }
      total += entry.result.earned;
      void unlock(Achievement badge) {
        _earned[badge] ??= entry.result.attempt;
      }

      unlock(Achievement.firstLevel);
      if (entry.result.stars == 3) unlock(Achievement.threeStars);
      if (completed[key] == entry.path.levels.length) {
        unlock(Achievement.firstMap);
      }
      for (final badge in _milestones) {
        if (total >= badge.target!) unlock(badge);
      }
    }
    xp = total;
  }

  static final _milestones = Achievement.values.where(
    (badge) => badge.target != null,
  );
  final _earned = <Achievement, QuizAttempt>{};
  late final int xp;
  int get count => _earned.length;
  bool has(Achievement badge) => _earned.containsKey(badge);
  int earnedOn(QuizAttempt attempt) =>
      _earned.values.where((a) => a == attempt).length;
  int? get nextTarget =>
      _milestones.where((badge) => !has(badge)).firstOrNull?.target;
}
