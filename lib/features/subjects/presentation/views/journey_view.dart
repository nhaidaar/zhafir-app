import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';
import 'package:zhafir/shared/widgets/profile_visuals.dart';
import 'package:zhafir/shared/widgets/round_action.dart';

import '../../domain/study_path.dart';
import '../widgets/saved_levels.dart';

class JourneyView extends StatelessWidget {
  const JourneyView({
    super.key,
    required this.profile,
    required this.path,
    required this.onChangeFriend,
  });
  final ChildProfile profile;
  final StudyPath path;
  final VoidCallback onChangeFriend;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final friend = profile.companion;
    final largeText = MediaQuery.textScalerOf(context).scale(20) > 26;
    final subject = path.topic?.name ?? path.subject;
    Widget row(Widget icon, String title, String detail, VoidCallback onTap) =>
        ChoiceCard(
          onTap: onTap,
          padding: 16,
          child: Row(
            spacing: 12,
            children: [
              SizedBox.square(dimension: 52, child: icon),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  spacing: 4,
                  children: [
                    Text(title, style: text.labelLarge),
                    Text(detail, style: text.bodyMedium),
                  ],
                ),
              ),
              const AppIcon('next'),
            ],
          ),
        );
    return LearningScaffold(
      label: 'Perjalananku',
      header: Row(
        spacing: 12,
        children: [
          CircleAvatar(
            radius: 30,
            backgroundColor: profile.avatar.color,
            child: Padding(
              padding: const EdgeInsets.all(6),
              child: IllustrationAsset(profile.avatar.asset),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(profile.name, style: text.titleLarge),
                Text('Kelas ${profile.grade}', style: text.bodyMedium),
              ],
            ),
          ),
          RoundAction(
            icon: 'family',
            label: 'Pilih profil anak',
            onTap: () => context.go('/profiles', extra: true),
          ),
        ],
      ),
      sections: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: 16,
          children: [
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                Text('Perjalananku', style: text.displaySmall),
                Chip(
                  backgroundColor: AppColors.honey,
                  shape: const StadiumBorder(),
                  side: BorderSide.none,
                  avatar: const IllustrationAsset('objects/medal'),
                  label: Text(
                    '0 XP',
                    style: text.labelMedium!.copyWith(color: AppColors.amber),
                  ),
                ),
              ],
            ),
            Material(
              color: AppColors.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                side: const BorderSide(color: AppColors.divider),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      MeadowIllustration(
                        height: 146,
                        children: [
                          Art(
                            'characters/${friend.name}-wave',
                            largeText ? 97 : 185,
                            0,
                            148,
                          ),
                          const Art('objects/sparkle', 310, 16, 18),
                        ],
                      ),
                      if (!largeText)
                        FractionallySizedBox(
                          widthFactor: .54,
                          child: Container(
                            padding: const EdgeInsets.all(12),
                            margin: const EdgeInsets.all(10),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  'Ayo lanjut!',
                                  style: text.titleLarge!.copyWith(
                                    color: AppColors.reward,
                                  ),
                                ),
                                Text(subject, style: text.bodyMedium),
                              ],
                            ),
                          ),
                        ),
                    ],
                  ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      spacing: 8,
                      children: [
                        if (largeText)
                          Text(
                            subject,
                            style: text.labelLarge!.copyWith(
                              color: AppColors.reward,
                            ),
                          ),
                        Text(path.firstLevel, style: text.titleLarge),
                        Text('Level 1  ·  Latihan', style: text.bodyMedium),
                        PrimaryAction(
                          'Lanjutkan',
                          onTap: () => showDialog<void>(
                            context: context,
                            builder: (context) => AlertDialog(
                              title: Text(path.firstLevel),
                              content: Text(
                                '$subject · Level 1\nPeta petualangan belum tersedia.',
                              ),
                              actions: [
                                TextButton(
                                  onPressed: () => Navigator.pop(context),
                                  child: const Text('Kembali'),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            row(
              const CircleAvatar(
                backgroundColor: AppColors.honey,
                child: IllustrationAsset('subjects/kompas'),
              ),
              'Semua pelajaran',
              'Pilih peta lain',
              () => context.pop(),
            ),
            row(
              const CircleAvatar(
                backgroundColor: AppColors.sky,
                child: AppIcon('folder', color: AppColors.ocean),
              ),
              'Level tersimpan',
              'Buka lagi tanpa internet',
              () => showSavedLevels(context),
            ),
            row(
              IllustrationAsset('characters/${friend.name}-ready'),
              friend.label,
              'Ganti teman belajar',
              onChangeFriend,
            ),
          ],
        ),
      ],
    );
  }
}
