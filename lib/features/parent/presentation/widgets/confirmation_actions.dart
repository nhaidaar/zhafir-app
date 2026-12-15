import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

class ConfirmationActions extends StatelessWidget {
  const ConfirmationActions({
    super.key,
    this.cancelLabel = 'Batalkan',
    required this.confirmLabel,
    required this.onConfirm,
  });
  final String cancelLabel, confirmLabel;
  final VoidCallback? onConfirm;

  @override
  Widget build(BuildContext context) => Column(
    spacing: AppLayout.gap,
    crossAxisAlignment: CrossAxisAlignment.stretch,
    children: [
      PrimaryAction(cancelLabel, onTap: () => context.pop()),
      OutlinedButton(
        onPressed: onConfirm,
        child: Text(confirmLabel, textAlign: TextAlign.center),
      ),
    ],
  );
}
