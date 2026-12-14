import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/choice_grid.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/round_action.dart';

import 'package:zhafir/shared/models/study_path.dart';

class SubjectsView extends StatelessWidget {
  const SubjectsView({
    super.key,
    required this.profile,
    required this.paths,
    required this.onChoose,
    required this.onJourney,
  });
  final ChildProfile profile;
  final List<StudyPath> paths;
  final ValueChanged<List<StudyPath>> onChoose;
  final VoidCallback onJourney;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final groups = <String, List<StudyPath>>{};
    for (final path in paths) {
      (groups[path.subject] ??= []).add(path);
    }
    return LearningScaffold(
      label: 'Kelas ${profile.grade}',
      trailing: RoundAction(
        icon: 'folder',
        label: 'Level tersimpan',
        onTap: () => context.push('/saved', extra: profile),
      ),
      sections: [
        const Heading(
          'Mau belajar apa?',
          description: 'Pilih satu untuk membuka peta.',
        ),
        ChoiceGrid(
          columns: 2,
          children: [
            for (final options in groups.values)
              ChoiceCard(
                padding: 8,
                onTap: () => onChoose(options),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Container(
                      height: MediaQuery.sizeOf(context).shortestSide >= 600
                          ? 148
                          : 108,
                      width: double.infinity,
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(18),
                        color: switch (options.first.art) {
                          'sempoa' => AppColors.honey,
                          'cerita' => AppColors.lavender,
                          'merah-putih' => AppColors.blossom,
                          _ => AppColors.sky,
                        },
                      ),
                      child: Stack(
                        alignment: Alignment.center,
                        children: [
                          const Positioned(
                            left: 12,
                            top: 24,
                            width: 15,
                            child: IllustrationAsset('objects/sparkle'),
                          ),
                          Padding(
                            padding: const EdgeInsets.all(8),
                            child: IllustrationAsset(
                              'subjects/${options.first.art}',
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(0, 12, 0, 4),
                      child: Text(
                        options.first.subject,
                        textAlign: TextAlign.center,
                        style: text.labelLarge,
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.blossom,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Row(
            spacing: 12,
            children: [
              SizedBox(
                width: 72,
                child: IllustrationAsset(
                  'characters/${profile.companion.name}-idle',
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(
                      'Ikuti jejakku!',
                      style: text.labelLarge!.copyWith(color: AppColors.plum),
                    ),
                    Text(
                      'Pelajari contoh, coba sendiri, lalu jawab kuis.',
                      style: text.bodyMedium,
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        TextButton.icon(
          onPressed: onJourney,
          icon: const AppIcon('trail', color: AppColors.reward),
          label: const Text('Perjalananku'),
          style: TextButton.styleFrom(
            foregroundColor: AppColors.reward,
            minimumSize: const Size(0, 56),
          ),
        ),
      ],
    );
  }
}
