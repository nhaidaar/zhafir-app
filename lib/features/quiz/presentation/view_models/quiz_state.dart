import '../../domain/quiz.dart';
import '../../domain/quiz_attempt.dart';

enum QuizPhase { question, hint, feedback, review }

class QuizState {
  const QuizState(
    this.attempt, {
    this.phase = QuizPhase.question,
    this.draft = const [],
    this.usedHint = false,
    this.paused = false,
  });

  final QuizAttempt attempt;
  final QuizPhase phase;
  final List<String> draft;
  final bool usedHint, paused;

  int get index => phase == QuizPhase.feedback || phase == QuizPhase.review
      ? attempt.answers.last.index
      : attempt.pending.first;
  DrawnQuestion get item => attempt.items[index];

  QuizState copyWith({
    QuizPhase? phase,
    List<String>? draft,
    bool? usedHint,
    bool? paused,
  }) => QuizState(
    attempt,
    phase: phase ?? this.phase,
    draft: draft ?? this.draft,
    usedHint: usedHint ?? this.usedHint,
    paused: paused ?? this.paused,
  );
}
