import 'package:zhafir/shared/models/study_path.dart';

import '../../domain/quiz.dart';
import '../../domain/quiz_attempt.dart';

enum QuizPhase { question, hint, feedback, review, timeout }

class QuizState {
  const QuizState(
    this.attempt, {
    this.phase = QuizPhase.question,
    this.draft = const [],
    this.usedHint = false,
    this.paused = false,
    this.secondsLeft = 0,
  });

  final QuizAttempt attempt;
  final QuizPhase phase;
  final List<String> draft;
  final bool usedHint, paused;
  final int secondsLeft;
  bool get timedRound =>
      attempt.quiz.seconds != null &&
      attempt.answers.length < attempt.items.length;
  String get time =>
      '${(secondsLeft ~/ 60).toString().padLeft(2, '0')}:${(secondsLeft % 60).toString().padLeft(2, '0')}';

  int get answered => attempt.answers.length - attempt.roundStart;
  int get position => phase == QuizPhase.feedback ? answered : answered + 1;
  int get total => answered + attempt.pending.length;
  String get progress => 'Soal $position dari $total';

  int get index => phase == QuizPhase.feedback || phase == QuizPhase.review
      ? attempt.answers.last.index
      : attempt.pending.first;
  DrawnQuestion get item => attempt.items[index];

  QuizState copyWith({
    QuizPhase? phase,
    List<String>? draft,
    bool? usedHint,
    bool? paused,
    int? secondsLeft,
  }) => QuizState(
    attempt,
    phase: phase ?? this.phase,
    draft: draft ?? this.draft,
    usedHint: usedHint ?? this.usedHint,
    paused: paused ?? this.paused,
    secondsLeft: secondsLeft ?? this.secondsLeft,
  );
}

typedef QuizHistory = Map<LevelKey, List<QuizResult>>;

extension QuizProgress on QuizHistory {
  int xpFor(Object child) => entries
      .where((e) => e.key.child == child)
      .fold(0, (sum, e) => sum + e.value.last.bestXp);

  ({int completed, int earned}) pathProgress(Adventure game) {
    var completed = 0, earned = 0;
    for (int i = 1; i <= game.path.levels.length; i++) {
      final result = this[levelKey(game, i)]?.lastOrNull;
      if (result == null) break;
      completed++;
      earned += result.bestXp;
    }
    return (completed: completed, earned: earned);
  }
}
