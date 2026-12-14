import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';

class ProgressView extends StatelessWidget {
  const ProgressView({
    super.key,
    required this.profile,
    required this.paths,
    required this.history,
  });

  final ChildProfile profile;
  final List<StudyPath> paths;
  final QuizHistory history;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final maps = {
      for (final path in paths)
        path: history.pathProgress((child: profile, path: path)),
    };
    final completed = maps.values.fold(0, (sum, item) => sum + item.completed);
    final total = paths.fold(0, (sum, path) => sum + path.levels.length);
    return LearningScaffold(
      label: 'Kelas ${profile.grade}',
      sections: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Heading('Kemajuanku', start: true),
            const SizedBox(height: 16),
            Container(
              decoration: BoxDecoration(
                color: AppColors.honey,
                borderRadius: BorderRadius.circular(24),
              ),
              padding: const EdgeInsets.all(16),
              child: Row(
                spacing: 12,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        Text(
                          'Total XP',
                          style: text.labelMedium!.copyWith(
                            color: AppColors.amber,
                          ),
                        ),
                        Text(
                          '${history.xpFor(profile.id)} XP',
                          style: text.displaySmall!.copyWith(
                            color: AppColors.amber,
                          ),
                        ),
                        _Meter(completed, total, background: AppColors.surface),
                        Text(
                          completed == 0
                              ? 'Selesaikan satu level.'
                              : '$completed dari $total level selesai',
                          style: text.labelMedium!.copyWith(
                            color: AppColors.amber,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (MediaQuery.textScalerOf(context).scale(16) <= 21)
                    SizedBox.square(
                      dimension: 112,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          const IllustrationAsset('objects/sunbeams'),
                          IllustrationAsset(
                            'characters/${profile.companion.name}-${completed == 0 ? 'idle' : 'cheer'}',
                          ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 16),
            ChoiceCard(
              onTap: () => context.push('/history', extra: profile),
              child: Row(
                spacing: 12,
                children: [
                  const SizedBox.square(
                    dimension: 36,
                    child: IllustrationAsset('objects/quiz'),
                  ),
                  Expanded(child: Text('Riwayat kuis', style: text.labelLarge)),
                  const AppIcon('next', color: AppColors.primary),
                ],
              ),
            ),
            const SizedBox(height: 24),
            Text('Pelajaran', style: text.titleLarge),
            const SizedBox(height: 16),
            Column(
              spacing: AppLayout.gap,
              children: [
                for (final entry in maps.entries)
                  _PathCard(
                    game: (child: profile, path: entry.key),
                    completed: entry.value.completed,
                    earned: entry.value.earned,
                  ),
              ],
            ),
          ],
        ),
      ],
    );
  }
}

class _PathCard extends StatelessWidget {
  const _PathCard({
    required this.game,
    required this.completed,
    required this.earned,
  });
  final Adventure game;
  final int completed, earned;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final path = game.path;
    final total = path.levels.length;
    return ChoiceCard(
      padding: 16,
      onTap: () => context.push('/map?from=progress', extra: game),
      child: Row(
        spacing: 12,
        children: [
          Container(
            width: 52,
            height: 52,
            padding: const EdgeInsets.all(6),
            decoration: BoxDecoration(
              color: switch (path.art) {
                'sempoa' => AppColors.honey,
                'cerita' => AppColors.lavender,
                'merah-putih' => AppColors.blossom,
                _ => AppColors.sky,
              },
              borderRadius: BorderRadius.circular(16),
            ),
            child: IllustrationAsset('subjects/${path.art}'),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  [path.subject, ?path.topic?.name].join(' · '),
                  style: text.labelLarge,
                ),
                const SizedBox(height: 4),
                Text(
                  '$completed dari $total level  ·  $earned XP',
                  style: text.bodyMedium!.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 8),
                _Meter(completed, total),
              ],
            ),
          ),
          const AppIcon('next', color: AppColors.primary),
        ],
      ),
    );
  }
}

class _Meter extends StatelessWidget {
  const _Meter(
    this.completed,
    this.total, {
    this.background = AppColors.progressTrack,
  });
  final int completed, total;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    height: 9,
    decoration: ShapeDecoration(
      shape: const StadiumBorder(),
      color: background,
    ),
    alignment: Alignment.centerLeft,
    child: FractionallySizedBox(
      heightFactor: 1,
      widthFactor: total == 0 ? 0 : completed / total,
      child: const DecoratedBox(
        decoration: ShapeDecoration(
          shape: StadiumBorder(),
          gradient: AppColors.progressFill,
        ),
      ),
    ),
  );
}
