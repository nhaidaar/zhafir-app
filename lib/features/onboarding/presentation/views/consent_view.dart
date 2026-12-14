import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

class ConsentView extends StatelessWidget {
  const ConsentView({super.key, required this.onAgree});
  final VoidCallback onAgree;

  @override
  Widget build(BuildContext context) => LearningScaffold(
    label: 'Orang tua',
    sections: [
      const Heading(
        'Izin untuk belajar',
        start: true,
        description:
            'Sebelum membuat profil, lihat data\n'
            'yang akan disimpan untuk anak Anda.',
      ),
      const Column(
        spacing: AppLayout.gutter,
        children: [
          _ConsentItem(
            'profile',
            AppColors.lavender,
            AppColors.reward,
            'Profil anak',
            'Nama panggilan, avatar, kelas, dan teman '
                'belajar. Anak tidak perlu email.',
          ),
          _ConsentItem(
            'book',
            AppColors.sky,
            AppColors.ocean,
            'Kegiatan belajar',
            'Jawaban, bantuan yang dipakai, level, dan '
                'XP untuk melanjutkan pelajaran.',
          ),
          _ConsentItem(
            'shield',
            AppColors.mint,
            AppColors.success,
            'Kendali orang tua',
            'Anda bisa menarik izin dan menghapus data di menu orang tua.',
          ),
        ],
      ),
      Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.sun,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Text(
          'Saya orang tua atau wali anak dan mengizinkan penggunaan data ini.',
          style: Theme.of(context).textTheme.bodyLarge!
              .copyWith(color: AppColors.amber),
        ),
      ),
      Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        spacing: AppLayout.gap,
        children: [
          PrimaryAction('Saya setuju', onTap: onAgree),
          OutlinedButton(
            clipBehavior: Clip.none,
            onPressed: () => context.push('/declined'),
            child: const Text('Belum setuju', textAlign: TextAlign.center),
          ),
        ],
      ),
    ],
  );
}

class _ConsentItem extends StatelessWidget {
  const _ConsentItem(
    this.icon,
    this.background,
    this.color,
    this.title,
    this.description,
  );
  final String icon;
  final Color background;
  final Color color;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Row(
      spacing: 16,
      children: [
        CircleAvatar(
          radius: 24,
          backgroundColor: background,
          child: AppIcon(icon, color: color),
        ),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            spacing: 4,
            children: [
              Text(title, style: text.labelLarge),
              Text(
                description,
                style: text.bodyMedium!.copyWith(
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
