import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/features/progress/domain/achievements.dart';
import 'package:zhafir/features/progress/presentation/view_models/rewards_controller.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/app_badge.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

import '../../domain/quiz.dart';
import '../../domain/quiz_history.dart';
import '../view_models/quiz_controller.dart';
import '../view_models/quiz_state.dart';
import '../widgets/quiz_question.dart';
import 'quiz_results_view.dart';

class QuizView extends ConsumerWidget {
  const QuizView({
    super.key,
    required this.game,
    required this.paths,
    required this.number,
    required this.quiz,
    required this.onBack,
    required this.onExit,
    required this.exitLabel,
  });
  final Adventure game;
  final List<StudyPath> paths;
  final int number;
  final Quiz quiz;
  final VoidCallback onBack, onExit;
  final String exitLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final key = levelKey(game, number);
    final provider = quizControllerProvider(key);
    final records = ref.watch(quizResultsControllerProvider);
    final history = records.forLevel(key);
    final best = ref.watch(levelScoresProvider)[key];
    final state = ref.watch(provider);
    final reviewOnEntry = ref.watch(quizReviewOnEntryProvider(key));
    final controller = ref.read(provider.notifier);
    final level = game.path.levels[number - 1];
    final friend = 'characters/${game.child.companion.name}';
    final text = Theme.of(context).textTheme;
    final timed = quiz.seconds != null;
    final remaining = (level.xp - (best?.xp ?? 0)).clamp(0, level.xp);
    void back() {
      if (state == null) {
        onBack();
      } else if (state.paused) {
        controller.resume();
      } else if (state.phase == QuizPhase.hint) {
        controller.closeHint();
      } else if (state.phase == QuizPhase.review ||
          state.phase == QuizPhase.timeout) {
        onExit();
      } else {
        controller.pause();
      }
    }

