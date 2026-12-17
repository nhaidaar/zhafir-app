import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

import '../../domain/quiz_attempt.dart';
import 'quiz_review_view.dart';

class QuizResultsView extends StatelessWidget {
  const QuizResultsView({
    super.key,
    required this.attempt,
    required this.recap,
    required this.badges,
    required this.coins,
    required this.history,
    this.synced,
    required this.game,
    required this.number,
    required this.exitLabel,
    required this.onExit,
    required this.onAgain,
  });

  final QuizAttempt attempt;
  final bool recap;
  final int badges;
  final int? coins;
  final List<QuizResult> history;
  final LevelScore? synced;
  final Adventure game;
  final String exitLabel;
  final int number;
  final VoidCallback onExit, onAgain;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final result = attempt.passed ? history.last : null;
    final friend = 'characters/${game.child.companion.name}';
    final actions = Column(
      spacing: AppLayout.gap,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PrimaryAction(
          result == null ? 'Coba lagi' : exitLabel,
          onTap: result == null ? onAgain : onExit,
        ),
        OutlinedButton(
          onPressed: () => QuizReviewView.show(
            context,
            attempt,
            returnLabel: 'Kembali ke hasil',
          ),
          child: const Text('Lihat pembahasan'),
        ),
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(56, 56)),
          onPressed: result == null ? onExit : onAgain,
          child: Text(result == null ? 'Simpan dan keluar' : 'Main lagi'),
        ),
      ],
    );
    if (result == null) {
      return LearningScaffold(
        contentKey: ValueKey(attempt),
        label: 'Hasil kuis',
        onBack: onExit,
        sections: [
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
          actions,
        ],
      );
    }

    final replay = history.length > 1 || synced != null;
    final priorStars = history.length > 1
        ? history[history.length - 2].bestStars
        : 0;
    final finished = number == game.path.levels.length;
    final improved =
        replay &&
        (result.earned > 0 ||
            (result.stars > priorStars && result.stars > (synced?.stars ?? 0)));
    final title = replay
        ? improved
              ? 'Rekor baru!'
              : 'Makin lancar!'
        : finished
        ? 'Peta selesai!'
        : 'Level $number selesai!';
    final count = attempt.items.length;
    final score =
        '${attempt.firstCorrect} dari $count benar ${attempt.quiz.seconds == null ? 'pada percobaan pertama' : 'tepat waktu'}.';
    final split = context.tablet && MediaQuery.sizeOf(context).width >= 960;
    final celebration = _Celebration(
      friend: friend,
      stars: result.stars,
      still: recap || MediaQuery.disableAnimationsOf(context),
    );
    final summary = Column(
      spacing: 8,
      children: [
        Heading(recap ? 'Hasil terakhir' : title),
        if (!split) celebration,
        Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(20),
            color: AppColors.honey,
          ),
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 8),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            spacing: 8,
            children: [
              const SizedBox.square(
                dimension: 36,
                child: IllustrationAsset('objects/medal'),
              ),
              Flexible(
                child: Text(
                  recap ? '${result.earned} XP' : '+${result.earned} XP',
                  textAlign: TextAlign.center,
                  style: text.headlineMedium!.copyWith(color: AppColors.amber),
                ),
              ),
            ],
          ),
        ),
        if (!recap)
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: 8,
            children: [
              const SizedBox.square(
                dimension: 24,
                child: IllustrationAsset('rewards/coin'),
              ),
              Text(
                coins == null
                    ? 'Cek koin di Kemajuanku.'
                    : 'Koinmu sekarang $coins',
                textAlign: TextAlign.center,
                style: text.labelLarge,
              ),
            ],
          ),
        Text(
          game.path.levels[number - 1].title,
          textAlign: TextAlign.center,
          style: text.titleLarge,
        ),
        if (!recap && !replay && !finished)
          Text(
            'Level ${number + 1} terbuka!',
            textAlign: TextAlign.center,
            style: text.labelLarge!.copyWith(color: AppColors.success),
          ),
        Text(score, textAlign: TextAlign.center, style: text.bodyLarge),
        if (badges > 0)
          Text(
            '$badges lencana baru!',
            textAlign: TextAlign.center,
            style: text.labelLarge!.copyWith(color: AppColors.reward),
          ),
        if (replay)
          Text(
            'Rekor terbaikmu · ${result.bestStars} bintang · ${result.bestXp} XP',
            textAlign: TextAlign.center,
            style: text.labelMedium!.copyWith(color: AppColors.reward),
          ),
      ],
    );
    return LearningScaffold(
      contentKey: ValueKey(attempt),
      label: recap ? 'Level $number' : 'Kuis selesai',
      onBack: onExit,
      labelBackground: AppColors.mint,
      labelColor: AppColors.success,
      maxWidth: split ? 984 : null,
      sections: split
          ? [
              Center(
                child: Row(
                  spacing: AppLayout.gutter,
                  children: [
                    Expanded(child: celebration),
                    Expanded(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        spacing: AppLayout.gutter,
                        children: [
                          Container(
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(24),
                              boxShadow: const [AppTheme.bubble],
                            ),
                            padding: const EdgeInsets.all(24),
                            child: summary,
                          ),
                          actions,
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ]
          : [summary, actions],
    );
  }
}

class _Celebration extends StatelessWidget {
  const _Celebration({
    required this.friend,
    required this.stars,
    required this.still,
  });
  final String friend;
  final int stars;
  final bool still;
  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (still)
          MeadowIllustration(
            height: 192,
            sky: AppColors.honey,
            children: [
              const Art('objects/medal', 108, 20, 126),
              const Art('characters/beru-ready', 6, 83, 105),
              Art('$friend-ready', 231, 83, 105),
            ],
          )
        else
          SizedBox(
            height: context.shortScreen
                ? 120
                : context.tablet
                ? 270
                : 180,
            child: FittedBox(
              child: SizedBox(
                width: 342,
                height: 190,
                child: Stack(
                  children: [
                    const Art('objects/sunbeams', 76, 0, 190),
                    Positioned(
                      left: 108,
                      top: 28,
                      width: 126,
                      child: TweenAnimationBuilder<double>(
                        tween: Tween(begin: .8, end: 1),
                        duration: AppTheme.rewardDuration,
                        curve: Curves.easeOutBack,
                        builder: (_, scale, child) =>
                            Transform.scale(scale: scale, child: child),
                        child: const IllustrationAsset('objects/medal'),
                      ),
                    ),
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
