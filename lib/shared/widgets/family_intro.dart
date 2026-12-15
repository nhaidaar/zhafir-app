import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';

import 'beru_hero.dart';

class FamilyIntro extends StatelessWidget {
  const FamilyIntro({
    super.key,
    required this.title,
    required this.description,
    this.sky,
    this.height = 234,
    this.pose = 'ready',
    this.icon = 'family',
  });
  final String title;
  final String description;
  final Color? sky;
  final double height;
  final String pose;
  final String icon;

  @override
  Widget build(BuildContext context) => Column(
    spacing: context.shortScreen ? AppLayout.gap : AppLayout.gutter,
    children: [
      ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 460),
        child: MeadowIllustration(
          height: height,
          sky: sky,
          sun: sky == null ? AppColors.sun : AppColors.honey,
          children: [
            BeruHero(pose, 26, height - 176, 166),
            Positioned(
              left: 202,
              top: height * .15,
              child: DecoratedBox(
                decoration: const BoxDecoration(
                  shape: BoxShape.circle,
                  color: AppColors.surface,
                  boxShadow: [AppTheme.bubble],
                ),
                child: SizedBox.square(
                  dimension: 96,
                  child: Center(
                    child: AppIcon(icon, size: 56, color: AppColors.reward),
                  ),
                ),
              ),
            ),
            Art('objects/sparkle', 181, height * .2, 18),
            Art('objects/sparkle', 291, height * .48, 21),
          ],
        ),
      ),
      Heading(title, description: description),
    ],
  );
}
