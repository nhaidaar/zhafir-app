import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';

import '../widgets/confirmation_actions.dart';
import '../widgets/family_profile.dart';

class PermissionView extends StatelessWidget {
  const PermissionView({
    super.key,
    required this.profile,
    required this.onWithdraw,
  });
  final ChildProfile profile;
  final VoidCallback onWithdraw;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return LearningScaffold(
      label: 'Izin anak',
      sections: [
        Column(
          spacing: 32,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Heading('Izin data anak', start: true),
            FamilyProfile(
              profile,
              background: AppColors.mint,
              detail: 'Izin aktif',
              trailing: const CircleAvatar(
                backgroundColor: AppColors.success,
                child: AppIcon('done', color: AppColors.surface),
              ),
            ),
            Text(
              'Kami menyimpan profil, kelas, jawaban, dan kemajuan agar anak bisa melanjutkan pelajaran.',
              style: text.bodyLarge,
            ),
          ],
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppLayout.gap,
          children: [
            Text('Jika izin ditarik', style: text.titleLarge),
            Text(
              'Profil dan data belajar ${profile.name} akan dihapus. Profil anak lain tetap bisa dipakai.',
              style: text.bodyLarge!.copyWith(color: AppColors.textSecondary),
            ),
          ],
        ),
        ConfirmationActions(
          cancelLabel: 'Pertahankan izin',
          confirmLabel: 'Tarik izin dan hapus profil',
          onConfirm: onWithdraw,
        ),
      ],
    );
  }
}
