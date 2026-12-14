import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/round_action.dart';

import '../view_models/downloads_controller.dart';

class ConnectivityButton extends ConsumerWidget {
  const ConnectivityButton({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final offline = ref.watch(downloadsProvider).offline;
    return RoundAction(
      icon: offline ? 'offline' : 'signal',
      label: offline
          ? 'Simulasikan internet kembali'
          : 'Simulasikan tanpa internet',
      onTap: ref.read(downloadsProvider.notifier).toggleConnection,
    );
  }
}

class DownloadStatus extends ConsumerWidget {
  const DownloadStatus({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(downloadsProvider);
    if (state.offline) {
      return const InfoCard(
        icon: 'offline',
        title: 'Tersimpan di perangkat',
        description: 'Kamu tetap bisa belajar dan ikut kuis.',
        background: AppColors.honey,
        color: AppColors.amber,
      );
    }
    if (state.syncing) {
      return const InfoCard(
        icon: 'sync',
        title: 'Internet kembali',
        description: 'Kemajuanmu sedang disimpan ke akun.',
        background: AppColors.sky,
        color: AppColors.ocean,
      );
    }
    return const SizedBox.shrink();
  }
}
