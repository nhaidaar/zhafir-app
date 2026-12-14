import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/utils/screen_size.dart';

class PrimaryAction extends StatelessWidget {
  const PrimaryAction(this.label, {super.key, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      minHeight: context.tablet ? 64 : AppLayout.target,
    ),
    child: FilledButton(
      clipBehavior: Clip.none,
      onPressed: onTap,
      child: Text(label, textAlign: TextAlign.center),
    ),
  );
}
