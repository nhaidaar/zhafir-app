import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/features/quiz/presentation/views/quiz_review_view.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

class QuizHistoryView extends StatelessWidget {
  const QuizHistoryView({
    super.key,
    required this.history,
    required this.hasRestoredLevels,
  });
  final bool hasRestoredLevels;
  final QuizHistory history;

  @override
  Widget build(BuildContext context) {
    if (history.isEmpty) {
      return LearningScaffold(
        label: 'Riwayat kuis',
        sections: [
          const MeadowIllustration(
            height: 240,
            sky: AppColors.sky,
            sun: AppColors.honey,
            children: [
              Art('characters/beru-read', 26, 64, 166),
              Art('subjects/kompas', 181, 44, 130),
              Art('objects/sparkle', 181, 48, 18),
              Art('objects/sparkle', 291, 115, 21),
            ],
          ),
          if (hasRestoredLevels)
            const Heading(
              'Belum ada jawaban di perangkat ini',
              description: 'XP dan bintangmu sudah ada. Jawaban kuis tersimpan di perangkat tempat kamu mengerjakannya.',
            )
          else
            const Heading(
              'Belum ada kuis yang selesai',
              description:
                  'Selesaikan satu kuis untuk melihat jawabanmu di sini.',
            ),
          PrimaryAction('Pilih pelajaran', onTap: () => context.pop()),
        ],
      );
    }
    return LearningScaffold(
      label: 'Kemajuanku',
      sections: const [
        Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Heading('Riwayat kuis', start: true),
        ),
      ],
      trailingSliver: SliverList.separated(
        itemCount: history.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppLayout.gap),
        itemBuilder: (_, index) =>
            _AttemptCard(history[history.length - 1 - index]),
      ),
    );
  }
}

class _AttemptCard extends StatelessWidget {
  const _AttemptCard(this.entry);
  final CompletedQuiz entry;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final result = entry.result;
    final path = entry.path;
    final subject = [path.subject, ?path.topic?.name].join(' · ');
    return ChoiceCard(
      onTap: () => QuizReviewView.show(
        context,
        result.attempt,
        returnLabel: 'Kembali ke riwayat',
      ),
      padding: 16,
      child: Row(
        spacing: AppLayout.gap,
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  '$subject · Level ${entry.level}',
                  style: text.labelMedium!.copyWith(color: AppColors.reward),
                ),
                Text(
                  path.levels[entry.level - 1].title,
                  style: text.titleLarge,
                ),
                Text(
                  'Kelas ${entry.key.grade} · Percobaan ${entry.attemptNumber}',
                  style: text.bodyMedium!.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                Wrap(
                  spacing: 16,
                  runSpacing: 4,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 6,
                      children: [
                        const SizedBox.square(
                          dimension: 20,
                          child: IllustrationAsset('objects/earned-star'),
                        ),
                        Flexible(
                          child: Text(
                            '${result.stars} bintang',
                            style: text.labelMedium,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      entry.localOnly
                          ? 'Di perangkat ini saja'
                          : '+${result.earned} XP',
                      style: text.labelMedium!.copyWith(color: AppColors.amber),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const AppIcon('next', color: AppColors.primary),
        ],
      ),
    );
  }
}
