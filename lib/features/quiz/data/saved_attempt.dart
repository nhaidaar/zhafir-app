import 'package:flutter/foundation.dart' show listEquals;

import '../domain/quiz.dart';
import '../domain/quiz_attempt.dart';
import 'quiz_catalog.dart';

Map<String, dynamic> saveQuiz(Quiz quiz) => {
  'seconds': quiz.seconds,
  'count': quiz.count,
  'passPercent': quiz.passPercent,
  'hints': quiz.hints,
  'shuffle': quiz.shuffle,
  'shuffleChoices': quiz.shuffleChoices,
  'questions': [for (final question in quiz.questions) _question(question)],
};

// Preserve the drawn questions even if a later catalog changes the bank.
Map<String, dynamic> saveAttempt(QuizAttempt attempt) => {
  'seconds': attempt.quiz.seconds,
  'passPercent': attempt.quiz.passPercent,
  'hints': attempt.quiz.hints,
  'questions': [
    for (final item in attempt.items)
      {..._question(item.question), 'choices': item.choices},
  ],
  'answers': [
    for (final answer in attempt.answers)
      {
        'input': answer.input,
        'hint': answer.usedHint,
        'onTime': answer.onTime,
        'elapsedMs': ?answer.elapsedMs,
      },
  ],
  'roundStart': attempt.roundStart,
};

Map<String, dynamic> _question(Question q) {
  return {
    'id': q.id,
    'prompt': q.prompt,
    'hint': q.hint,
    'explanation': q.explanation,
    'type': q.type.name.replaceAllMapped(
      RegExp('[A-Z]'),
      (m) => '_${m[0]!.toLowerCase()}',
    ),
    'mode': q.mode.name,
    'answers': q.answers,
    'options': q.options,
    'images': q.images,
    'stems': q.stems,
    if (q.type == ActivityType.counting) 'items': q.options.length,
  };
}

QuizAttempt loadAttempt(Map<String, dynamic> data) {
  final quiz = parseQuiz(data);
  final items = <DrawnQuestion>[];
  for (final (i, q) in quiz.questions.indexed) {
    final choices = List<String>.from(data['questions'][i]['choices']);
    if (!listEquals([...choices]..sort(), [...q.options]..sort())) {
      throw const FormatException('Invalid choices');
    }
    items.add((question: q, choices: choices));
  }
  var attempt = QuizAttempt.fromDraw(quiz, items);
  // Reuse grading and correction rules instead of trusting saved verdicts.
  for (final answer in data['answers'] as List) {
    if (attempt.pending.isEmpty) attempt = attempt.retry();
    final next = attempt.submit(
      List<String>.from(answer['input']),
      usedHint: answer['hint'],
      onTime: answer['onTime'],
      elapsedMs: answer['elapsedMs'],
    );
    if (next == attempt) throw const FormatException('Invalid submission');
    attempt = next;
  }
  if (data['roundStart'] != attempt.roundStart) attempt = attempt.retry();
  if (data['roundStart'] != attempt.roundStart) {
    throw const FormatException('Invalid round');
  }
  return attempt;
}
