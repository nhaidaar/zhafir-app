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
    this.radius = 22,
    this.padding = AppLayout.gap,
  });
  final VoidCallback onTap;
  final Widget child;
  final bool? selected;
  final double radius;
  final double padding;

  @override
  Widget build(BuildContext context) {
    final checked = selected == true;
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
          color: checked ? AppColors.blossom : AppColors.surface,
          shape: RoundedRectangleBorder(
            borderRadius: border,
            side: BorderSide(
              width: checked ? 2 : 1,
              color: checked ? AppColors.orchid : AppColors.divider,
            ),
          ),
          clipBehavior: Clip.antiAlias,
          child: InkWell(
            onTap: onTap,
            child: Stack(
              alignment: Alignment.center,
              children: [
                Padding(padding: EdgeInsets.all(padding), child: child),
                if (checked)
                  const Positioned(
                    top: 8,
                    right: 8,
                    child: CircleAvatar(
                      radius: 14,
                      backgroundColor: AppColors.orchid,
                      child: AppIcon(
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
