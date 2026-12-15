import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/shared/widgets/family_intro.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';

import '../widgets/confirmation_actions.dart';

class SignOutView extends StatelessWidget {
  const SignOutView({super.key, required this.onConfirm});
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) => LearningScaffold(
    label: 'Akun',
    sections: [
      const FamilyIntro(
        title: 'Keluar dari akun?',
        description: 'Semua unduhan di perangkat ini akan dihapus. Anda perlu mengunduh level lagi untuk belajar tanpa internet.',
        icon: 'exit',
        height: 190,
        sky: AppColors.lavender,
      ),
      const InfoCard(
        title: 'Kemajuan anak',
        description: 'Profil, jawaban, dan XP tetap tersimpan di perangkat ini. Masuk lagi untuk melanjutkan.',
        icon: 'sync',
        color: AppColors.amber,
        background: AppColors.honey,
      ),
      ConfirmationActions(
        cancelLabel: 'Kembali ke pengaturan',
        confirmLabel: 'Simpan dan keluar',
        onConfirm: onConfirm,
      ),
    ],
  );
}
