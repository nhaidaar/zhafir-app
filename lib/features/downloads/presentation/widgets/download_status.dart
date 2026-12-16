import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_sync_controller.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_sync_state.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/round_action.dart';

import '../view_models/downloads_controller.dart';

class ConnectivityButton extends ConsumerWidget {
  const ConnectivityButton({super.key, this.onLongPress});
  final VoidCallback? onLongPress;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offline = ref.watch(downloadsProvider).offline;
    return RoundAction(
      onLongPress: onLongPress,
      icon: offline ? 'offline' : 'signal',
      label: offline
          ? 'Simulasikan internet kembali'
          : 'Simulasikan tanpa internet',
      onTap: ref.read(downloadsProvider.notifier).toggleConnection,
    );
  }
}

class DownloadStatus extends ConsumerWidget {
  const DownloadStatus({super.key, required this.childId});
  final Object childId;
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(downloadsProvider);
    if (ref
        .watch(pendingQuizzesProvider)
        .any((entry) => entry.key.child == childId)) {
      final sync = ref.watch(quizSyncProvider);
      return Padding(
        padding: const EdgeInsets.only(bottom: 20),
        child: Semantics(
          liveRegion: true,
          child: InfoCard(
            icon: 'sync',
            title: 'Hasil kuis tersimpan di sini',
            description: state.offline
                ? 'Kamu bisa lanjut belajar tanpa internet.'
                : switch (sync) {
                    QuizSyncState.sending =>
                      'Kami sedang mengirim hasilmu ke akun.',
                    QuizSyncState.blocked => 'Minta bantuan orang tua untuk menyimpan hasilmu di akun.',
                    _ => 'Kami akan mencoba mengirimnya lagi. Kamu bisa lanjut belajar.',
                  },
          ),
        ),
      );
    }
    if (!state.offline && !state.syncing) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: state.offline
          ? const InfoCard(
              icon: 'offline',
              title: 'Tersimpan di perangkat',
              description: 'Kamu tetap bisa belajar dan ikut kuis.',
              background: AppColors.honey,
              color: AppColors.amber,
            )
          : const InfoCard(
              icon: 'sync',
              title: 'Internet kembali',
              description: 'Kemajuanmu sedang disimpan ke akun.',
              background: AppColors.sky,
              color: AppColors.ocean,
            ),
    );
  }
}
