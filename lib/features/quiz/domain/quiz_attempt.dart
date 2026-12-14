import 'dart:math';

import 'quiz.dart';

typedef Submission = ({
  int index,
  List<String> input,
  Judgement verdict,
  bool usedHint,
  bool onTime,
});

class QuizAttempt {
  QuizAttempt.start(this.quiz)
    : items = quiz.draw(Random()),
      pending = List.generate(quiz.count, (index) => index),
      answers = const [];

  const QuizAttempt._(this.quiz, this.items, this.pending, this.answers);

  final Quiz quiz;
  final List<DrawnQuestion> items;
  final List<int> pending;
  final List<Submission> answers;

  int get firstCorrect => answers
      .take(items.length)
      .where((answer) => answer.onTime && answer.verdict == Judgement.correct)
      .length;

  int timedXp(int maximum) => maximum * firstCorrect ~/ items.length;

  QuizAttempt submit(
    List<String> input, {
    required bool usedHint,
    required bool onTime,
  }) {
    final index = pending.first;
    final q = items[index].question;
    if (!q.canSubmit(input)) return this;
    return QuizAttempt._(quiz, items, pending.sublist(1), [
      ...answers,
      (
        index: index,
        input: List<String>.unmodifiable(input),
        verdict: q.evaluate(input),
        usedHint: usedHint,
        onTime: onTime,
      ),
    ]);
  }
}
