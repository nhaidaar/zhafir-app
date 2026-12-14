import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/choice_grid.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';

import '../widgets/beru_hero.dart';
import '../widgets/setup_hint.dart';

class GradeView extends StatelessWidget {
  const GradeView({super.key, required this.onChoose});
  final ValueChanged<int> onChoose;

  static const _colors = [
    (AppColors.honey, AppColors.amber),
    (AppColors.lavender, AppColors.reward),
    (AppColors.sky, AppColors.ocean),
    (AppColors.mint, AppColors.success),
    (AppColors.outlinePressed, AppColors.primary),
    (AppColors.blossom, AppColors.plum),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LearningScaffold(
      label: 'Kelas anak',
      step: 3,
      sections: [
        const Heading(
          'Sekarang kelas berapa?',
          description: 'Materi mengikuti kelas yang Anda pilih.',
        ),
        const MeadowIllustration(
          height: 183,
          sky: AppColors.sky,
          sun: AppColors.honey,
          children: [
            BeruHero('idle', 6, 29, 148),
            Art('subjects/sekolah', 155, 18, 155),
          ],
        ),
        ChoiceGrid(
          columns: 3,
          children: [
            for (final (index, (background, color)) in _colors.indexed)
              ChoiceCard(
                onTap: () => onChoose(index + 1),
                radius: 24,
                child: Column(
                  spacing: 8,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    ExcludeSemantics(
                      child: CircleAvatar(
                        radius: context.shortScreen ? 22 : AppLayout.target / 2,
                        backgroundColor: background,
                        child: Text(
                          '${index + 1}',
                          style: text.headlineMedium!.copyWith(color: color),
                        ),
                      ),
                    ),
                    Text(
                      'Kelas ${index + 1}',
                      textAlign: TextAlign.center,
                      style: text.labelLarge,
                    ),
                  ],
                ),
              ),
          ],
        ),
        const SetupHint('Kelas bisa diubah di menu orang tua.', bottom: 40),
      ],
    );
  }
}
