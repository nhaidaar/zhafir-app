import 'dart:convert';

import 'package:flutter/services.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';

Future<Map<String, Quiz>> loadQuizCatalog(AssetBundle bundle) async {
  final data = jsonDecode(await bundle.loadString('assets/data/quizzes.json'));
  if (data is! Map<String, dynamic>) {
    throw const FormatException('Invalid catalog');
  }
  return data.map((id, bank) {
    if (bank is! Map<String, dynamic>) {
      throw FormatException('Invalid quiz $id');
    }
    return MapEntry(id, parseQuiz(bank));
  });
}

Quiz parseQuiz(Map<String, dynamic> bank) {
  try {
    final questions = [
      for (final row in bank['questions'] as List) _question(row),
    ];
    final quiz = Quiz(
      questions: List.unmodifiable(questions),
      count: bank['count'] ?? questions.length,
      seconds: bank['seconds'],
      passPercent: bank['passPercent'] ?? 100,
      hints: bank['hints'],
      shuffle: bank['shuffle'] ?? true,
      shuffleChoices: bank['shuffleChoices'] ?? true,
    );
    if (quiz.count < 1 ||
        quiz.count > questions.length ||
        (quiz.seconds ?? 1) < 1 ||
        quiz.passPercent < 0 ||
        quiz.passPercent > 100 ||
        questions.map((q) => q.id).toSet().length != questions.length) {
      throw const FormatException('Invalid quiz settings or duplicate IDs');
    }
    return quiz;
  } on TypeError {
    throw const FormatException('Invalid quiz fields');
  } on ArgumentError {
    throw const FormatException('Invalid quiz option');
  }
}

Question _question(Map<String, dynamic> row) {
  final type = switch (row['type']) {
    'single_choice' => ActivityType.singleChoice,
    'true_false' => ActivityType.trueFalse,
    'multiple_choice' => ActivityType.multipleChoice,
    'image_choice' => ActivityType.imageChoice,
    'matching' => ActivityType.matching,
    'ordering' => ActivityType.ordering,
    'counting' => ActivityType.counting,
    'fill_blank' => ActivityType.fillBlank,
    _ => throw const FormatException('Unknown activity type'),
  };
  final answers = List<String>.unmodifiable(row['answers']);
  final images = Map<String, String>.from(row['images'] ?? {});
  final mode = BlankMode.values.byName(row['mode'] ?? 'text');
  final stems = List<String>.unmodifiable(row['stems'] ?? []);
  final int items = row['items'] ?? 0;
  if (answers.isEmpty ||
      items < 0 ||
      items > 30 ||
      images.values.any(
        (art) => !RegExp(r'^(subjects|objects)/[a-z0-9-]+$').hasMatch(art),
      )) {
    throw const FormatException('Invalid answers or illustration');
  }
  final options = switch (type) {
    ActivityType.trueFalse => ['Benar', 'Salah'],
    ActivityType.imageChoice => images.keys.toList(),
    ActivityType.counting => List.generate(items, (i) => '${i + 1}'),
    ActivityType.matching || ActivityType.ordering => answers,
    ActivityType.fillBlank when mode == BlankMode.tiles => answers.first.split(
      '',
    ),
    _ => List<String>.from(row['options'] ?? []),
  };
  final question = Question(
    id: row['id'],
    type: type,
    prompt: row['prompt'],
    explanation: row['explanation'],
    hint: row['hint'],
    answers: answers,
    images: Map.unmodifiable(images),
    mode: mode,
    options: List.unmodifiable(options),
    stems: stems,
  );
  final valid = switch (type) {
    ActivityType.fillBlank => switch (mode) {
      BlankMode.tiles =>
        answers.length == 1 &&
            options.toSet().length > 1 &&
            !answers.single.contains(' '),
      BlankMode.bank => options.length >= 2 && answers.every(options.contains),
      BlankMode.text => true,
      BlankMode.number ||
      BlankMode.decimal => answers.every((a) => mode.normalize(a) != null),
    },
    ActivityType.matching =>
      stems.length == answers.length &&
          stems.toSet().length == stems.length &&
          stems.length >= 2,
    ActivityType.ordering => answers.length >= 2,
    ActivityType.counting =>
      images.containsKey('item') &&
          answers.length == 1 &&
          options.contains(answers.first),
    _ =>
      options.length >= 2 &&
          answers.every(options.contains) &&
          (type == ActivityType.multipleChoice || answers.length == 1),
  };
  if (!valid ||
      (type != ActivityType.fillBlank && mode != BlankMode.text) ||
      answers.toSet().length != answers.length ||
      (mode != BlankMode.tiles && options.toSet().length != options.length) ||
      [
        question.id,
        question.prompt,
        question.explanation,
        question.hint,
        ...options,
        ...answers,
        ...stems,
      ].any((value) => value.trim().isEmpty)) {
    throw FormatException('Invalid question ${question.id}');
  }
  return question;
}
