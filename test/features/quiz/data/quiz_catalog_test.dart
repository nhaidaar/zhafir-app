import 'dart:math';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/quiz/data/quiz_catalog.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'rejects impossible draws, invalid clocks and unanswerable questions',
    () {
      final question = {
        'id': 'check',
        'type': 'single_choice',
        'prompt': '2 + 1?',
        'options': ['2', '3'],
        'answers': ['3'],
        'hint': 'Tambah satu.',
        'explanation': '2 + 1 = 3.',
      };
      for (final data in [
        {'count': 2},
        {'seconds': 0},
        {'passPercent': 101},
        {'count': 0},
        {
          'questions': [question, question],
        },
        for (final invalid in [
          {
            'answers': ['4'],
          },
          {'type': 'not_supported'},
          {
            'options': ['3', '3'],
          },
          {
            'type': 'matching',
            'stems': ['a', 'b'],
          },
          {
            'type': 'image_choice',
            'images': {'2': '../../bad', '3': 'ok'},
          },
          {
            'type': 'fill_blank',
            'mode': 'number',
            'answers': ['3 km'],
          },
          {'type': 'counting', 'items': 10000000},
          {'hint': ''},
          {'prompt': 1},
        ])
          {
            'questions': [
              {...question, ...invalid},
            ],
          },
      ]) {
        expect(
          () => parseQuiz({
            'questions': [question],
            ...data,
          }),
          throwsFormatException,
          reason: '$data',
        );
      }
    },
  );

  test(
    'every level has a playable offline bank with bundled illustrations',
    () async {
      final paths = await loadSubjectCatalog(rootBundle);
      final banks = await loadQuizCatalog(rootBundle);
      final levels = paths.expand((path) => path.levels);
      expect(banks.keys, unorderedEquals(levels.map((l) => l.id).toSet()));
      final assets = (await AssetManifest.loadFromAssetBundle(rootBundle))
          .listAssets();
      final types = <ActivityType>{};
      for (final bank in banks.values) {
        final draw = bank.draw(Random(12));
        expect(draw.map((q) => q.question.id).toSet(), hasLength(bank.count));
        for (final question in bank.questions) {
          types.add(question.type);
          for (final key in question.images.values) {
            expect(assets, contains('assets/$key.svg'), reason: question.id);
          }
        }
      }
      expect(types, unorderedEquals(ActivityType.values));
      final regular = banks['b-mtk-1']!;
      expect(regular.count, 3);
      expect(regular.questions.length, greaterThan(3));
      expect(regular.seconds, isNull);
      expect(regular.passPercent, 100);
      expect(regular.hints, isTrue);
      expect(banks['4-mtk-3']!.seconds, 90);
      expect(banks['4-mtk-3']!.hints, isFalse);
    },
  );
}
