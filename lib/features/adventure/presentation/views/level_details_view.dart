import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

class LevelDetailsView extends StatelessWidget {
  const LevelDetailsView(this.game, this.number, {super.key});
  final Adventure game;
  final int number;
  @override
  Widget build(BuildContext context) {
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
        Heading(level.title),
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
        PrimaryAction('Mulai belajar', onTap: () => Navigator.pop(context)),
      ],
    );
  }
}
