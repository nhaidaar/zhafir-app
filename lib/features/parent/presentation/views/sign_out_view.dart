import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/features/family/presentation/view_models/family_access.dart';
import 'package:zhafir/shared/widgets/family_intro.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';

import '../view_models/family_settings_controller.dart';
import '../widgets/confirmation_actions.dart';

class SignOutView extends ConsumerStatefulWidget {
  const SignOutView({super.key});
  @override
  ConsumerState<SignOutView> createState() => _SignOutViewState();
}

class _SignOutViewState extends ConsumerState<SignOutView> {
  bool _busy = false;
  String? _error;

  Future<void> _signOut() async {
    if (_busy) return;
    setState(() {
      _error = null;
      _busy = true;
    });
    final family = ref.read(familyAccessProvider);
    try {
      if (family != null) await family.repository.signOut();
      if (!mounted) return;
      ref.read(familySettingsControllerProvider.notifier).signOut();
      if (family != null) {
        await family.leave(FamilyExit.signedOut);
      } else {
        context.go('/');
      }
    } on FamilyError catch (error) {
      if (error == FamilyError.expired) {
        await family!.leave(FamilyExit.expired);
        return;
      }
      _error = 'Sambungkan perangkat ke internet, lalu coba lagi.';
    } on Exception {
      _error = 'Belum bisa keluar dari akun. Coba lagi.';
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) => PopScope(
    canPop: !_busy,
    child: AbsorbPointer(
      absorbing: _busy,
      child: LearningScaffold(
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
            description: 'Profil, jawaban, dan XP tetap tersimpan di perangkat ini. Masuk lagi untuk melanjutkan.',
            icon: 'sync',
            color: AppColors.amber,
            background: AppColors.honey,
          ),
          if (_error != null)
            Semantics(
              liveRegion: true,
              child: Text(
                _error!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: AppColors.retry),
              ),
            ),
          ConfirmationActions(
            cancelLabel: 'Kembali ke pengaturan',
            confirmLabel: _busy ? 'Sebentar…' : 'Simpan dan keluar',
            onConfirm: _busy ? null : _signOut,
          ),
        ],
      ),
    ),
  );
}
