import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/app_badge.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

class LevelDetailsView extends ConsumerWidget {
  const LevelDetailsView(
    this.game,
    this.number, {
    super.key,
    required this.onOpen,
    this.questionCount,
    this.seconds,
  });
  final Adventure game;
  final int number;
  final VoidCallback onOpen;
  final int? questionCount, seconds;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(downloadsProvider).containsLevel(game, number);
    final level = game.path.levels[number - 1];
    final text = Theme.of(context).textTheme;
    return LearningScaffold(
      label: 'Level $number',
      trailing: saved
          ? Semantics(
              label: 'Tersimpan di perangkat',
              child: const CircleAvatar(
                radius: AppLayout.target / 2,
                backgroundColor: AppColors.mint,
                child: AppIcon('cloud-check', color: AppColors.success),
              ),
            )
          : null,
      sections: [
        MeadowIllustration(
          height: 182,
          children: [
            Art('characters/${game.child.companion.name}-idle', 20, 17, 158),
            const Art('subjects/cerita', 187, 27, 128),
            const Art('objects/sparkle', 163, 22, 22),
          ],
        ),
        Heading(level.title),
        Container(
          decoration: BoxDecoration(
            color: AppColors.honey,
            borderRadius: BorderRadius.circular(20),
          ),
          padding: const EdgeInsets.all(16),
          child: DefaultTextStyle(
            style: text.labelLarge!.copyWith(color: AppColors.amber),
            child: Row(
              spacing: AppLayout.gap,
              children: [
                const AppIcon('star', color: AppColors.amber),
                const Expanded(child: Text('Hadiah setelah kuis')),
                Text('${level.xp} XP'),
              ],
            ),
          ),
        ),
        Column(
          spacing: 28,
          children: [
            for (final (icon, name, hint, background, color) in [
              (
                'book',
                'Materi',
                'Baca dan lihat contohnya.',
                AppColors.lavender,
                AppColors.reward,
              ),
              (
                'hint',
                'Latihan',
                'Coba sendiri, pelan-pelan.',
                AppColors.sky,
                AppColors.ocean,
              ),
              (
                'star',
                'Kuis',
                questionCount == null
                    ? 'Jawab pertanyaan.'
                    : '$questionCount soal',
                AppColors.mint,
                AppColors.success,
              ),
            ])
              Row(
                spacing: 16,
                children: [
                  CircleAvatar(
                    radius: AppLayout.target / 2,
                    backgroundColor: background,
                    child: AppIcon(icon, color: color),
                  ),
                  Expanded(
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      spacing: 12,
                      runSpacing: 8,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text(name, style: text.labelLarge),
                            Text(
                              hint,
                              style: text.bodyLarge!.copyWith(
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        if (icon == 'star' && seconds != null)
                          AppBadge(
                            '$seconds detik',
                            icon: const AppIcon(
                              'clock',
                              color: AppColors.reward,
                              size: 20,
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
          ],
        ),
        PrimaryAction(
          saved ? 'Lanjut belajar' : 'Mulai belajar',
          onTap: saved
              ? onOpen
              : () => context.pushReplacement(
                  '/download',
                  extra: (game: game, number: number),
                ),
        ),
      ],
    );
  }
}
