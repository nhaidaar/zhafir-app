import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/widgets/family_intro.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

class ParentNoticeView extends StatelessWidget {
  const ParentNoticeView({super.key, required this.declined});
  final bool declined;
  @override
  Widget build(BuildContext context) => LearningScaffold(
    label: declined ? 'Orang tua' : 'Akses akun',
    sections: [
      if (declined) ...[
        const SizedBox.shrink(),
        const FamilyIntro(
          title: 'Profil belum dibuat',
          description:
              'Kami belum menyimpan data anak. Anda bisa '
              'membaca kembali penjelasannya kapan saja.',
          sky: AppColors.lavender,
          height: 240,
          icon: 'shield',
          pose: 'read',
        ),
      ] else ...[
        const FamilyIntro(
          title: 'Sulit masuk?',
          description:
              'Pastikan perangkat terhubung ke internet.\n'
              'Gunakan akun orang tua yang\ndipakai saat membuat profil.',
          sky: AppColors.sky,
          height: 208,
          pose: 'read',
        ),
        const InfoCard(
          icon: 'device',
          title: 'Pakai perangkat baru?',
          description:
              'Masuk dengan akun keluarga untuk membuka profil yang sama.',
          background: AppColors.lavender,
          color: AppColors.reward,
        ),
      ],
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppLayout.gap,
        children: [
          PrimaryAction(
            declined ? 'Tinjau izin' : 'Coba masuk lagi',
            onTap: () => context.pop(),
          ),
          OutlinedButton(
            clipBehavior: Clip.none,
            onPressed: () => context.go('/'),
            child: const Text('Kembali ke awal', textAlign: TextAlign.center),
          ),
        ],
      ),
    ],
  );
}
