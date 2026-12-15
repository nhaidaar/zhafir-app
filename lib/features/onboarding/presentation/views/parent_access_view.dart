import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/family_intro.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

class ParentAccessView extends StatelessWidget {
  const ParentAccessView({super.key, required this.onContinue});
  final VoidCallback onContinue;

  @override
  Widget build(BuildContext context) => LearningScaffold(
    label: 'Orang tua',
    sections: [
      const FamilyIntro(
        title: 'Masuk sebagai orang tua',
        description:
            'Setelah masuk, Anda bisa membuat profil anak '
            'dan menyimpan kemajuan belajarnya.',
      ),
      const InfoCard(
        icon: 'shield',
        title: 'Satu akun untuk keluarga',
        description: 'Setiap anak punya peta\ndan poin sendiri.',
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppLayout.gap,
        children: [
          PrimaryAction('Lanjutkan masuk', onTap: onContinue),
          TextButton.icon(
            style: TextButton.styleFrom(
              minimumSize: const Size.square(AppLayout.target),
              foregroundColor: AppColors.reward,
            ),
            onPressed: () => context.push('/help'),
            icon: const AppIcon('refresh', color: AppColors.reward),
            label: const Text(
              'Perlu bantuan masuk?',
              textAlign: TextAlign.center,
            ),
          ),
        ],
      ),
    ],
  );
}
