import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';

class LevelBadge extends StatelessWidget {
  const LevelBadge(this.level, this.number, this.active, {super.key});
  final Level level;
  final int number, active;

  @override
  Widget build(BuildContext context) {
    final locked = number > active;
    final done = number < active;
    final state = locked
        ? 'locked'
        : done
        ? 'complete'
        : 'active';
    final art = IllustrationAsset('levels/${level.art}');
    return ExcludeSemantics(
      child: MediaQuery.withNoTextScaling(
        child: SizedBox.square(
          dimension: 82,
          child: Stack(
            alignment: Alignment.center,
            children: [
              IllustrationAsset('scenery/$state'),
              Positioned(
                top: 10,
                width: 42,
                height: 42,
                child: locked
                    ? ColorFiltered(
                        colorFilter: const ColorFilter.matrix([
                          .21,
                          .72,
                          .07,
                          0,
                          0,
                          .21,
                          .72,
                          .07,
                          0,
                          0,
                          .21,
                          .72,
                          .07,
                          0,
                          0,
                          0,
                          0,
                          0,
                          1,
                          0,
                        ]),
                        child: art,
                      )
                    : art,
              ),
              Positioned(
                top: 49,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 2,
                  ),
                  decoration: BoxDecoration(
                    color: locked
                        ? AppColors.textSecondary
                        : done
                        ? AppColors.success
                        : AppColors.reward,
                    borderRadius: BorderRadius.circular(24),
                    border: Border.all(width: 3, color: AppColors.surface),
                  ),
                  child: Row(
                    spacing: 3,
                    children: [
                      AppIcon(
                        locked
                            ? 'locked'
                            : done
                            ? 'done'
                            : 'play',
                        size: 14,
                        color: AppColors.surface,
                      ),
                      Text(
                        '$number',
                        style: Theme.of(context).textTheme.labelMedium!
                            .copyWith(color: AppColors.surface),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
