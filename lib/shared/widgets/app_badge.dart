import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';

import 'app_icon.dart';
import 'illustration_asset.dart';

class AppBadge extends StatelessWidget {
  const AppBadge(
    this.label, {
    super.key,
    this.background = AppColors.lavender,
    this.color = AppColors.reward,
    this.inset = 16,
    this.icon,
  });

  const AppBadge.xp(int points, {Key? key, bool earned = false})
    : this(
        '$points XP',
        key: key,
        background: AppColors.honey,
        color: AppColors.amber,
        inset: earned ? 12 : 16,
        icon: earned
            ? const SizedBox.square(
                dimension: 22,
                child: IllustrationAsset('objects/medal'),
              )
            : const AppIcon('star', size: 20, color: AppColors.amber),
      );

  final String label;
  final Color background, color;
  final double inset;
  final Widget? icon;

  @override
  Widget build(BuildContext context) => Container(
    decoration: ShapeDecoration(
      shape: const StadiumBorder(),
      color: background,
    ),
    padding: EdgeInsets.symmetric(horizontal: inset, vertical: 8),
    child: Row(
      mainAxisSize: MainAxisSize.min,
      spacing: 8,
      children: [
        ?icon,
        Flexible(
          child: Text(
            label,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelMedium!
                .copyWith(color: color),
          ),
        ),
      ],
    ),
  );
}
