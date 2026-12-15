import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/shared/widgets/family_intro.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';

import '../widgets/confirmation_actions.dart';

class DeleteAccountView extends StatelessWidget {
  const DeleteAccountView({super.key, required this.onContinue});
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => LearningScaffold(
    label: 'Akun',
    sections: [
      const FamilyIntro(
        title: 'Hapus akun keluarga?',
        description: 'Semua profil anak, jawaban, dan XP akan dihapus. Anda tidak bisa mengembalikan data ini.',
        icon: 'trash',
        pose: 'think',
        height: 190,
        sky: AppColors.outlinePressed,
      ),
      const InfoCard(
        title: 'Periksa sebelum melanjutkan',
        description:
            'Untuk menghapus akun, Anda perlu mengonfirmasi akses lagi.',
        icon: 'shield',
        color: AppColors.amber,
        background: AppColors.honey,
      ),
      ConfirmationActions(
        confirmLabel: 'Lanjut hapus akun',
        onConfirm: onContinue,
      ),
    ],
  );
}
