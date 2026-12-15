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
        description: 'Profil, jawaban, dan XP masih ada jika Anda masuk lagi sebelum aplikasi ditutup.',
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

class PendingProgressView extends StatelessWidget {
  const PendingProgressView({super.key, required this.onReturn});
  final VoidCallback onReturn;

  @override
  Widget build(BuildContext context) => LearningScaffold(
    label: 'Orang tua',
    sections: [
      const FamilyIntro(
        title: 'Simpan kemajuan dulu',
        description: 'Masih ada kemajuan anak yang belum tersimpan di akun. Sambungkan internet dan tunggu sampai selesai sebelum keluar.',
        icon: 'sync',
        pose: 'think',
        height: 200,
        sky: AppColors.honey,
      ),
      const InfoCard(
        title: 'Jawaban tetap aman',
        description: 'Saat internet kembali, kemajuan anak akan tersimpan secara otomatis.',
        icon: 'shield',
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: 12,
        children: [
          FilledButton(
            onPressed: onReturn,
            child: const Text('Kembali belajar'),
          ),
          OutlinedButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              'Kembali ke pengaturan',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    ],
  );
}
