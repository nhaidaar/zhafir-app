import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/choice_grid.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';

import '../../domain/achievements.dart';
import '../widgets/progress_item.dart';
import '../widgets/progress_meter.dart';

class BadgesView extends StatelessWidget {
  const BadgesView({
    super.key,
    required this.achievements,
    this.stickers = false,
  });
  final bool stickers;
  final Achievements achievements;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final goal = achievements.nextTarget;
    final expanded = MediaQuery.textScalerOf(context).scale(16) > 21;
    final grid = MediaQuery.sizeOf(context).width >= 768 && !expanded;
    return LearningScaffold(
      label: 'Kemajuanku',
      maxWidth: grid ? 984 : null,
      sections: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Heading(stickers ? 'Buku stiker' : 'Lencanaku', start: true),
            if (stickers) ...[
              const SizedBox(height: 12),
              Text(
                '${achievements.count} dari ${Achievement.values.length} stiker',
                style: text.titleLarge,
              ),
              const Text('Setiap lencana memberi kamu satu stiker.'),
              const SizedBox(height: 16),
              ChoiceGrid(
                columns: expanded
                    ? 1
                    : grid
                    ? 3
                    : 2,
                children: [
                  for (final badge in Achievement.values)
                    _Sticker(badge, earned: achievements.has(badge)),
                ],
              ),
            ] else ...[
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: AppColors.lavender,
                  borderRadius: BorderRadius.circular(24),
                ),
                child: Row(
                  spacing: AppLayout.gap,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        spacing: 10,
                        children: [
                          Text(
                            '${achievements.count} dari ${Achievement.values.length} lencana',
                            style: text.titleLarge!.copyWith(
                              color: AppColors.plum,
                            ),
                          ),
                          ProgressMeter(
                            achievements.xp,
                            goal ?? achievements.xp,
                            background: AppColors.surface,
                          ),
                          Text(
                            goal == null
                                ? 'Semua target XP tercapai!'
                                : '${achievements.xp} dari $goal XP',
                            style: text.labelMedium!.copyWith(
                              color: AppColors.plum,
                            ),
                          ),
                        ],
                      ),
                    ),
                    if (!expanded)
                      const SizedBox.square(
                        dimension: 84,
                        child: IllustrationAsset('characters/beru-cheer'),
                      ),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              ChoiceGrid(
                columns: grid ? 2 : 1,
                children: [
                  for (final badge in Achievement.values)
                    _BadgeCard(badge, earned: achievements.has(badge)),
                ],
              ),
            ],
          ],
        ),
      ],
    );
  }
}

class _BadgeCard extends StatelessWidget {
  const _BadgeCard(this.badge, {required this.earned});

  final Achievement badge;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final (title, asset, background) = switch (badge) {
      Achievement.firstLevel => (
        'Langkah pertama',
        'objects/medal',
        AppColors.honey,
      ),
      Achievement.threeStars => (
        'Tiga bintang',
        'objects/stars',
        AppColors.lavender,
      ),
      Achievement.firstMap => ('Penjelajah', 'subjects/kompas', AppColors.sky),
      Achievement.xp50 => (
        'Semangat belajar',
        'rewards/heart',
        AppColors.blossom,
      ),
      Achievement.xp100 => ('Makin gigih', 'rewards/boost', AppColors.honey),
      Achievement.xp150 => (
        'Makin bersinar',
        'rewards/gem',
        AppColors.lavender,
      ),
    };
    return Semantics(
      excludeSemantics: true,
      label:
          '$title. ${earned ? 'Sudah didapat' : 'Belum didapat'}. ${badge.requirement}',
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(22),
          border: Border.all(color: AppColors.divider),
          boxShadow: const [AppTheme.bubble],
        ),
        child: ProgressItem(
          art: asset,
          background: background,
          locked: !earned,
          title: title,
          description: badge.requirement,
          trailing: CircleAvatar(
            radius: 16,
            backgroundColor: earned ? AppColors.mint : AppColors.lavender,
            child: AppIcon(
              earned ? 'done' : 'locked',
              color: earned ? AppColors.success : AppColors.textPrimary,
              size: 20,
            ),
          ),
        ),
      ),
    );
  }
}

extension on Achievement {
  String get requirement => switch (this) {
    Achievement.firstLevel => 'Selesaikan satu level.',
    Achievement.threeStars => 'Raih 3 bintang dalam satu kuis.',
    Achievement.firstMap => 'Selesaikan satu peta.',
    _ => 'Kumpulkan $target XP.',
  };
}

class _Sticker extends StatelessWidget {
  const _Sticker(this.badge, {required this.earned});
  final Achievement badge;
  final bool earned;

  @override
  Widget build(BuildContext context) {
    final (name, art, color) = switch (badge) {
      Achievement.firstLevel => (
        'Beru',
        'characters/beru-ready',
        AppColors.honey,
      ),
      Achievement.threeStars => (
        'Rubi',
        'characters/rubi-ready',
        AppColors.blush,
      ),
      Achievement.firstMap => ('Bilu', 'characters/bilu-ready', AppColors.mint),
      Achievement.xp50 => ('Luna', 'characters/luna-ready', AppColors.lavender),
      Achievement.xp100 => ('Bumi', 'subjects/globe', AppColors.sky),
      Achievement.xp150 => ('Bintang', 'objects/earned-star', AppColors.honey),
    };
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: earned ? color : AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: AppColors.divider),
      ),
      child: Column(
        spacing: 10,
        children: [
          CircleAvatar(
            radius: 46,
            backgroundColor: earned ? AppColors.surface : AppColors.lesson,
            child: earned
                ? Padding(
                    padding: const EdgeInsets.all(6),
                    child: IllustrationAsset(art),
                  )
                : const AppIcon(
                    'locked',
                    color: AppColors.textSecondary,
                    size: 32,
                  ),
          ),
          Text(
            earned ? 'Stiker $name' : badge.requirement,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium,
          ),
        ],
      ),
    );
  }
}
