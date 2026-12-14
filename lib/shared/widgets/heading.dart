import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/utils/screen_size.dart';

class Heading extends StatelessWidget {
  const Heading(this.title, {super.key, this.description, this.start = false});
  final String title;
  final String? description;
  final bool start;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final alignment = start ? TextAlign.start : TextAlign.center;
    final tablet = context.tablet;
    final compact = context.shortScreen;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: compact ? 8 : AppLayout.gap,
      children: [
        Semantics(
          header: true,
          child: Text(
            title,
            textAlign: alignment,
            style: compact
                ? text.headlineSmall
                : tablet
                ? text.displaySmall
                : text.headlineMedium,
          ),
        ),
        if (description != null)
          Text(
            description!,
            textAlign: alignment,
            style:
                (compact
                        ? text.bodyMedium
                        : tablet
                        ? text.titleMedium
                        : text.bodyLarge)!
                    .copyWith(color: AppColors.textSecondary),
          ),
      ],
    );
  }
}
