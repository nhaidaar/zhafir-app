import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/features/quiz/domain/quiz_attempt.dart';

void main() {
  QuizAttempt begin({bool timed = true, int pass = 100}) => QuizAttempt.start(
    Quiz(
      questions: [
        for (var i = 1; i <= 10; i++)
          Question(
            id: '$i',
            type: ActivityType.trueFalse,
            prompt: '$i + 0 = $i',
            explanation: 'Nilainya sama.',
            hint: 'Tambah nol.',
            options: const ['Benar', 'Salah'],
            answers: const ['Benar'],
          ),
      ],
      count: 10,
      seconds: timed ? 90 : null,
      passPercent: pass,
    ),
  );
  QuizAttempt answer(
    QuizAttempt run, {
    bool correct = true,
    bool late = false,
  }) =>
      run.submit([correct ? 'Benar' : 'Salah'], usedHint: false, onTime: !late);

  test('a late continuation locks 70 XP, a better replay adds only 30', () {
    var run = begin();
    for (var i = 0; i < 7; i++) {
      run = answer(run);
    }
    expect(run.timedXp(100), 70);
    expect(run.passed, isFalse);
    expect(() => run.finish(100), throwsStateError);
    for (var i = 0; i < 3; i++) {
      run = answer(run, late: true);
    }
    final result = run.finish(100);
    expect((result.earned, result.bestXp, result.bestStars), (70, 70, 2));

    var perfect = begin();
    for (var i = 0; i < 10; i++) {
      perfect = answer(perfect);
    }
    final replay = perfect.finish(100, previous: result);
    expect((replay.earned, replay.bestXp, replay.bestStars), (30, 100, 3));
    final lower = run.finish(100, previous: replay);
    expect((lower.earned, lower.bestXp, lower.bestStars), (0, 100, 3));
    expect(lower.stars, 2);
  });

  test(
    'mastery repeats mistakes only, retaining the original score and XP cap',
    () {
      for (final timed in [false, true]) {
        var run = begin(timed: timed);
        for (var i = 0; i < 10; i++) {
          run = answer(run, correct: i.isEven);
        }
        expect(run.passed, isFalse);
        run = run.retry();
        expect(run.pending, [1, 3, 5, 7, 9]);
        run = answer(run, correct: false);
        for (var i = 0; i < 4; i++) {
          run = answer(run);
        }
        expect(run.retry().pending, [1]);
        run = answer(run.retry());
        expect(run.passed, isTrue);
        final result = run.finish(35);
        expect((result.stars, result.earned), (1, timed ? 17 : 35));
        expect(run.answers, hasLength(16));
      }
    },
  );

  test(
    'completion, passing percentage and star cutoffs use separate rules',
    () {
      for (final (pass, correct, stars) in [
        (0, 0, 1),
        (60, 6, 1),
        (70, 7, 2),
        (70, 8, 2),
        (80, 9, 3),
      ]) {
        var run = begin(pass: pass, timed: false);
        for (var i = 0; i < 10; i++) {
          run = answer(run, correct: i < correct);
        }
        expect(run.passed, isTrue);
        expect(run.finish(100).stars, stars);
        expect(run.finish(100).earned, 100);
      }
      var run = begin(pass: 70);
      for (var i = 0; i < 10; i++) {
        run = answer(run, correct: i < 6);
      }
      expect(run.passed, isFalse);
      run = answer(run.retry());
      expect(run.passed, isTrue);
      expect(run.pending, isEmpty);
      expect(run.finish(100).earned, 60);
    },
  );
}
