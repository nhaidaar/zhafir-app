import 'package:zhafir/features/quiz/domain/quiz_attempt.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/shared/models/study_path.dart';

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
  Achievements(
    QuizHistory history, {
    required Object child,
    required LevelScores synced,
    required List<StudyPath> paths,
  }) {
    final scores = <LevelKey, int>{};
    final completed = <(int, String), int>{};
    var total = 0;
    void record(
      LevelKey key,
      int xp,
      int stars,
      StudyPath? path, [
      QuizAttempt? attempt,
    ]) {
      final map = (key.grade, key.path);
      final previous = scores[key];
      if (previous == null) completed[map] = (completed[map] ?? 0) + 1;
      if (previous == null || xp > previous) {
        total += xp - (previous ?? 0);
        scores[key] = xp;
      }
      void unlock(Achievement badge) =>
          _earned.putIfAbsent(badge, () => attempt);
      unlock(Achievement.firstLevel);
      if (stars == 3) unlock(Achievement.threeStars);
      if (path != null && completed[map] == path.levels.length) {
        unlock(Achievement.firstMap);
      }
      for (final badge in _milestones) {
        if (total >= badge.target!) unlock(badge);
      }
    }

    // Imported badges have no local attempt and should never celebrate again.
    for (final MapEntry(:key, :value) in synced.entries) {
      if (key.child != child) continue;
      final path = paths
          .where((p) => p.id == key.path && p.grades.contains(key.grade))
          .firstOrNull;
      record(key, value.xp, value.stars, path);
    }
    for (final entry in history.forChild(child)) {
      if (entry.localOnly) continue;
      final result = entry.result;
      record(
        entry.key,
        result.bestXp,
        result.stars,
        entry.path,
        result.attempt,
      );
    }
    xp = total;
  }

  static final _milestones = Achievement.values.where(
    (badge) => badge.target != null,
  );
  final _earned = <Achievement, QuizAttempt?>{};
  late final int xp;
  int get count => _earned.length;
  bool has(Achievement badge) => _earned.containsKey(badge);
  int earnedOn(QuizAttempt attempt) =>
      _earned.values.where((a) => a == attempt).length;
  int? get nextTarget =>
      _milestones.where((badge) => !has(badge)).firstOrNull?.target;
}
