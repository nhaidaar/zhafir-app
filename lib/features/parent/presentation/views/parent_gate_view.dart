import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/widgets/family_intro.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

class ParentGateView extends StatelessWidget {
  const ParentGateView({super.key, required this.onConfirm});
  final VoidCallback onConfirm;

  @override
  Widget build(BuildContext context) => LearningScaffold(
    label: 'Orang tua',
    sections: [
      const FamilyIntro(
        title: 'Panggil orang tua, ya',
        description: 'Serahkan perangkat ini kepada orang tua untuk membuka pengaturan keluarga.',
        icon: 'shield',
        height: 220,
      ),
      const InfoCard(
        icon: 'family',
        title: 'Untuk orang tua',
        description: 'Konfirmasi akses Anda sebelum melanjutkan.',
        color: AppColors.reward,
        background: AppColors.lavender,
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppLayout.gap,
        children: [
          PrimaryAction('Konfirmasi akses', onTap: onConfirm),
          OutlinedButton(
            onPressed: () => context.pop(),
            child: const Text('Kembali belajar'),
          ),
        ],
      ),
    ],
  );
}
