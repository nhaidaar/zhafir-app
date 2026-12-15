import 'package:flutter/gestures.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';

import '../widgets/confirmation_actions.dart';

class ConfirmRemovalView extends StatefulWidget {
  const ConfirmRemovalView({
    super.key,
    required this.name,
    required this.onConfirm,
  });
  final String? name;
  final VoidCallback onConfirm;

  @override
  State<ConfirmRemovalView> createState() => _ConfirmRemovalViewState();
}

class _ConfirmRemovalViewState extends State<ConfirmRemovalView> {
  bool _ready = false;

  @override
  void initState() {
    super.initState();
    // A double tap on the previous screen must never also confirm deletion.
    Future<void>.delayed(kDoubleTapTimeout, () {
      if (mounted) setState(() => _ready = true);
    });
  }

  @override
  Widget build(BuildContext context) => LearningScaffold(
    label: 'Orang tua',
    sections: [
      Column(
        spacing: AppLayout.gutter,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Container(
            padding: const EdgeInsets.all(32),
            decoration: BoxDecoration(
              color: AppColors.blossom,
              borderRadius: BorderRadius.circular(26),
            ),
            child: const CircleAvatar(
              radius: 56,
              backgroundColor: AppColors.surface,
              child: AppIcon('shield', color: AppColors.retry, size: 58),
            ),
          ),
          Heading(
            widget.name == null
                ? 'Hapus akun keluarga?'
                : 'Hapus profil ${widget.name}?',
            description: widget.name == null
                ? 'Semua profil anak, unduhan, dan data belajar akan dihapus. Tindakan ini tidak bisa dibatalkan.'
                : 'Jawaban, unduhan, dan XP anak ini di semua kelas akan dihapus. Tindakan ini tidak bisa dibatalkan.',
          ),
        ],
      ),
      const InfoCard(
        title: 'Konfirmasi orang tua',
        description: 'Hanya orang tua yang dapat menyetujui penghapusan ini.',
        icon: 'shield',
        color: AppColors.reward,
        background: AppColors.lavender,
      ),
      ConfirmationActions(
        confirmLabel: 'Konfirmasi dan hapus',
        onConfirm: _ready ? widget.onConfirm : null,
      ),
    ],
  );
}
