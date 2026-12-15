import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';

class ProgressItem extends StatelessWidget {
  const ProgressItem({
    super.key,
    required this.art,
    required this.background,
    required this.title,
    required this.description,
    required this.trailing,
    this.locked = false,
    this.meter,
  });

  final String art, title, description;
  final Color background;
  final Widget trailing;
  final Widget? meter;
  final bool locked;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final icon = Container(
      width: 52,
      height: 52,
      padding: const EdgeInsets.all(6),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Opacity(opacity: locked ? .56 : 1, child: IllustrationAsset(art)),
    );
    final details = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: text.labelLarge),
        const SizedBox(height: 4),
        Text(
          description,
          style: text.bodyMedium!.copyWith(color: AppColors.textSecondary),
        ),
        if (meter != null) const SizedBox(height: 8),
        ?meter,
      ],
    );
    if (MediaQuery.sizeOf(context).width < 480 &&
        MediaQuery.textScalerOf(context).scale(16) > 21) {
      return Column(
        spacing: AppLayout.gap,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [icon, trailing],
          ),
          details,
        ],
      );
    }
    return Row(
      spacing: AppLayout.gap,
      children: [
        icon,
        Expanded(child: details),
        trailing,
      ],
    );
  }
}
