import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';

class ProgressMeter extends StatelessWidget {
  const ProgressMeter(
    this.completed,
    this.total, {
    super.key,
    this.background = AppColors.progressTrack,
  });
  final int completed, total;
  final Color background;

  @override
  Widget build(BuildContext context) => Container(
    height: 9,
    decoration: ShapeDecoration(
      shape: const StadiumBorder(),
      color: background,
    ),
    alignment: Alignment.centerLeft,
    child: FractionallySizedBox(
      heightFactor: 1,
      widthFactor: total == 0 ? 0 : completed / total,
      child: const DecoratedBox(
        decoration: ShapeDecoration(
          shape: StadiumBorder(),
          gradient: AppColors.progressFill,
        ),
      ),
    ),
  );
}