    final Widget screen;
    if (state == null || state.paused) {
      final paused = state != null;
      screen = LearningScaffold(
        contentKey: ValueKey(paused),
        label: timed ? 'Kuis cepat' : 'Kuis',
        onBack: back,
        sections: [
          MeadowIllustration(
            height: 192,
            children: [
              Art(paused ? '$friend-read' : '$friend-idle', 8, 16, 167),
              if (timed)
                Positioned(
                  left: 176,
                  right: 18,
                  top: 48,
                  child: Card(
                    color: AppColors.surface,
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: FittedBox(
                        child: Text(
                          paused ? state.time : '${quiz.seconds} detik',
                          style: text.headlineMedium!.copyWith(
                            color: AppColors.reward,
                          ),
                        ),
                      ),
                    ),
                  ),
                )
              else
                const Art('objects/quiz', 174, 23, 136),
            ],
          ),
          Heading(
            paused
                ? (state.secondsLeft > 0 ? 'Waktu dijeda' : 'Kuis dijeda')
                : timed
                ? 'Kuis ${quiz.seconds} detik'
                : 'Siap ikut kuis?',
            description: paused
                ? 'Kamu bisa melanjutkan dari soal terakhir.'
                : timed
                ? 'Waktu mulai saat kamu menekan tombol di bawah.'
                : 'Jawab semua soal. Kalau belum tepat, kamu bisa mencoba lagi.',
          ),
          Column(
            spacing: 16,
            children: [
              Card(
                margin: EdgeInsets.zero,
                color: AppColors.surface,
                shape: RoundedRectangleBorder(
                  side: const BorderSide(color: AppColors.divider),
                  borderRadius: BorderRadius.circular(22),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    spacing: AppLayout.gap,
                    children: [
                      const SizedBox.square(
                        dimension: 56,
                        child: IllustrationAsset('objects/quiz'),
                      ),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 6,
                          children: [
                            Text(level.title, style: text.titleLarge),
                            Wrap(
                              spacing: 12,
                              runSpacing: 8,
                              crossAxisAlignment: WrapCrossAlignment.center,
                              alignment: WrapAlignment.spaceBetween,
                              children: [
                                Text(
                                  paused
                                      ? state.progress
                                      : '${quiz.count} soal',
                                  style: text.bodyMedium,
                                ),
                                AppBadge.xp(level.xp),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!paused && best != null)
                InfoCard(
                  icon: 'star',
                  title: remaining <= 0
                      ? 'XP sudah penuh'
                      : 'Masih ada $remaining XP',
                  description: remaining <= 0
                      ? 'Main lagi untuk berlatih. Rekor terbaikmu tetap tersimpan.'
                      : 'Jawab lebih banyak soal dengan benar sebelum waktu habis untuk menambah XP.',
                )
              else if (!paused && timed)
                const InfoCard(
                  icon: 'clock',
                  title: 'Kumpulkan XP',
                  description: 'Jawaban benar sebelum waktu habis memberimu XP. Setelah itu, kamu tetap bisa lanjut tanpa tambahan XP.',
                )
              else if (!paused)
                const InfoCard(
                  icon: 'clock',
                  title: 'Belajar sesuai waktumu',
                  description: 'Tidak ada batas waktu. Selesaikan kuis untuk mendapat XP.',
                  color: AppColors.reward,
                  background: AppColors.lavender,
                ),
            ],
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppLayout.gap,
            children: [
              PrimaryAction(
                paused ? 'Lanjutkan kuis' : 'Mulai kuis',
                onTap: paused
                    ? controller.resume
                    : () => controller.start(quiz, game.path, number),
              ),
              if (paused)
                OutlinedButton(
                  onPressed: onExit,
                  child: const Text('Simpan dan keluar'),
                ),
            ],
          ),
        ],
      );
    } else if (state.phase == QuizPhase.timeout) {
      final attempt = state.attempt;
      screen = LearningScaffold(
        contentKey: const ValueKey(QuizPhase.timeout),
        label: 'Kuis cepat',
        onBack: onExit,
        sections: [
          MeadowIllustration(
            height: 192,
            sky: AppColors.honey,
            children: [
              Art('$friend-wave', 12, 10, 170),
              const Art('objects/quiz', 188, 26, 116),
            ],
          ),
          Heading(
            'Waktu habis',
            description:
                '${attempt.firstCorrect} dari ${attempt.items.length} soal benar tepat waktu.',
          ),
          InfoCard(
            icon: 'star',
            title:
                'Tambahan ${attempt.additionalXp(level.xp, best?.xp ?? 0)} XP',
            description:
                'Jawabanmu aman. Selesaikan ${attempt.pending.length} soal lagi tanpa batas waktu dan tanpa tambahan XP.',
            color: AppColors.reward,
            background: AppColors.lavender,
          ),
          Column(
            spacing: AppLayout.gap,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              PrimaryAction(
                'Lanjutkan sisa soal',
                onTap: controller.finishUntimed,
              ),
              OutlinedButton(
                onPressed: onExit,
                child: const Text('Istirahat dulu'),
              ),
            ],
          ),
        ],
      );
    } else if (state.phase == QuizPhase.review) {
      final recap = state.attempt == reviewOnEntry;
      final confirmed =
          state.attempt.passed &&
          !recap &&
          records.any(
            (entry) =>
                entry.result.attempt == state.attempt &&
                entry.pendingId == null &&
                !entry.localOnly,
          );
      final showBalance =
          confirmed && ref.watch(rewardSyncProvider(game.child.id)).hasValue;
      screen = QuizResultsView(
        coins: showBalance
            ? ref.watch(rewardsProvider(game.child.id)).balance
            : null,
        attempt: state.attempt,
        recap: recap,
        badges: recap
            ? 0
            : Achievements(
                records,
                child: game.child.id,
                synced: ref.watch(syncedScoresProvider),
                paths: paths,
              ).earnedOn(state.attempt),
        history: history,
        synced: ref.watch(syncedScoresProvider)[key],
        game: game,
        number: number,
        exitLabel: exitLabel,
        onExit: onExit,
        onAgain: state.attempt.passed ? controller.replay : controller.retry,
      );
    } else {
      screen = QuizQuestion(
        state: state,
        controller: controller,
        title: level.title,
        friend: friend,
      );
    }
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back();
      },
      child: screen,
    );
  }
}
