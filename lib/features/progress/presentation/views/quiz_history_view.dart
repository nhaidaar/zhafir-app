import 'package:flutter_riverpod/flutter_riverpod.dart';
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

import '../view_models/quiz_history_provider.dart';

class QuizHistoryView extends ConsumerWidget {
  const QuizHistoryView({
    super.key,
    required this.childId,
    required this.history,
    required this.hasRestoredLevels,
  });
  final Object childId;
  final bool hasRestoredLevels;
  final QuizHistory history;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = quizSummariesProvider(childId);
    final account = ref.watch(provider);
    final summaries = account.value ?? const <QuizSummary>[];
    final rows = history.withSummaries(summaries);
    if (rows.isEmpty && !account.isLoading && !account.hasError) {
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
      sections: [
        const Padding(
          padding: EdgeInsets.only(bottom: 16),
          child: Heading('Riwayat kuis', start: true),
        ),
        if (account.isLoading)
          const LinearProgressIndicator(semanticsLabel: 'Memuat hasil kuis'),
        if (account.hasError) ...[
          const Text('Hasil kuis dari akunmu belum bisa dibuka.'),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: AppLayout.gap),
            child: PrimaryAction(
              'Coba lagi',
              onTap: () => ref.invalidate(provider),
            ),
          ),
        ],
      ],
      trailingSliver: SliverList.separated(
        itemCount: rows.length,
        separatorBuilder: (_, _) => const SizedBox(height: AppLayout.gap),
        itemBuilder: (_, index) => _AttemptCard(rows[index]),
      ),
    );
  }
}

class _AttemptCard extends StatelessWidget {
  const _AttemptCard(this.row);
  final QuizHistoryRow row;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final entry = row.local;
    final score = row.score;
    final attempt = entry?.result.attempt;
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(
          '${score.subject} · Level ${score.level}',
          style: text.labelMedium!.copyWith(color: AppColors.reward),
        ),
        Text(score.title, style: text.titleLarge),
        Text(
          entry == null
              ? 'Kelas ${score.key.grade}'
              : 'Kelas ${entry.key.grade} · Percobaan ${entry.attemptNumber}',
          style: text.bodyMedium!.copyWith(color: AppColors.textSecondary),
        ),
        Text(
          '${score.firstCorrect} dari ${score.total} benar',
          style: text.labelLarge,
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
                    '${score.stars} bintang',
                    style: text.labelMedium,
                  ),
                ),
              ],
            ),
            Text(
              entry?.localOnly == true
                  ? 'Di perangkat ini saja'
                  : '+${score.earnedXp} XP',
              style: text.labelMedium!.copyWith(color: AppColors.amber),
            ),
          ],
        ),
        if (attempt == null)
          Text(
            'Jawaban ada di perangkat lain.',
            style: text.bodyMedium!.copyWith(color: AppColors.textSecondary),
          ),
      ],
    );
    if (attempt == null) {
      return Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.divider),
        ),
        child: details,
      );
    }
    return ChoiceCard(
      onTap: () => QuizReviewView.show(
        context,
        attempt,
        returnLabel: 'Kembali ke riwayat',
      ),
      padding: 16,
      child: Row(
        spacing: AppLayout.gap,
        children: [
          Expanded(child: details),
          const AppIcon('next', color: AppColors.primary),
        ],
      ),
    );
  }
}
