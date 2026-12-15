import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/widgets/app_badge.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

class RemovalCompleteView extends StatelessWidget {
  const RemovalCompleteView({
    super.key,
    required this.hasProfiles,
    required this.account,
    required this.onDone,
  });
  final bool hasProfiles, account;
  final VoidCallback onDone;

  @override
  Widget build(BuildContext context) => LearningScaffold(
    label: 'Orang tua',
    header: const Center(child: AppBadge('Orang tua')),
    sections: [
      const SizedBox.shrink(),
      Column(
        spacing: AppLayout.gutter,
        children: [
          const MeadowIllustration(
            height: 216,
            sky: AppColors.mint,
            sun: AppColors.honey,
            children: [
              Art('characters/beru-ready', 24, 28, 174),
              Positioned(
                top: 58,
                left: 200,
                child: CircleAvatar(
                  radius: 44,
                  backgroundColor: AppColors.success,
                  child: AppIcon('done', size: 52, color: AppColors.surface),
                ),
              ),
            ],
          ),
          Heading(
            account ? 'Akun sudah dihapus' : 'Profil sudah dihapus',
            description: account
                ? 'Data keluarga sudah dihapus dari perangkat ini.'
                : 'Data belajar anak ini sudah dihapus dari perangkat.',
          ),
        ],
      ),
      PrimaryAction(
        hasProfiles ? 'Pilih profil lain' : 'Kembali ke awal',
        onTap: onDone,
      ),
    ],
  );
}
