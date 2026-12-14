import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

import '../../domain/quiz.dart';
import '../view_models/quiz_controller.dart';
import '../view_models/quiz_state.dart';
import '../widgets/quiz_question.dart';

class QuizView extends ConsumerWidget {
  const QuizView({
    super.key,
    required this.game,
    required this.number,
    required this.quiz,
    required this.onBack,
    required this.onExit,
    required this.exitLabel,
  });
  final Adventure game;
  final int number;
  final Quiz quiz;
  final VoidCallback onBack, onExit;
  final String exitLabel;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = quizControllerProvider(levelKey(game, number));
    final state = ref.watch(provider);
    final controller = ref.read(provider.notifier);
    final level = game.path.levels[number - 1];
    final friend = 'characters/${game.child.companion.name}';
    final text = Theme.of(context).textTheme;
    void back() {
      if (state == null) {
        onBack();
      } else if (state.paused) {
        controller.resume();
      } else if (state.phase == QuizPhase.hint) {
        controller.closeHint();
      } else if (state.phase == QuizPhase.review) {
        onExit();
      } else {
        controller.pause();
      }
    }

    final Widget screen;
    if (state == null || state.paused) {
      final paused = state != null;
      screen = LearningScaffold(
        key: ValueKey(paused),
        label: 'Kuis',
        onBack: back,
        sections: [
          MeadowIllustration(
            height: 192,
            children: [
              Art(paused ? '$friend-read' : '$friend-idle', 8, 16, 167),
              const Art('objects/quiz', 174, 23, 136),
            ],
          ),
          Heading(
            paused ? 'Kuis dijeda' : 'Siap ikut kuis?',
            description: paused ? 'Kamu bisa melanjutkan dari soal terakhir.' : 'Jawab semua soal. Kalau belum tepat, kamu bisa mencoba lagi.',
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
                                      ? 'Soal ${state.index + 1} dari ${quiz.count}'
                                      : '${quiz.count} soal',
                                  style: text.bodyMedium,
                                ),
                                Chip(
                                  label: Text(
                                    '${level.xp} XP',
                                    style: text.labelMedium!.copyWith(
                                      color: AppColors.amber,
                                    ),
                                  ),
                                  backgroundColor: AppColors.honey,
                                  side: BorderSide.none,
                                  shape: const StadiumBorder(),
                                  visualDensity: VisualDensity.compact,
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              if (!paused)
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
                    : () => controller.start(quiz),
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
    } else if (state.phase == QuizPhase.review) {
      screen = LearningScaffold(
        label: 'Kuis',
        onBack: onExit,
        sections: [
          const Heading('Semua soal terjawab'),
          PrimaryAction(exitLabel, onTap: onExit),
        ],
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
