import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/features/downloads/presentation/widgets/download_status.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_controller.dart';
import 'package:zhafir/features/progress/presentation/view_models/rewards_controller.dart';
import 'package:zhafir/features/progress/presentation/widgets/dressed_companion.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/app_badge.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';
import 'package:zhafir/shared/widgets/profile_visuals.dart';
import 'package:zhafir/shared/widgets/round_action.dart';

class JourneyView extends ConsumerWidget {
  const JourneyView({
    super.key,
    required this.profile,
    required this.path,
    required this.onChangeFriend,
    required this.onSimulate,
  });
  final ChildProfile profile;
  final StudyPath path;
  final VoidCallback onChangeFriend;
  final void Function(Adventure, int) onSimulate;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final game = (child: profile, path: path);
    final results = ref.watch(levelScoresProvider);
    final completed = results.pathProgress(game).completed;
    final finished = completed == path.levels.length;
    final number = finished ? completed : completed + 1;
    final stage = number == 0
        ? null
        : ref.watch(
            lessonProvider(game, number).select((state) => state.stage),
          );
    final text = Theme.of(context).textTheme;
    final friend = profile.companion;
    final equipped = ref.watch(rewardsControllerProvider)[profile.id]?.equipped;
    final largeText = MediaQuery.textScalerOf(context).scale(20) > 26;
    final narrow = largeText && MediaQuery.sizeOf(context).width < 480;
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
      fadeBelowHeader: true,
      header: Row(
        spacing: 12,
        children: [
          Expanded(
            child: Tooltip(
              message: 'Pilih profil anak',
              child: InkWell(
                borderRadius: BorderRadius.circular(24),
                onTap: () => context.push('/switch', extra: true),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(minHeight: 56),
                  child: Row(
                    spacing: 12,
                    children: [
                      if (!narrow)
                        CircleAvatar(
                          radius: 30,
                          backgroundColor: profile.avatar.color,
                          child: Padding(
                            padding: const EdgeInsets.all(6),
                            child: IllustrationAsset(profile.avatar.asset),
                          ),
                        ),
                      Flexible(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          spacing: 4,
                          children: [
                            Text(
                              profile.name,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: narrow ? text.labelLarge : text.titleLarge,
                            ),
                            Text(
                              'Kelas ${profile.grade}',
                              style: text.bodyMedium,
                            ),
                          ],
                        ),
                      ),
                      const RotatedBox(
                        quarterTurns: 1,
                        child: AppIcon('next', size: 16),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          if (kDebugMode)
            ConnectivityButton(onLongPress: () => onSimulate(game, number)),
          RoundAction(
            icon: 'family',
            label: 'Ruang orang tua',
            onTap: () => context.push('/parent-gate', extra: profile),
          ),
        ],
      ),
      sections: [
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            DownloadStatus(childId: profile.id),
            Wrap(
              alignment: WrapAlignment.spaceBetween,
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 10,
              runSpacing: 8,
              children: [
                Text(
                  'Perjalananku',
                  style: narrow ? text.headlineSmall : text.displaySmall,
                ),
                Tooltip(
                  message: 'Lihat kemajuan',
                  child: TextButton(
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(56, 56),
                    ),
                    onPressed: () => context.push('/progress', extra: profile),
                    child: AppBadge.xp(results.xpFor(profile.id), earned: true),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Container(
              clipBehavior: Clip.antiAlias,
              decoration: BoxDecoration(
                color: AppColors.surface,
                borderRadius: BorderRadius.circular(24),
                boxShadow: const [AppTheme.bubble],
              ),
              foregroundDecoration: BoxDecoration(
                border: Border.all(color: AppColors.divider),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Stack(
                    alignment: Alignment.centerLeft,
                    children: [
                      MeadowIllustration(
                        height: 147,
                        radius: 0,
                        children: [
                          Positioned(
                            left: largeText ? 97 : 185,
                            top: 0,
                            width: 148,
                            height: 148,
                            child: equipped == null
                                ? IllustrationAsset(
                                    'characters/${friend.name}-wave',
                                  )
                                : DressedCompanion(friend, equipped),
                          ),
                          const Art('objects/sparkle', 310, 16, 18),
                        ],
                      ),
                      if (!largeText)
                        FractionallySizedBox(
                          widthFactor: .54,
                          child: Container(
                            padding: const EdgeInsets.all(16),
                            margin: const EdgeInsets.only(left: 16),
                            decoration: BoxDecoration(
                              color: AppColors.surface,
                              borderRadius: BorderRadius.circular(18),
                            ),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              spacing: 4,
                              children: [
                                Text(
                                  number == 0 ? 'Sebentar, ya!' : 'Ayo lanjut!',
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
                      spacing: 4,
                      children: [
                        if (largeText)
                          Text(
                            subject,
                            style: text.labelLarge!.copyWith(
                              color: AppColors.reward,
                            ),
                          ),
                        Text(
                          number == 0
                              ? 'Peta sedang disiapkan'
                              : path.levels[number - 1].title,
                          style: text.titleLarge,
                        ),
                        Text(
                          stage == null
                              ? 'Belum ada level di sini.'
                              : finished
                              ? 'Semua level selesai!'
                              : 'Level $number  ·  ${stage.label}',
                          style: text.bodyMedium,
                        ),
                        if (number > 0)
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: PrimaryAction(
                              finished ? 'Lihat peta' : 'Lanjutkan',
                              onTap: () => context.push('/map', extra: game),
                            ),
                          ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            row(
              const CircleAvatar(
                backgroundColor: AppColors.honey,
                child: Padding(
                  padding: EdgeInsets.all(6),
                  child: IllustrationAsset('subjects/kompas'),
                ),
              ),
              'Semua pelajaran',
              'Pilih peta lain',
              () => context.pop(),
            ),
            const SizedBox(height: 12),
            row(
              const CircleAvatar(
                backgroundColor: AppColors.sky,
                child: AppIcon('folder', color: AppColors.ocean),
              ),
              'Level tersimpan',
              'Buka lagi tanpa internet',
              () => context.push('/saved', extra: profile),
            ),
            const SizedBox(height: 12),
            row(
              DressedCompanion(friend, equipped),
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
