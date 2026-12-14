import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/quiz/data/quiz_catalog.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Map<String, Quiz> banks;
  setUpAll(() async => banks = await loadQuizCatalog(rootBundle));
  Question item(String level, String id) =>
      banks[level]!.questions.singleWhere((q) => q.id == id);

  test('the draw pins its order and the correct answers survive shuffling', () {
    final quiz = banks['b-mtk-1']!;
    final draw = quiz.draw(Random(8));
    final first = draw.first.choices.toList();
    final seen = {
      for (var i = 0; i < 20; i++)
        for (final q in quiz.draw(Random(i))) q.question.id,
    };
    expect(seen, {'four', 'equal', 'five', 'baskets'});
    expect(draw.first.choices, first);
    final choices = item('b-mtk-1', 'equal');
    expect(choices.evaluate(['2 + 2 + 2', '3 × 2']), Judgement.correct);
    expect(choices.evaluate(['3 × 2']), Judgement.partial);
    expect(choices.evaluate(['3 × 2', '2 × 2']), Judgement.partial);
    expect(choices.evaluate(['3 × 2', '3 × 2']), Judgement.incorrect);
    expect(choices.evaluate(['2 × 2']), Judgement.incorrect);
    final matching = item('b-mtk-1', 'baskets');
    expect(
      matching.evaluate(['4 jeruk', '8 jeruk', '6 jeruk']),
      Judgement.partial,
    );
    expect(
      matching.evaluate(['4 jeruk', '6 jeruk', '8 jeruk']),
      Judgement.correct,
    );
    final sequence = item('4-mtk-3', 'sequence');
    expect(sequence.evaluate(['9', '7', '5', '3']), Judgement.incorrect);
    expect(sequence.evaluate(['3', '5', '7', '9']), Judgement.correct);
    final count = item('a-mtk-1', 'four');
    expect(count.evaluate(['1', '3', '4', '6']), Judgement.correct);
    expect(count.evaluate(['1', '1', '1', '1']), Judgement.incorrect);
  });

  test('puzzles start unsolved and only accept available items', () {
    for (final bank in banks.values) {
      for (var i = 0; i < 20; i++) {
        for (final draw in bank.draw(Random(i))) {
          final q = draw.question;
          if (q.type == ActivityType.matching ||
              q.type == ActivityType.ordering ||
              q.mode == BlankMode.tiles) {
            expect(
              q.evaluate(draw.choices),
              isNot(Judgement.correct),
              reason: q.id,
            );
          }
        }
      }
    }
    expect(item('a-bhs-1', 'name').canSubmit(['K', 'I', 'K', 'K']), isFalse);
    expect(item('a-bhs-2', 'tree').canSubmit(['none']), isFalse);
  });

  test('blanks accept Indonesian decimals, case and alternative spellings', () {
    final decimal = item('c-mtk-1', 'decimal');
    for (final value in ['0.25', ' 0,25 ', '0,250']) {
      expect(decimal.evaluate([value]), Judgement.correct);
    }
    for (final value in [
      '25',
      '0,2,5',
      '1/4',
      'NaN',
      'Infinity',
      '25e-2',
      '',
    ]) {
      expect(decimal.evaluate([value]), Judgement.incorrect);
    }
    final spin = item('c-alam-1', 'spin');
    expect(spin.evaluate([' ROTASI bumi ']), Judgement.correct);
    expect(spin.evaluate(['Rotasi']), Judgement.correct);
    expect(spin.evaluate(['revolusi']), Judgement.incorrect);
    expect(
      item('a-bhs-1', 'name').evaluate(['K', 'I', 'K', 'I']),
      Judgement.correct,
    );
    expect(
      item('a-bhs-1', 'name').evaluate(['I', 'K', 'K', 'I']),
      Judgement.incorrect,
    );
    expect(item('b-mtk-1', 'five').evaluate(['010']), Judgement.correct);
  });
}
