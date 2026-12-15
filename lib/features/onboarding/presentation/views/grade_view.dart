import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/shared/widgets/beru_hero.dart';
import 'package:zhafir/shared/widgets/grade_grid.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';

import '../widgets/setup_hint.dart';

class GradeView extends StatelessWidget {
  const GradeView({super.key, required this.onChoose});
  final ValueChanged<int> onChoose;

  @override
  Widget build(BuildContext context) {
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
        GradeGrid(onChoose: onChoose),
        const SetupHint('Kelas bisa diubah di menu orang tua.', bottom: 40),
      ],
    );
  }
}
