import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

import '../view_models/downloads_controller.dart';
import '../widgets/download_status.dart';

class DownloadView extends ConsumerStatefulWidget {
  const DownloadView({
    super.key,
    required this.game,
    required this.number,
    required this.onReady,
  });
  final Adventure game;
  final int number;
  final VoidCallback onReady;
  @override
  ConsumerState<DownloadView> createState() => _DownloadViewState();
}

class _DownloadViewState extends ConsumerState<DownloadView>
    with SingleTickerProviderStateMixin {
  late final progress =
      AnimationController(
        vsync: this,
        duration: const Duration(seconds: 2),
      )..addStatusListener((status) {
        if (status == AnimationStatus.completed &&
            ModalRoute.isCurrentOf(context) == true) {
          ref.read(downloadsProvider.notifier).save(widget.game, widget.number);
          widget.onReady();
        }
      });
  late bool full;
  @override
  void initState() {
    super.initState();
    final state = ref.read(downloadsProvider);
    full = state.freeMB(widget.game.child) < 4;
    if (!state.offline && !full) progress.forward();
  }

  @override
  void dispose() {
    progress.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final game = widget.game;
    final state = ref.watch(downloadsProvider);
    final offline = state.offline;
    ref.listen(downloadsProvider.select((s) => s.offline), (_, offline) {
      if (offline) {
        progress.stop();
      } else if (!full) {
        progress.forward();
      }
    });
    if (full) {
      final free = state.freeMB(game.child);
      return LearningScaffold(
        label: 'Penyimpanan',
        sections: [
          Heading(
            'Ruang unduhan',
            start: true,
            description: free < 4
                ? 'Ruang di perangkat ini belum cukup untuk menyimpan satu level.'
                : 'Sekarang ruangnya cukup. Coba lagi, yuk!',
          ),
          InfoCard(
            icon: 'device',
            title: 'Sisa ruang $free MB',
            description: 'Perlu 4 MB untuk pelajaran ini.',
            color: AppColors.amber,
            background: AppColors.honey,
          ),
          OutlinedButton.icon(
            onPressed: () => context.push('/manage', extra: game.child),
            icon: const AppIcon('trash'),
            label: const Text('Kelola unduhan'),
          ),
          const Text(
            'Menghapus unduhan tidak menghapus kemajuan belajar.',
            textAlign: TextAlign.center,
          ),
          PrimaryAction(
            'Coba lagi',
            onTap: () {
              if (free < 4) {
                context.push('/manage', extra: game.child);
                return;
              }
              setState(() => full = false);
              if (!offline) progress.forward();
            },
          ),
        ],
      );
    }
    void saved() => context.push('/saved', extra: game.child);
    if (offline && progress.value == 0) {
      return LearningScaffold(
        label: 'Peta',
        trailing: kDebugMode ? const ConnectivityButton() : null,
        sections: [
          MeadowIllustration(
            height: 200,
            sky: AppColors.honey,
            children: [
              Art('characters/${game.child.companion.name}-think', 34, 6, 188),
              const Positioned(
                left: 204,
                top: 28,
                child: CircleAvatar(
                  backgroundColor: AppColors.surface,
                  radius: 48,
                  child: AppIcon('offline', color: AppColors.reward, size: 52),
                ),
              ),
            ],
          ),
          const Heading(
            'Level belum tersimpan',
            description: 'Kamu perlu internet untuk membuka level ini pertama kali. Setelah itu, kamu bisa main tanpa internet.',
          ),
          const InfoCard(
            icon: 'book',
            title: 'Masih bisa belajar',
            description: 'Buka level yang sudah ada di perangkat ini.',
          ),
          PrimaryAction('Lihat level tersimpan', onTap: saved),
          OutlinedButton(
            onPressed: () => context.pop(),
            child: const Text('Kembali'),
          ),
        ],
      );
    }
    return AnimatedBuilder(
      animation: progress,
      builder: (context, _) {
        final value = progress.value;
        final step = value < .4
            ? 0
            : value < .75
            ? 1
            : 2;
        final pose = offline
            ? 'think'
            : step == 0
            ? 'ready'
            : 'read';
        final text = Theme.of(context).textTheme;
        return LearningScaffold(
          label: 'Persiapan',
          trailing: kDebugMode ? const ConnectivityButton() : null,
          sections: [
            MeadowIllustration(
              height: 222,
              children: [
                Art(
                  'characters/${game.child.companion.name}-$pose',
                  8,
                  17,
                  202,
                ),
                Art(step == 2 ? 'objects/quiz' : 'objects/book', 198, 38, 110),
                Positioned(
                  left: 257,
                  top: 122,
                  child: CircleAvatar(
                    radius: 28,
                    backgroundColor: offline ? AppColors.honey : AppColors.sky,
                    child: AppIcon(
                      offline ? 'offline' : 'download',
                      color: offline ? AppColors.amber : AppColors.ocean,
                    ),
                  ),
                ),
              ],
            ),
            Heading(
              game.path.levels[widget.number - 1].title,
              description: offline
                  ? 'Menunggu internet…'
                  : step == 2
                  ? 'Sebentar lagi siap!'
                  : 'Menyiapkan levelmu…',
            ),
            Wrap(
              alignment: WrapAlignment.spaceEvenly,
              spacing: 12,
              runSpacing: 12,
              children: [
                for (final (i, title) in ['Materi', 'Latihan', 'Kuis'].indexed)
                  Container(
                    constraints: const BoxConstraints(minWidth: 82),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: i > step
                          ? AppColors.lesson
                          : [
                              AppColors.lavender,
                              AppColors.sky,
                              AppColors.mint,
                            ][i],
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      spacing: 8,
                      children: [
                        SizedBox.square(
                          dimension: 50,
                          child: i < step
                              ? const AppIcon('done', color: AppColors.success)
                              : IllustrationAsset(
                                  [
                                    'objects/book',
                                    'subjects/kompas',
                                    'objects/quiz',
                                  ][i],
                                ),
                        ),
                        Text(title, style: text.labelMedium),
                      ],
                    ),
                  ),
              ],
            ),
            Column(
              spacing: 12,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                LinearProgressIndicator(
                  value: value,
                  minHeight: 12,
                  borderRadius: BorderRadius.circular(8),
                  backgroundColor: AppColors.divider,
                  semanticsLabel: 'Unduhan',
                ),
                Wrap(
                  alignment: WrapAlignment.spaceBetween,
                  children: [
                    Text(
                      "${(value * 4).toStringAsFixed(1).replaceFirst('.', ',')} dari 4 MB",
                    ),
                    Text('${(value * 100).round()}%', style: text.labelLarge),
                  ],
                ),
              ],
            ),
            if (offline) ...[
              const Text(
                'Unduhan lanjut otomatis saat terhubung.',
                textAlign: TextAlign.center,
              ),
              OutlinedButton(
                onPressed: saved,
                child: const Text('Lihat level tersimpan'),
              ),
            ] else
              const InfoCard(
                icon: 'cloud-check',
                title: 'Sekali unduh',
                description: 'Kamu bisa belajar dan ikut kuis tanpa internet.',
              ),
          ],
        );
      },
    );
  }
}
