import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/widgets/app_badge.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

import '../widgets/family_option.dart';
import '../widgets/family_profile.dart';

class ParentHomeView extends StatelessWidget {
  const ParentHomeView({
    super.key,
    required this.profile,
    required this.xp,
    this.onSync,
    required this.onRename,
    required this.onGrade,
    required this.onProgress,
    required this.onSettings,
  });

  final ChildProfile profile;
  final int xp;
  final VoidCallback? onSync;
  final VoidCallback onRename, onGrade, onProgress, onSettings;

  @override
  Widget build(BuildContext context) => LearningScaffold(
    label: 'Keluarga',
    sections: [
      const Heading('Ruang orang tua', start: true),
      FamilyProfile(
        profile,
        onRename: onRename,
        trailing: AppBadge.xp(xp, earned: true),
      ),
      Column(
        spacing: AppLayout.gap,
        children: [
          if (onSync case final retry?)
            FamilyOption(
              title: 'Hasil kuis tertunda',
              description: 'Periksa hasil yang belum tersimpan di akun',
              icon: 'sync',
              onTap: retry,
            ),
          FamilyOption(
            title: 'Kemajuan belajar',
            description: 'Lihat level dan XP',
            icon: 'chart',
            color: AppColors.success,
            background: AppColors.mint,
            onTap: onProgress,
          ),
          FamilyOption(
            title: 'Ubah kelas',
            description: 'Pilih kelas untuk anak ini',
            icon: 'book',
            color: AppColors.ocean,
            background: AppColors.sky,
            onTap: onGrade,
          ),
          FamilyOption(
            title: 'Pilih profil lain',
            description: 'Ganti atau tambah anak',
            icon: 'family',
            color: AppColors.primary,
            background: AppColors.outlinePressed,
            onTap: () => context.go('/profiles', extra: true),
          ),
          FamilyOption(
            title: 'Pengaturan keluarga',
            description: 'Suara, getaran, gerakan, dan akun',
            icon: 'settings',
            onTap: onSettings,
          ),
        ],
      ),
      PrimaryAction('Kembali belajar', onTap: () => context.pop()),
    ],
  );
}
