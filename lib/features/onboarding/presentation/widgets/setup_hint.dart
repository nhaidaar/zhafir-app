import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/utils/screen_size.dart';

class SetupHint extends StatelessWidget {
  const SetupHint(this.label, {super.key, required this.bottom});
  final String label;
  final double bottom;

  @override
  Widget build(BuildContext context) => Padding(
    padding: EdgeInsets.only(bottom: context.shortScreen ? 0 : bottom),
    child: Text(
      label,
      textAlign: TextAlign.center,
      style: Theme.of(context).textTheme.bodyMedium!
          .copyWith(color: AppColors.textSecondary),
    ),
  );
}
