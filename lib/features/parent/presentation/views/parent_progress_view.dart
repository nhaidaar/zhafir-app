import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_state.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/choice_grid.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';

import '../widgets/family_profile.dart';

class ParentProgressView extends StatelessWidget {
  const ParentProgressView({
    super.key,
    required this.profile,
    required this.paths,
    required this.history,
    required this.last,
    required this.stage,
  });

  final ChildProfile profile;
  final List<StudyPath> paths;
  final QuizHistory history;
  final LessonVisit? last;
  final String? stage;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final visit = last;
    final total = paths.fold(0, (sum, path) => sum + path.levels.length);
    final completed = paths.fold(
      0,
      (sum, path) =>
          sum + history.pathProgress((child: profile, path: path)).completed,
    );
    return LearningScaffold(
      label: 'Orang tua',
      sections: [
        const Heading('Kemajuan belajar', start: true),
        Column(
          spacing: AppLayout.gutter,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Container(
              padding: const EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: AppColors.lavender,
                borderRadius: BorderRadius.circular(22),
              ),
              child: FamilyProfile(profile),
            ),
            ChoiceGrid(
              columns: 2,
              children: [
                for (final (label, value, color, background) in [
                  (
                    'Total XP',
                    '${history.xpFor(profile.id)}',
                    AppColors.amber,
                    AppColors.honey,
                  ),
                  (
                    'Level selesai',
                    '$completed dari $total',
                    AppColors.success,
                    AppColors.mint,
                  ),
                ])
                  Container(
                    padding: const EdgeInsets.symmetric(
                      vertical: 22,
                      horizontal: 12,
                    ),
                    decoration: BoxDecoration(
                      color: background,
                      borderRadius: BorderRadius.circular(22),
                    ),
                    child: Column(
                      spacing: 10,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          label,
                          textAlign: TextAlign.center,
                          style: text.labelMedium!.copyWith(color: color),
                        ),
                        Text(
                          value,
                          textAlign: TextAlign.center,
                          style: text.headlineMedium!.copyWith(color: color),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Text('Terakhir dibuka', style: text.titleLarge),
            Container(
              decoration: BoxDecoration(
                border: Border.all(color: AppColors.divider),
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [AppTheme.bubble],
              ),
              padding: const EdgeInsets.all(22),
              child: visit == null
                  ? Text('Belum ada level yang dibuka.', style: text.bodyLarge)
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 8,
                      children: [
                        Text(
                          [
                            visit.path.subject,
                            ?visit.path.topic?.name,
                          ].join(' · '),
                          style: text.labelLarge!.copyWith(
                            color: AppColors.reward,
                          ),
                        ),
                        Text(
                          visit.path.levels[visit.number - 1].title,
                          style: text.titleLarge,
                        ),
                        Text(
                          'Level ${visit.number}  ·  $stage',
                          style: text.bodyLarge!.copyWith(
                            color: AppColors.textSecondary,
                          ),
                        ),
                      ],
                    ),
            ),
          ],
        ),
        OutlinedButton(
          onPressed: () => context.pop(),
          child: const Text('Kembali'),
        ),
      ],
    );
  }
}
