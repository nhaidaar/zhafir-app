import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/utils/screen_size.dart';

import 'app_icon.dart';

class InfoCard extends StatelessWidget {
  const InfoCard({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    this.color = AppColors.success,
    this.background = AppColors.mint,
  });
  final String icon;
  final String title;
  final String description;
  final Color color;
  final Color background;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.all(context.shortScreen ? 12 : 20),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        spacing: AppLayout.gap,
        children: [
          CircleAvatar(
            backgroundColor: AppColors.surface,
            child: AppIcon(icon, color: color),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  title,
                  style:
                      (context.shortScreen ? text.titleSmall : text.labelLarge)!
                          .copyWith(color: color, fontWeight: FontWeight.w700),
                ),
                Text(
                  description,
                  style:
                      (context.shortScreen ? text.bodyMedium : text.bodyLarge)!
                          .copyWith(color: color),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
