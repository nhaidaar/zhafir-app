import 'dart:math';

enum ActivityType {
  singleChoice,
  trueFalse,
  multipleChoice,
  imageChoice,
  matching,
  ordering,
  counting,
  fillBlank,
}

enum BlankMode {
  text,
  number,
  decimal,
  bank,
  tiles;

  Object? normalize(String raw) {
    final value = raw.trim().toLowerCase();
    if (this == number) return int.tryParse(value, radix: 10);
    if (this == decimal) {
      if (!RegExp(r'^-?[0-9]+([.,][0-9]+)?$').hasMatch(value)) return null;
      final n = double.tryParse(value.replaceAll(',', '.'));
      return n != null && n.isFinite ? n : null;
    }
    return value;
  }
}

enum Judgement { correct, partial, incorrect }

class Question {
  static const maxAnswerLength = 128;

  const Question({
    required this.id,
    required this.type,
    required this.prompt,
    required this.explanation,
    required this.hint,
    required this.answers,
    this.options = const [],
    this.images = const {},
    this.stems = const [],
    this.mode = BlankMode.text,
  });

  final String id, prompt, explanation, hint;
  final ActivityType type;
  final BlankMode mode;
  final List<String> options, answers, stems;
  final Map<String, String> images;

  bool get isSequence =>
      type == ActivityType.ordering ||
      type == ActivityType.matching ||
      mode == BlankMode.tiles;

  String describe(List<String> input) => switch (type) {
    ActivityType.counting => input.length.toString(),
    ActivityType.matching => [
      for (final (index, label) in input.indexed) '${stems[index]} → $label',
    ].join('\n'),
    ActivityType.ordering => input.join(' → '),
    ActivityType.fillBlank => input.join(),
    _ => input.join(', '),
  };

  bool canSubmit(List<String> input) {
    if (input.isEmpty) return false;
    if (type == ActivityType.fillBlank) {
      if (mode == BlankMode.tiles) {
        final available = [...options];
        return input.length == options.length && input.every(available.remove);
      }
      if (mode == BlankMode.bank) {
        return input.length == 1 && options.contains(input.single);
      }
      return input.length == 1 &&
          input.single.trim().isNotEmpty &&
          mode.normalize(input.single) != null;
    }
    if (input.toSet().length != input.length ||
        !input.every(options.contains)) {
      return false;
    }
    return switch (type) {
      ActivityType.ordering ||
      ActivityType.matching => input.length == answers.length,
      ActivityType.multipleChoice || ActivityType.counting => true,
      _ => input.length == 1,
    };
  }

  Judgement evaluate(List<String> input) {
    if (!canSubmit(input)) return Judgement.incorrect;
    if (type == ActivityType.fillBlank) {
      final value = mode.normalize(input.join());
      return answers.map(mode.normalize).contains(value)
          ? Judgement.correct
          : Judgement.incorrect;
    }
    if (type == ActivityType.counting) {
      return input.length.toString() == answers.single
          ? Judgement.correct
          : Judgement.incorrect;
    }
    final matches = type == ActivityType.multipleChoice
        ? input.where(answers.contains).length
        : [
            for (final (index, value) in input.indexed)
              if (value == answers[index]) value,
          ].length;
    if (matches == answers.length && matches == input.length) {
      return Judgement.correct;
    }
    return matches > 0 ? Judgement.partial : Judgement.incorrect;
  }
}

typedef DrawnQuestion = ({Question question, List<String> choices});

class Quiz {
  const Quiz({
    required this.questions,
    required this.count,
    this.seconds,
    this.passPercent = 100,
    this.shuffle = true,
    this.shuffleChoices = true,
    bool? hints,
  }) : hints = hints ?? seconds == null;

  final List<Question> questions;
  final int count;
  final int? seconds;
  // 100 requires mastery, 0 only requires completing the round.
  final int passPercent;
  final bool shuffle, shuffleChoices, hints;

  List<DrawnQuestion> draw(Random random) {
    final pool = [...questions];
    if (shuffle) pool.shuffle(random);
    return pool
        .take(count)
        .map((question) {
          final choices = [...question.options];
          if (shuffleChoices && question.type != ActivityType.counting) {
            choices.shuffle(random);
          }
          // A sequence must start unsolved, even if the shuffle drew the answer.
          if (question.isSequence &&
              question.evaluate(choices) == Judgement.correct) {
            choices.add(choices.removeAt(0));
          }
          return (
            question: question,
            choices: List<String>.unmodifiable(choices),
          );
        })
        .toList(growable: false);
  }
}
