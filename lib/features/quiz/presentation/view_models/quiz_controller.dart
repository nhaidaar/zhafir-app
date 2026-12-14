import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:zhafir/shared/models/study_path.dart';

import '../../domain/quiz.dart';
import '../../domain/quiz_attempt.dart';
import 'quiz_state.dart';

part 'quiz_controller.g.dart';

@Riverpod(keepAlive: true)
class QuizController extends _$QuizController {
  @override
  QuizState? build(LevelKey key) => null;

  void start(Quiz quiz) {
    state ??= QuizState(QuizAttempt.start(quiz));
  }

  void pause() => state = state!.copyWith(paused: true);
  void resume() => state = state!.copyWith(paused: false);
  void hint() => state = state!.copyWith(phase: QuizPhase.hint, usedHint: true);
  void closeHint() => state = state!.copyWith(phase: QuizPhase.question);

  void change(List<String> value) {
    final current = state!;
    if (current.paused || current.phase != QuizPhase.question) return;
    state = current.copyWith(draft: List.unmodifiable(value));
  }

  void submit() {
    final current = state!;
    if (current.paused || current.phase != QuizPhase.question) return;
    final attempt = current.attempt.submit(
      current.draft,
      usedHint: current.usedHint,
    );
    if (attempt == current.attempt) return;
    state = QuizState(attempt, phase: QuizPhase.feedback);
  }

  void next() {
    final attempt = state!.attempt;
    state = QuizState(
      attempt,
      phase: attempt.pending.isEmpty ? QuizPhase.review : QuizPhase.question,
    );
  }
}
