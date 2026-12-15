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
    this.value,
    this.color = AppColors.reward,
    this.background = AppColors.lavender,
  });

  final String title, description, icon;
  final VoidCallback onTap;
  final bool? value;
  final Color color, background;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final stacked =
        MediaQuery.sizeOf(context).width < 480 &&
        MediaQuery.textScalerOf(context).scale(16) > 21;
    final leading = CircleAvatar(
      radius: 26,
      backgroundColor: background,
      child: AppIcon(icon, color: color),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      spacing: 4,
      children: [
        Text(title, style: text.labelLarge),
        Text(
          description,
          style: text.bodyMedium!.copyWith(color: AppColors.textSecondary),
        ),
      ],
    );
    final trailing = value == null
        ? AppIcon('next', color: color)
        : Switch(
            value: value!,
            onChanged: (_) => onTap(),
            activeTrackColor: AppColors.success,
            inactiveTrackColor: AppColors.textSecondary,
            inactiveThumbColor: AppColors.surface,
            trackOutlineColor: const WidgetStatePropertyAll(Colors.transparent),
          );
    final card = ChoiceCard(
      onTap: onTap,
      padding: 16,
      child: stacked
          ? Column(
              spacing: AppLayout.gap,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [leading, trailing],
                ),
                details,
              ],
            )
          : ConstrainedBox(
              constraints: BoxConstraints(minHeight: value == null ? 52 : 68),
              child: Row(
                spacing: AppLayout.gap,
                children: [
                  leading,
                  Expanded(child: details),
                  trailing,
                ],
              ),
            ),
    );
    return value == null ? card : MergeSemantics(child: card);
  }
}
