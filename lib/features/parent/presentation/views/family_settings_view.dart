import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

import '../view_models/family_settings_controller.dart';
import '../widgets/family_option.dart';

class FamilySettingsView extends ConsumerWidget {
  const FamilySettingsView({
    super.key,
    required this.onPermission,
    required this.onDelete,
    required this.onSignOut,
  });
  final VoidCallback onPermission, onDelete, onSignOut;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(familySettingsControllerProvider);
    final controller = ref.read(familySettingsControllerProvider.notifier);
    return LearningScaffold(
      label: 'Keluarga',
      sections: [
        const Heading('Pengaturan keluarga', start: true),
        Column(
          spacing: AppLayout.gap,
          children: [
            FamilyOption(
              icon: settings.sound ? 'sound' : 'mute',
              title: 'Efek suara',
              description: 'Bunyi saat kuis selesai.',
              value: settings.sound,
              onTap: controller.toggleSound,
            ),
            FamilyOption(
              icon: 'device',
              title: 'Getaran',
              description: 'Getaran ringan saat kuis selesai.',
              value: settings.vibration,
              onTap: controller.toggleVibration,
            ),
            FamilyOption(
              icon: 'settings',
              title: 'Kurangi gerakan',
              description: 'Tampilkan hasil tanpa animasi.',
              value: settings.reduceMotion,
              onTap: controller.toggleMotion,
            ),
          ],
        ),
        Column(
          spacing: AppLayout.gap,
          children: [
            FamilyOption(
              icon: 'shield',
              title: 'Izin data anak',
              description: 'Tinjau atau tarik izin',
              onTap: onPermission,
            ),
            FamilyOption(
              icon: 'trash',
              title: 'Hapus akun',
              description: 'Akun dan semua profil',
              color: AppColors.retry,
              background: AppColors.blush,
              onTap: onDelete,
            ),
            FamilyOption(
              icon: 'exit',
              title: 'Keluar dari akun',
              description: 'Di perangkat ini',
              color: AppColors.amber,
              background: AppColors.honey,
              onTap: onSignOut,
            ),
          ],
        ),
        PrimaryAction('Selesai', onTap: () => context.pop()),
      ],
    );
  }
}
