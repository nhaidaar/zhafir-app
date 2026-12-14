import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_layout.dart';

class ChoiceGrid extends StatelessWidget {
  const ChoiceGrid({
    super.key,
    required this.columns,
    required this.children,
    this.gap = AppLayout.gap,
  });
  final int columns;
  final List<Widget> children;
  final double gap;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, bounds) {
      final minWidth = MediaQuery.textScalerOf(context).scale(82);
      final count = ((bounds.maxWidth + gap) / (minWidth + gap)).floor().clamp(
        1,
        columns,
      );
      return Column(
        spacing: gap,
        children: [
          for (int row = 0; row < children.length; row += count)
            IntrinsicHeight(
              child: Row(
                spacing: gap,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (int i = row; i < row + count; i++)
                    Expanded(
                      child: i < children.length
                          ? children[i]
                          : const SizedBox.shrink(),
                    ),
                ],
              ),
            ),
        ],
      );
    },
  );
}
