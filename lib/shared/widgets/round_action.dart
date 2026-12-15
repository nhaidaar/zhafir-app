import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/theme/app_theme.dart';

import 'app_icon.dart';

class RoundAction extends StatelessWidget {
  const RoundAction({
    super.key,
    required this.icon,
    required this.label,
    required this.onTap,
    this.onLongPress,
  });
  final String icon;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) => DecoratedBox(
    decoration: const BoxDecoration(
      shape: BoxShape.circle,
      boxShadow: [AppTheme.bubble],
    ),
    child: IconButton(
      onPressed: onTap,
      onLongPress: onLongPress,
      tooltip: label,
      style: IconButton.styleFrom(
        fixedSize: const Size.square(AppLayout.target),
        backgroundColor: AppColors.surface,
      ),
      icon: AppIcon(icon),
    ),
  );
}
