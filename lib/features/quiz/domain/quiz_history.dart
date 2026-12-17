import 'dart:math';

import 'package:zhafir/shared/models/study_path.dart';

import 'quiz_attempt.dart';

typedef QuizReceipt = ({int earnedXp, int levelXp});

typedef QuizSummary = ({
  String? attemptId,
  LevelKey key,
  int revision,
  String subject,
  int level,
  String title,
  int firstCorrect,
  int total,
  int stars,
  int earnedXp,
});

String newAttemptId() {
  final random = Random.secure();
  return List.generate(
    16,
    (_) => random.nextInt(256).toRadixString(16).padLeft(2, '0'),
  ).join();
}

int quizDay(DateTime time) =>
    time.toUtc().add(const Duration(hours: 7)).millisecondsSinceEpoch ~/
    Duration.millisecondsPerDay;

typedef CompletedQuiz = ({
  int? completedDay,
  String? pendingId,
  String? receiptId,
  bool localOnly,
  LevelKey key,
  StudyPath path,
  int level,
  int attemptNumber,
  QuizResult result,
});

typedef QuizHistory = List<CompletedQuiz>;

typedef QuizHistoryRow = ({CompletedQuiz? local, QuizSummary score});

QuizHistoryRow _localRow(CompletedQuiz entry) {
  final path = entry.path;
  final result = entry.result;
  return (
    local: entry,
    score: (
      attemptId: entry.receiptId ?? entry.pendingId,
      key: entry.key,
      revision: path.revision,
      subject: [path.subject, ?path.topic?.name].join(' · '),
      level: entry.level,
      title: path.levels[entry.level - 1].title,
      firstCorrect: result.attempt.firstCorrect,
      total: result.attempt.items.length,
      stars: result.stars,
      earnedXp: result.earned,
    ),
  );
}

extension QuizProgress on QuizHistory {
  List<QuizHistoryRow> withSummaries(List<QuizSummary> summaries) {
    if (summaries.isEmpty) {
      return [for (final entry in reversed) _localRow(entry)];
    }
    final byId = <(LevelKey, int, String), int>{};
    final legacy = <(LevelKey, int, int, int, int), List<int>>{};
    for (final (i, entry) in indexed) {
      final revision = entry.path.revision;
      if (entry.localOnly || revision == 0) continue;
      final id = entry.receiptId ?? entry.pendingId;
      if (id != null) {
        byId[(entry.key, revision, id)] = i;
      } else {
        // Older saves discarded confirmed IDs. Match at most one review per receipt.
        final attempt = entry.result.attempt;
        final key = (
          entry.key,
          revision,
          attempt.firstCorrect,
          attempt.items.length,
          entry.result.stars,
        );
        (legacy[key] ??= []).add(i);
      }
    }
    final matched = <int>{};
    final rows = <QuizHistoryRow>[];
    for (final summary in summaries) {
      var index = byId[(summary.key, summary.revision, summary.attemptId)];
      if (index == null) {
        final candidates =
            legacy[(
              summary.key,
              summary.revision,
              summary.firstCorrect,
              summary.total,
              summary.stars,
            )];
        if (candidates != null && candidates.isNotEmpty) {
          index = candidates.removeLast();
        }
      }
      if (index != null) matched.add(index);
      rows.add((local: index == null ? null : this[index], score: summary));
    }
    return [
      for (var i = length - 1; i >= 0; i--)
        if (!matched.contains(i)) _localRow(this[i]),
      ...rows,
    ];
  }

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
