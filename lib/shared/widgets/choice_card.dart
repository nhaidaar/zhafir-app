import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/theme/app_theme.dart';

import 'app_icon.dart';

class ChoiceCard extends StatelessWidget {
  const ChoiceCard({
    super.key,
    required this.onTap,
    required this.child,
    this.selected,
    this.checkOnly = false,
    this.enableFeedback = true,
    this.radius = 22,
    this.padding = AppLayout.gap,
  });
  final VoidCallback onTap;
  final Widget child;
  final bool? selected;
  final bool checkOnly;
  final bool enableFeedback;
  final double radius;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final checked = selected == true;
    final highlight = checked && !checkOnly;
    final border = BorderRadius.circular(radius);
    return Semantics(
      button: true,
      selected: selected,
      child: DecoratedBox(
        decoration: BoxDecoration(
          borderRadius: border,
          boxShadow: const [AppTheme.bubble],
        ),
        child: Material(
          color: highlight ? AppColors.blossom : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: border,
            side: BorderSide(
              width: highlight ? 2 : 1,
              color: highlight ? AppColors.orchid : AppColors.divider,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            enableFeedback: enableFeedback,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(padding: EdgeInsets.all(padding), child: child),
                if (checked)
                  Positioned(
                    top: 8,
                    right: 8,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: checkOnly
                          ? AppColors.success
                          : AppColors.orchid,
                      child: const AppIcon(
                        'done',
                        color: AppColors.surface,
                        size: 18,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
