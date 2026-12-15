import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';

class FamilyOption extends StatelessWidget {
  const FamilyOption({
    super.key,
    required this.title,
    required this.description,
    required this.icon,
    required this.onTap,
    this.color = AppColors.reward,
    this.background = AppColors.lavender,
  });

  final String title, description, icon;
  final VoidCallback onTap;
  final Color color, background;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ChoiceCard(
      onTap: onTap,
      padding: 16,
      child: Row(
        spacing: AppLayout.gap,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: background,
            child: AppIcon(icon, color: color),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(title, style: text.labelLarge),
                Text(
                  description,
                  style: text.bodyMedium!.copyWith(
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          AppIcon('next', color: color),
        ],
      ),
    );
  }
}
