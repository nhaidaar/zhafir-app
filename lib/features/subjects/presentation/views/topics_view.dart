import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';

import 'package:zhafir/shared/models/study_path.dart';

class TopicsView extends StatelessWidget {
  const TopicsView({super.key, required this.paths});
  final List<StudyPath> paths;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final subject = paths.first.subject;
    return LearningScaffold(
      label: subject,
      labelBackground: AppColors.sky,
      labelColor: AppColors.ocean,
      sections: [
        Heading(
          'Pilih topik $subject',
          description: 'Apa yang ingin kamu cari tahu?',
        ),
        Column(
          spacing: 16,
          children: [
            for (final (i, path) in paths.indexed)
              if (path.topic case final topic?)
                ChoiceCard(
                  onTap: () => context.pop(path),
                  child: Column(
                    spacing: 12,
                    children: [
                      MeadowIllustration(
                        width: 318,
                        height: 120,
                        sky: i.isEven
                            ? AppColors.sky
                            : AppColors.outlinePressed,
                        children: [
                          Art('subjects/${topic.left}', 36, 5, 108),
                          Art('subjects/${topic.right}', 166, 2, 118),
                        ],
                      ),
                      Padding(
                        padding: const EdgeInsets.all(6),
                        child: Row(
                          spacing: 8,
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                spacing: 4,
                                children: [
                                  Text(topic.name, style: text.titleLarge),
                                  Text(
                                    topic.description,
                                    style: text.bodyMedium,
                                  ),
                                ],
                              ),
                            ),
                            CircleAvatar(
                              radius: 22,
                              backgroundColor: i.isEven
                                  ? AppColors.sky
                                  : AppColors.outlinePressed,
                              child: const AppIcon('next'),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
          ],
        ),
        TextButton.icon(
          onPressed: () => context.pop(),
          icon: const AppIcon('book', color: AppColors.reward),
          label: const Text('Pelajaran lain'),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.reward,
            minimumSize: const Size(0, 56),
          ),
        ),
      ],
    );
  }
}
