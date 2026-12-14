import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

class LevelDetailsView extends ConsumerWidget {
  const LevelDetailsView(this.game, this.number, {super.key});
  final Adventure game;
  final int number;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final saved = ref.watch(downloadsProvider).containsLevel(game, number);
    final level = game.path.levels[number - 1];
    return LearningScaffold(
      label: 'Level $number',
      sections: [
        MeadowIllustration(
          height: 182,
          children: [
            Art('characters/${game.child.companion.name}-idle', 20, 17, 158),
            const Art('subjects/cerita', 187, 27, 128),
            const Art('objects/sparkle', 163, 22, 22),
          ],
        ),
        Heading(
          level.title,
          description: saved ? 'Tersimpan di perangkat' : null,
        ),
        Column(
          spacing: 12,
          children: [
            InfoCard(
              icon: 'star',
              title: 'Hadiah setelah kuis',
              description: '${level.xp} XP',
              background: AppColors.honey,
              color: AppColors.amber,
            ),
            const InfoCard(
              icon: 'book',
              title: 'Materi',
              description: 'Baca dan lihat contohnya.',
              background: AppColors.lavender,
              color: AppColors.reward,
            ),
            const InfoCard(
              icon: 'hint',
              title: 'Latihan',
              description: 'Coba sendiri, pelan-pelan.',
              background: AppColors.sky,
              color: AppColors.ocean,
            ),
            const InfoCard(
              icon: 'star',
              title: 'Kuis',
              description: 'Jawab pertanyaan.',
            ),
          ],
        ),
        if (saved)
          PrimaryAction('Selesai', onTap: () => context.pop())
        else
          PrimaryAction(
            'Mulai belajar',
            onTap: () =>
                context.push('/download', extra: (game: game, number: number)),
          ),
      ],
    );
  }
}
