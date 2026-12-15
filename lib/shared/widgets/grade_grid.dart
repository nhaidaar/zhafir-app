import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/utils/screen_size.dart';

import 'choice_card.dart';
import 'choice_grid.dart';

class GradeGrid extends StatelessWidget {
  const GradeGrid({super.key, required this.onChoose, this.current});
  final ValueChanged<int> onChoose;
  final int? current;

  static const _colors = [
    (AppColors.honey, AppColors.amber),
    (AppColors.lavender, AppColors.reward),
    (AppColors.sky, AppColors.ocean),
    (AppColors.mint, AppColors.success),
    (AppColors.outlinePressed, AppColors.primary),
    (AppColors.blossom, AppColors.plum),
  ];

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return ChoiceGrid(
      columns: 3,
      children: [
        for (final (index, (background, color)) in _colors.indexed)
          ChoiceCard(
            onTap: () => onChoose(index + 1),
            selected: current == null ? null : current == index + 1,
            checkOnly: true,
            radius: 24,
            child: Column(
              spacing: 8,
              mainAxisSize: MainAxisSize.min,
              children: [
                ExcludeSemantics(
                  child: CircleAvatar(
                    radius: context.shortScreen ? 22 : AppLayout.target / 2,
                    backgroundColor: background,
                    child: Text(
                      '${index + 1}',
                      style: text.headlineMedium!.copyWith(color: color),
                    ),
                  ),
                ),
                Text(
                  'Kelas ${index + 1}',
                  textAlign: TextAlign.center,
                  style: text.labelLarge,
                ),
              ],
            ),
          ),
      ],
    );
  }
}
