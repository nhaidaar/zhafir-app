import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

import '../../domain/quiz.dart';
import '../../domain/quiz_attempt.dart';

class QuizResultsView extends StatelessWidget {
  const QuizResultsView({
    super.key,
    required this.attempt,
    required this.history,
    required this.friend,
    required this.number,
    required this.exitLabel,
    required this.onExit,
    required this.onAgain,
  });

  final QuizAttempt attempt;
  final List<QuizResult> history;
  final String friend, exitLabel;
  final int number;
  final VoidCallback onExit, onAgain;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final result = attempt.passed ? history.last : null;
    final improved =
        result != null &&
        history.length > 1 &&
        (result.earned > 0 ||
            result.stars > history[history.length - 2].bestStars);
    final count = attempt.items.length;
    final score =
        '${attempt.firstCorrect} dari $count benar ${attempt.quiz.seconds == null ? 'pada percobaan pertama' : 'tepat waktu'}.';
    return LearningScaffold(
      contentKey: ValueKey(attempt),
      label: result == null ? 'Hasil kuis' : 'Kuis selesai',
      onBack: onExit,
      labelBackground: result == null ? AppColors.lavender : AppColors.mint,
      labelColor: result == null ? AppColors.reward : AppColors.success,
      sections: [
        if (result == null) ...[
          MeadowIllustration(
            height: 180,
            sky: AppColors.honey,
            children: [
              Art('$friend-think', 86, 4, 166),
              const Art('objects/sparkle', 52, 44, 32),
            ],
          ),
          Heading(
            '${attempt.mistakes.length} soal lagi',
            description: 'Kamu bisa memperbaiki jawaban yang belum tepat.',
          ),
          InfoCard(
            icon: 'hint',
            title: 'Pelajari dulu, yuk',
            description: 'Jawaban yang sudah benar tetap tersimpan. Kamu bisa mencoba lagi tanpa batas waktu.',
            color: AppColors.reward,
            background: AppColors.lavender,
          ),
        ] else ...[
          Column(
            spacing: 8,
            children: [
              Heading(improved ? 'Rekor baru!' : 'Level $number selesai!'),
              _Celebration(friend: friend, stars: result.stars),
              DecoratedBox(
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(20),
                  color: AppColors.honey,
                ),
                child: Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 22,
                    vertical: 8,
                  ),
                  child: Text(
                    '+${result.earned} XP',
                    style: text.headlineMedium!.copyWith(
                      color: AppColors.amber,
                    ),
                  ),
                ),
              ),
            ],
          ),
          Column(
            spacing: 6,
            children: [
              Text(score, textAlign: TextAlign.center, style: text.bodyLarge),
              if (history.length > 1)
                Text(
                  'Rekor terbaikmu · ${result.bestStars} bintang · ${result.bestXp} XP',
                  textAlign: TextAlign.center,
                  style: text.labelMedium!.copyWith(color: AppColors.reward),
                ),
            ],
          ),
        ],
        Column(
          spacing: AppLayout.gap,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PrimaryAction(
              result == null ? 'Coba lagi' : exitLabel,
              onTap: result == null ? onAgain : onExit,
            ),
            OutlinedButton(
              onPressed: () => showDialog<void>(
                context: context,
                useSafeArea: false,
                builder: (_) => _Review(attempt),
              ),
              child: const Text('Lihat pembahasan'),
            ),
            TextButton(
              style: TextButton.styleFrom(minimumSize: const Size(56, 56)),
              onPressed: result == null ? onExit : onAgain,
              child: Text(result == null ? 'Simpan dan keluar' : 'Main lagi'),
            ),
          ],
        ),
      ],
    );
  }
}

class _Celebration extends StatelessWidget {
  const _Celebration({required this.friend, required this.stars});
  final String friend;
  final int stars;
  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        SizedBox(
          height: MediaQuery.sizeOf(context).height < 700 ? 120 : 180,
          child: FittedBox(
            child: SizedBox(
              width: 342,
              height: 190,
              child: Stack(
                children: [
                  const Art('objects/sunbeams', 76, 0, 190),
                  const Art('objects/medal', 108, 28, 126),
                  const Art('characters/beru-cheer', 0, 57, 114),
                  Art('$friend-cheer', 226, 57, 114),
                  const Art('objects/sparkle', 55, 20, 29),
                  const Art('objects/sparkle', 267, 40, 20),
                ],
              ),
            ),
          ),
        ),
        Semantics(
          label: '$stars dari 3 bintang',
          excludeSemantics: true,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            spacing: 8,
            children: [
              for (int i = 0; i < 3; i++)
                if (i < stars)
                  const SizedBox.square(
                    dimension: 42,
                    child: IllustrationAsset('objects/earned-star'),
                  )
                else
                  const AppIcon(
                    'star',
                    size: 42,
                    color: AppColors.disabledBorder,
                  ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Review extends StatelessWidget {
  const _Review(this.attempt);
  final QuizAttempt attempt;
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
        PrimaryAction('Kembali ke hasil', onTap: close),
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
