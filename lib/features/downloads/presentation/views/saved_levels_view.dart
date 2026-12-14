import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';
import 'package:zhafir/shared/widgets/round_action.dart';

import '../view_models/downloads_controller.dart';
import '../view_models/downloads_state.dart';

class SavedLevelsView extends ConsumerWidget {
  const SavedLevelsView({
    super.key,
    required this.profile,
    required this.onOpen,
  });
  final ChildProfile profile;
  final void Function(Adventure game, int number)? onOpen;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final levels = ref.watch(downloadsProvider).levelsFor(profile);
    final manage = onOpen == null;
    final empty = levels.isEmpty;
    final text = Theme.of(context).textTheme;
    return LearningScaffold(
      label: manage ? 'Penyimpanan' : 'Tersimpan',
      labelBackground: AppColors.mint,
      labelColor: AppColors.success,
      trailing: manage || empty
          ? null
          : RoundAction(
              icon: 'settings',
              label: 'Kelola unduhan',
              onTap: () => context.push('/manage', extra: profile),
            ),
      sections: [
        if (empty) ...[
          MeadowIllustration(
            height: 210,
            sky: AppColors.sky,
            children: [
              Art('characters/${profile.companion.name}-wave', 22, 20, 180),
              const Art('objects/book', 189, 24, 121),
            ],
          ),
          const Heading(
            'Belum ada level tersimpan',
            description: 'Buka level saat ada internet. Materi, latihan, dan kuis langsung tersimpan di perangkat ini.',
          ),
          const InfoCard(
            icon: 'cloud-check',
            title: 'Bisa dimainkan lagi',
            description: 'Setelah tersimpan, kamu bisa belajar kapan pun, meski tanpa internet.',
          ),
        ] else ...[
          if (manage)
            const Heading(
              'Level tersimpan',
              description:
                  'Hapus berkas level jika ruang di perangkat mulai penuh.',
              start: true,
            )
          else ...[
            const Heading(
              'Di perangkat ini',
              description: 'Level yang sudah kamu buka bisa dimainkan lagi tanpa internet.',
              start: true,
            ),
            MeadowIllustration(
              height: 156,
              sky: AppColors.sky,
              children: [
                Art('characters/${profile.companion.name}-read', 42, 5, 145),
                const Positioned(
                  left: 195,
                  top: 26,
                  child: CircleAvatar(
                    radius: 52,
                    backgroundColor: AppColors.surface,
                    child: AppIcon(
                      'cloud-check',
                      size: 55,
                      color: AppColors.success,
                    ),
                  ),
                ),
              ],
            ),
          ],
          for (final level in levels)
            ChoiceCard(
              onTap: manage
                  ? () => _confirmRemoval(context, ref, level)
                  : () => onOpen!((
                      child: profile,
                      path: level.path,
                    ), level.number),
              child: Row(
                spacing: 12,
                children: [
                  const SizedBox.square(
                    dimension: 52,
                    child: IllustrationAsset('objects/book'),
                  ),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      spacing: 4,
                      children: [
                        Text(
                          level.path.levels[level.number - 1].title,
                          style: text.labelLarge,
                        ),
                        Text(
                          level.path.topic?.name ?? level.path.subject,
                          style: text.bodyMedium,
                        ),
                        Text(
                          'Materi, latihan, dan kuis',
                          style: text.labelMedium!.copyWith(
                            color: AppColors.success,
                          ),
                        ),
                      ],
                    ),
                  ),
                  AppIcon(manage ? 'trash' : 'next', color: AppColors.ocean),
                ],
              ),
            ),
          if (manage)
            const InfoCard(
              icon: 'shield',
              title: 'Jawaban dan XP tetap ada',
              description: 'Kamu bisa menyimpan level ini lagi saat terhubung ke internet.',
            )
          else
            const InfoCard(
              icon: 'sync',
              title: 'Semua jawaban aman',
              description: 'Saat internet kembali, kemajuanmu tersimpan di akun secara otomatis.',
              background: AppColors.lavender,
              color: AppColors.reward,
            ),
        ],
        PrimaryAction(
          manage
              ? 'Selesai'
              : empty
              ? 'Cari pelajaran'
              : 'Lihat pelajaran lain',
          onTap: () => context.pop(),
        ),
      ],
    );
  }

  Future<void> _confirmRemoval(
    BuildContext context,
    WidgetRef ref,
    SavedLevel item,
  ) async {
    final remove = await showDialog<bool>(
      context: context,
      builder: (context) => Dialog(
        insetPadding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: 12,
            children: [
              const Heading('Hapus dari perangkat?'),
              Text(
                'Untuk membuka “${item.path.levels[item.number - 1].title}” lagi, kamu perlu internet. Nama, jawaban, dan XP tetap tersimpan.',
              ),
              PrimaryAction(
                'Tetap simpan',
                onTap: () => Navigator.pop(context, false),
              ),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text(
                  'Hapus dari perangkat',
                  textAlign: TextAlign.center,
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (remove == true && context.mounted) {
      ref.read(downloadsProvider.notifier).remove(item);
    }
  }
}
