import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/features/quiz/domain/quiz_attempt.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/shared/models/study_path.dart';

void main() {
  const LevelKey key = (child: 'a', grade: 3, path: 'math', level: 'one');
  const StudyPath path = (
    id: 'math',
    grades: [3],
    revision: 5,
    subject: 'Matematika',
    art: 'sempoa',
    topic: null,
    levels: [
      (
        id: 'one',
        title: 'Jeruk',
        art: 'jeruk',
        xp: 35,
        coins: 10,
        lesson: null,
      ),
    ],
  );
  const quiz = Quiz(
    count: 1,
    questions: [
      Question(
        id: 'q',
        type: ActivityType.trueFalse,
        prompt: '1 + 1 = 2',
        hint: '',
        explanation: '',
        options: ['Benar', 'Salah'],
        answers: ['Benar'],
      ),
    ],
  );
  CompletedQuiz local({
    String? pending,
    String? receipt,
    bool localOnly = false,
  }) => (
    key: key,
    path: path,
    level: 1,
    attemptNumber: 1,
    completedDay: null,
    pendingId: pending,
    receiptId: receipt,
    localOnly: localOnly,
    result: QuizAttempt.start(quiz)
        .submit(['Benar'], usedHint: false, onTime: true)
        .finish(35),
  );
  QuizSummary score(String id, {int revision = 5, int correct = 1}) => (
    attemptId: id,
    key: key,
    revision: revision,
    title: 'Jeruk',
    subject: 'Matematika',
    level: 1,
    firstCorrect: correct,
    total: 1,
    stars: correct == 1 ? 3 : 1,
    earnedXp: 0,
  );

  test('an older confirmed result matches once and leaves identical replays visible', () {
    final legacy = local();
    final known = local(receipt: 'known');
    final rows = [legacy, known].withSummaries([
      score('known'),
      score('other', revision: 6),
      score('miss', correct: 0),
      score('same'),
      score('replay'),
    ]);
    expect(rows.map((row) => row.local), [known, null, null, legacy, null]);
  });

  test(
    'a pending attempt matches only by ID and local-only answers stay separate',
    () {
      final pending = local(pending: 'retry');
      final rejected = local(localOnly: true);
      final rows = [
        pending,
        rejected,
      ].withSummaries([score('other'), score('retry')]);
      expect(rows.map((row) => row.local), [rejected, null, pending]);
      expect(pending.pendingId, 'retry');
    },
  );
}
