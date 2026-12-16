import 'dart:math';

import 'package:zhafir/shared/models/study_path.dart';

import 'quiz.dart';

typedef Submission = ({
  int index,
  List<String> input,
  Judgement verdict,
  bool usedHint,
  bool onTime,
  int? elapsedMs,
});

typedef QuizResult = ({
  QuizAttempt attempt,
  int stars,
  int bestStars,
  int earned,
  int bestXp,
});

class QuizAttempt {
  QuizAttempt.start(Quiz quiz) : this.fromDraw(quiz, quiz.draw(Random()));

  QuizAttempt.fromDraw(this.quiz, this.items)
    : roundStart = 0,
      pending = List.generate(quiz.count, (index) => index),
      answers = const [];

  const QuizAttempt._(
    this.quiz,
    this.items,
    this.pending,
    this.answers,
    this.roundStart,
  );

  final int roundStart;

  final Quiz quiz;
  final List<DrawnQuestion> items;
  final List<int> pending;
  final List<Submission> answers;

  int get firstCorrect => answers
      .take(items.length)
      .where((answer) => answer.onTime && answer.verdict == Judgement.correct)
      .length;

  int timedXp(int maximum) => maximum * firstCorrect ~/ items.length;

  int additionalXp(int maximum, int previousXp) {
    final xp = quiz.seconds == null ? maximum : timedXp(maximum);
    return max(0, xp - previousXp);
  }

  Map<int, Submission> get latest => {
    for (final answer in answers) answer.index: answer,
  };

  List<int> get mistakes => [
    for (final entry in latest.entries)
      if (entry.value.verdict != Judgement.correct) entry.key,
  ];

  bool get passed =>
      answers.length >= items.length &&
      (items.length - mistakes.length) * 100 >= quiz.passPercent * items.length;

  QuizAttempt retry() {
    if (passed || pending.isNotEmpty) {
      throw StateError('Round is not ready for corrections');
    }
    return QuizAttempt._(quiz, items, mistakes, answers, answers.length);
  }

  QuizResult finish(int maximum, {QuizResult? previous, LevelScore? synced}) {
    if (!passed) throw StateError('Quiz incomplete');
    final accuracy = firstCorrect * 100 ~/ items.length;
    final stars = accuracy >= 90
        ? 3
        : accuracy >= 70
        ? 2
        : 1;
    final best = max(previous?.bestXp ?? 0, synced?.xp ?? 0);
    final earned = additionalXp(maximum, best);
    return (
      attempt: this,
      stars: stars,
      bestStars: max(max(previous?.bestStars ?? 0, synced?.stars ?? 0), stars),
      earned: earned,
      bestXp: best + earned,
    );
  }

  QuizAttempt submit(
    List<String> input, {
    required bool usedHint,
    required bool onTime,
    int? elapsedMs,
  }) {
    if (pending.isEmpty) return this;
    final index = pending.first;
    final q = items[index].question;
    if (!q.canSubmit(input)) return this;
    final seconds = quiz.seconds;
    if (seconds != null) {
      // Batch 6 kept only which side of the deadline each answer fell on.
      final deadline = seconds * 1000;
      elapsedMs = max(
        answers.lastOrNull?.elapsedMs ?? 0,
        elapsedMs ?? (onTime ? deadline - 1 : deadline),
      );
    }
    final next = QuizAttempt._(quiz, items, pending.sublist(1), [
      ...answers,
      (
        index: index,
        input: List<String>.unmodifiable(input),
        verdict: q.evaluate(input),
        usedHint: usedHint,
        onTime: onTime,
        elapsedMs: elapsedMs,
      ),
    ], roundStart);
    if (next.pending.isNotEmpty && next.passed) {
      return QuizAttempt._(quiz, items, const [], next.answers, roundStart);
    }
    return next;
  }
}
