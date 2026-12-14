import 'package:zhafir/shared/models/study_path.dart';

import 'quiz_attempt.dart';

typedef CompletedQuiz = ({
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
      if (entry.key == key) entry.result,
  ];

  QuizHistory forChild(Object child) => [
    for (final entry in this)
      if (entry.key.child == child) entry,
  ];

  int xpFor(Object child) => fold(
    0,
    (sum, entry) => entry.key.child == child ? sum + entry.result.earned : sum,
  );

  ({int completed, int earned}) pathProgress(Adventure game) {
    final best = {for (final entry in this) entry.key: entry.result.bestXp};
    var completed = 0, earned = 0;
    for (int i = 1; i <= game.path.levels.length; i++) {
      final xp = best[levelKey(game, i)];
      if (xp == null) break;
      completed++;
      earned += xp;
    }
    return (completed: completed, earned: earned);
  }
}
