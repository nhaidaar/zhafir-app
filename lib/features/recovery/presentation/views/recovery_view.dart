import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/features/parent/presentation/widgets/family_option.dart';
import 'package:zhafir/shared/widgets/family_intro.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

enum RecoveryScenario {
  empty('Peta kosong'),
  unavailable('Materi tidak tersedia'),
  unsupported('Versi belum mendukung'),
  expired('Akses orang tua berakhir'),
  newer('Kemajuan di perangkat lain');

  const RecoveryScenario(this.title);
  final String title;
}

Future<RecoveryScenario?> chooseRecovery(BuildContext context) =>
    showDialog<RecoveryScenario>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Simulasi pemulihan'),
        children: [
          for (final item in RecoveryScenario.values)
            SimpleDialogOption(
              onPressed: () => Navigator.pop(context, item),
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12),
                child: Text(item.title),
              ),
            ),
        ],
      ),
    );

class RecoveryView extends StatelessWidget {
  const RecoveryView({
    super.key,
    required this.label,
    required this.intro,
    this.detail,
    this.onKeepLocal,
    required this.primary,
    required this.onPrimary,
    required this.secondary,
    required this.onSecondary,
  });
  factory RecoveryView.content({
    required RecoveryScenario issue,
    required VoidCallback onParent,
    required VoidCallback onPrimary,
    required VoidCallback onSecondary,
  }) {
    if (issue == RecoveryScenario.empty) {
      return RecoveryView(
        label: 'Peta',
        intro: const FamilyIntro(
          title: 'Peta sedang disiapkan',
          description:
              'Belum ada level di sini. Yuk, coba pelajaran lain dulu.',
          icon: 'explore',
          pose: 'read',
          sky: AppColors.sky,
        ),
        primary: 'Pilih pelajaran lain',
        onPrimary: onPrimary,
        secondary: 'Kembali ke beranda',
        onSecondary: onSecondary,
      );
    }
    final unsupported = issue == RecoveryScenario.unsupported;
    return RecoveryView(
      label: 'Pelajaran',
      intro: unsupported
          ? const FamilyIntro(
              title: 'Minta bantuan orang tua',
              description: 'Perbarui aplikasi untuk bermain di level ini. Kamu masih bisa membuka pelajaran lain.',
              icon: 'device',
              pose: 'think',
              sky: AppColors.honey,
              height: 200,
            )
          : const FamilyIntro(
              title: 'Materi sedang diperbarui',
              description: 'Pelajaran ini belum bisa dibuka. XP yang sudah kamu dapat tetap ada.',
              icon: 'book',
              pose: 'read',
              sky: AppColors.sky,
              height: 210,
            ),
      detail: unsupported
          ? FamilyOption(
              title: 'Panggil orang tua',
              description: 'Buka menu keluarga',
              icon: 'family',
              onTap: onParent,
            )
          : const InfoCard(
              title: 'Pilih yang lain dulu',
              description: 'Kamu masih bisa bermain di peta pelajaran lain.',
              icon: 'trail',
            ),
      primary: 'Pilih pelajaran lain',
      onPrimary: onPrimary,
      secondary: 'Kembali ke beranda',
      onSecondary: onSecondary,
    );
  }
  factory RecoveryView.newer({
    required VoidCallback onPrimary,
    required VoidCallback onSecondary,
  }) {
    return RecoveryView(
      label: 'Perjalanan',
      intro: const FamilyIntro(
        title: 'Sudah lebih jauh!',
        description: 'Kamu sudah melanjutkan pelajaran ini di perangkat lain. Buka langkah terbarumu, ya.',
        icon: 'sync',
        pose: 'wave',
        sky: AppColors.sky,
        height: 200,
      ),
      detail: const InfoCard(
        title: 'Kemajuanmu aman',
        description: 'Jawaban lama tidak akan mengganti jawaban terbaru.',
        icon: 'cloud-check',
      ),
      primary: 'Lanjut dari langkah terbaru',
      onPrimary: onPrimary,
      secondary: 'Kembali ke beranda',
      onSecondary: onSecondary,
    );
  }
  factory RecoveryView.pending({
    bool retry = false,
    String? attempt,
    String? reason,
    VoidCallback? onKeepLocal,
    required VoidCallback onPrimary,
    required VoidCallback onSecondary,
  }) {
    return RecoveryView(
      label: 'Orang tua',
      intro: FamilyIntro(
        title: 'Simpan kemajuan dulu',
        description: retry
            ? 'Tunggu sampai hasil kuis tersimpan di akun sebelum mengubah kelas atau keluar.'
            : 'Masih ada kemajuan anak yang belum tersimpan di akun. Sambungkan internet dan tunggu sampai selesai sebelum keluar.',
        icon: 'sync',
        pose: 'think',
        height: 200,
        sky: AppColors.honey,
      ),
      detail: InfoCard(
        title: attempt ?? 'Jawaban tetap aman',
        description: reason ?? 'Saat internet kembali, kemajuan anak akan tersimpan secara otomatis.',
        icon: 'shield',
      ),
      onKeepLocal: onKeepLocal,
      primary: retry ? 'Coba lagi' : 'Kembali belajar',
      onPrimary: onPrimary,
      secondary: 'Kembali ke pengaturan',
      onSecondary: onSecondary,
    );
  }

  factory RecoveryView.expired({
    required VoidCallback onPrimary,
    required VoidCallback onSecondary,
  }) {
    return RecoveryView(
      label: 'Orang tua',
      intro: const FamilyIntro(
        title: 'Akses orang tua berakhir',
        description: 'Waktu akses orang tua sudah habis. Silakan masuk lagi untuk mengubah pengaturan.',
        sky: AppColors.lavender,
        icon: 'clock',
        height: 224,
      ),
      primary: 'Masuk lagi',
      onPrimary: onPrimary,
      secondary: 'Kembali belajar',
      onSecondary: onSecondary,
    );
  }

  final String label, primary, secondary;
  final FamilyIntro intro;
  final Widget? detail;
  final VoidCallback? onKeepLocal;
  final VoidCallback onPrimary, onSecondary;

  @override
  Widget build(BuildContext context) => LearningScaffold(
    label: label,
    sections: [
      if (detail == null) const SizedBox.shrink(),
      intro,
      ?detail,
      Column(
        spacing: AppLayout.gap,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PrimaryAction(primary, onTap: onPrimary),
          if (onKeepLocal != null) ...[
            const Text(
              'Jika disimpan di perangkat ini saja, jawaban tetap bisa dilihat. Hasil ini tidak akan dikirim lagi, tidak menambah XP, dan tidak membuka level.',
              textAlign: TextAlign.center,
            ),
            OutlinedButton(
              onPressed: onKeepLocal,
              child: const Text(
                'Simpan di perangkat saja',
                textAlign: TextAlign.center,
              ),
            ),
          ],
          OutlinedButton(
            onPressed: onSecondary,
            child: Text(secondary, textAlign: TextAlign.center),
          ),
        ],
      ),
    ],
  );
}
