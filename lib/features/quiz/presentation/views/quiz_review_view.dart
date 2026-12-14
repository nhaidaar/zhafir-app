import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

import '../../domain/quiz.dart';
import '../../domain/quiz_attempt.dart';

class QuizReviewView extends StatelessWidget {
  const QuizReviewView({
    super.key,
    required this.attempt,
    required this.returnLabel,
  });
  final QuizAttempt attempt;
  final String returnLabel;

  static Future<void> show(
    BuildContext context,
    QuizAttempt attempt, {
    required String returnLabel,
  }) => showDialog<void>(
    context: context,
    useSafeArea: false,
    builder: (_) => QuizReviewView(attempt: attempt, returnLabel: returnLabel),
  );

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    void close() => Navigator.pop(context);
    final latest = attempt.latest;
    return LearningScaffold(
      label: 'Pembahasan',
      onBack: close,
      sections: [
        for (final (i, item) in attempt.items.indexed)
          _answer(i, item.question, latest[i]!, text),
        PrimaryAction(returnLabel, onTap: close),
      ],
    );
  }

  Widget _answer(int i, Question question, Submission answer, TextTheme text) {
    final first = attempt.answers[i];
    final verdict = switch (answer.verdict) {
      Judgement.correct =>
        first.verdict == Judgement.correct
            ? 'Benar'
            : 'Benar setelah mencoba lagi',
      Judgement.partial => 'Sebagian benar',
      Judgement.incorrect => 'Belum tepat',
    };
    final correct = answer.verdict == Judgement.correct;
    return Column(
      spacing: 8,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Soal ${i + 1} · $verdict',
          style: text.labelMedium!.copyWith(
            color: correct ? AppColors.success : AppColors.retry,
          ),
        ),
        Text(question.prompt, style: text.titleLarge),
        if (!first.onTime)
          Text('Dijawab setelah waktu habis.', style: text.bodyMedium),
        Text(
          'Jawabanmu · ${question.describe(first.input)}',
          style: text.bodyLarge,
        ),
        if (answer != first)
          Text(
            'Jawaban terakhir · ${question.describe(answer.input)}',
            style: text.bodyLarge,
          ),
        InfoCard(
          icon: 'book',
          title: 'Pembahasan soal ${i + 1}',
          description: question.explanation,
          color: AppColors.reward,
          background: AppColors.lavender,
        ),
      ],
    );
  }
}
