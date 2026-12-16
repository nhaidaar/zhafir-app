import 'dart:math';

import 'package:zhafir/shared/models/study_path.dart';

import 'quiz_attempt.dart';

typedef QuizReceipt = ({int earnedXp, int levelXp});

String newAttemptId() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

typedef CompletedQuiz = ({
  String? pendingId,
  bool localOnly,
  LevelKey key,
  StudyPath path,
  int level,
  int attemptNumber,
  QuizResult result,
});

typedef QuizHistory = List<CompletedQuiz>;

extension QuizProgress on QuizHistory {
  List<QuizResult> forLevel(LevelKey key) => [
    for (final entry in this)
      if (entry.key == key && !entry.localOnly) entry.result,
  ];

  QuizHistory forChild(Object child) => [
    for (final entry in this)
      if (entry.key.child == child) entry,
  ];

  int xpFor(Object child) => bestScores().xpFor(child);

  LevelScores bestScores([LevelScores synced = const {}]) {
    final scores = {...synced};
    for (final entry in this) {
      if (entry.localOnly) continue;
      final prior = scores[entry.key];
      scores[entry.key] = (
        xp: max(prior?.xp ?? 0, entry.result.bestXp),
        stars: max(prior?.stars ?? 0, entry.result.bestStars),
      );
    }
    return scores;
  }
}

extension LevelProgress on LevelScores {
  int xpFor(Object child) => entries.fold(
    0,
    (sum, entry) => entry.key.child == child ? sum + entry.value.xp : sum,
  );

  ({int completed, int earned}) pathProgress(Adventure game) {
    var completed = 0, earned = 0;
    for (int i = 1; i <= game.path.levels.length; i++) {
      final result = this[levelKey(game, i)];
      if (result == null) break;
      completed++;
      earned += result.xp;
    }
    return (completed: completed, earned: earned);
  }
}
