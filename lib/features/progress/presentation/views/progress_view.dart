import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/choice_grid.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';

import '../../domain/rewards.dart';
import '../view_models/rewards_controller.dart';
import '../widgets/progress_item.dart';
import '../widgets/progress_meter.dart';

class ProgressView extends ConsumerWidget {
  const ProgressView({
    super.key,
    required this.profile,
    required this.paths,
    required this.scores,
  });

  final ChildProfile profile;
  final List<StudyPath> paths;
  final LevelScores scores;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.watch(rewardSyncProvider(profile.id));
    final rewards = ref.watch(rewardsProvider(profile.id));
    final today = ref.watch(todayProvider);
    final run = streak(rewards.days, today);
    final text = Theme.of(context).textTheme;
    final maps = {
      for (final path in paths)
        path: scores.pathProgress((child: profile, path: path)),
    };
    final completed = maps.values.fold(0, (sum, item) => sum + item.completed);
    final total = paths.fold(0, (sum, path) => sum + path.levels.length);
    final expanded = MediaQuery.textScalerOf(context).scale(16) > 21;
    final split =
        context.tablet && MediaQuery.sizeOf(context).width >= 960 && !expanded;
    final overview = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const Heading('Kemajuanku', start: true),
        const SizedBox(height: 16),
        Container(
          decoration: BoxDecoration(
            color: AppColors.honey,
            borderRadius: BorderRadius.circular(24),
          ),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 16),
          child: Row(
            spacing: 12,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 7,
                  children: [
                    Text(
                      'Total XP',
                      style: text.labelMedium!.copyWith(color: AppColors.amber),
                    ),
                    Text(
                      '${scores.xpFor(profile.id)} XP',
                      style: text.displaySmall!.copyWith(
                        color: AppColors.amber,
                      ),
                    ),
                    ProgressMeter(
                      completed,
                      total,
                      background: AppColors.surface,
                    ),
                    Text(
                      completed == 0
                          ? 'Selesaikan satu level.'
                          : '$completed dari $total level selesai',
                      style: text.labelMedium!.copyWith(color: AppColors.amber),
                    ),
                  ],
                ),
              ),
              if (!expanded)
                SizedBox.square(
                  dimension: split ? 148 : 112,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      const IllustrationAsset('objects/sunbeams'),
                      const Positioned(
                        left: 0,
                        top: 8,
                        width: 18,
                        child: IllustrationAsset('objects/sparkle'),
                      ),
                      const Positioned(
                        right: 0,
                        bottom: 16,
                        width: 14,
                        child: IllustrationAsset('objects/sparkle'),
                      ),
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
        Container(
          decoration: BoxDecoration(
            color: AppColors.lavender,
            borderRadius: BorderRadius.circular(22),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 6,
            children: [
              Wrap(
                spacing: 12,
                runSpacing: 8,
                alignment: WrapAlignment.spaceBetween,
                children: [
                  Text(
                    '${run.current} hari berturut-turut',
                    style: text.titleMedium,
                  ),
                  Text('Rekor ${run.best} hari', style: text.labelMedium),
                ],
              ),
              Text(
                rewards.days.contains(today)
                    ? 'Kuis hari ini selesai. Sampai besok!'
                    : run.current > 0
                    ? 'Selesaikan satu kuis hari ini untuk lanjut.'
                    : run.best > 0
                    ? 'Selamat datang kembali! Ayo mulai lagi.'
                    : 'Selesaikan satu kuis setiap hari, termasuk kuis yang pernah kamu mainkan.',
              ),
              Text('${rewards.balance} koin', style: text.labelLarge),
            ],
          ),
        ),
        const SizedBox(height: 16),
        ChoiceGrid(
          columns: expanded ? 1 : 2,
          children: [
            for (final (label, asset, route) in const [
              ('Lencanaku', 'objects/medal', '/badges'),
              ('Riwayat kuis', 'objects/quiz', '/history'),
              ('Buku stiker', 'objects/book', '/stickers'),
              ('Toko aksesori', 'rewards/coin', '/shop'),
            ])
              ChoiceCard(
                onTap: () => context.push(route, extra: profile),
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    spacing: 8,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          SizedBox.square(
                            dimension: 36,
                            child: IllustrationAsset(asset),
                          ),
                          const AppIcon('next', color: AppColors.primary),
                        ],
                      ),
                      Text(label, style: text.labelLarge),
                    ],
                  ),
                ),
              ),
          ],
        ),
      ],
    );
    final subjects = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (split)
          const Heading('Pelajaran', start: true)
        else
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
    );
    return LearningScaffold(
      label: 'Kelas ${profile.grade}',
      maxWidth: split ? 984 : null,
      sections: [
        if (split)
          Row(
            spacing: AppLayout.gutter,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(child: overview),
              Expanded(child: subjects),
            ],
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 24,
            children: [overview, subjects],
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
    final path = game.path;
    final total = path.levels.length;
    return ChoiceCard(
      padding: 16,
      onTap: () => context.push('/map?from=progress', extra: game),
      child: ProgressItem(
        art: 'subjects/${path.art}',
        background: switch (path.art) {
          'sempoa' => AppColors.honey,
          'cerita' => AppColors.lavender,
          'merah-putih' => AppColors.blossom,
          _ => AppColors.sky,
        },
        title: [path.subject, ?path.topic?.name].join(' · '),
        description: '$completed dari $total level  ·  $earned XP',
        meter: ProgressMeter(completed, total),
        trailing: const AppIcon('next', color: AppColors.primary),
      ),
    );
  }
}
