import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';

class LessonDiagram extends StatelessWidget {
  const LessonDiagram(this.level, {super.key, this.example = false});

  final Level level;
  final bool example;

  @override
  Widget build(BuildContext context) {
    final lesson = level.lesson;
    final artwork = lesson.groups > 0
        ? List.filled(lesson.groups, lesson.artwork.first)
        : lesson.artwork;
    final text = Theme.of(context).textTheme;
    return Container(
      alignment: Alignment.center,
      constraints: BoxConstraints(
        minHeight: context.shortScreen
            ? 128
            : context.tablet
            ? 304
            : 222,
      ),
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.sun,
        borderRadius: BorderRadius.circular(24),
      ),
      child: Column(
        spacing: 16,
        children: [
          if (lesson.pattern.isNotEmpty)
            Row(
              spacing: AppLayout.gap,
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (final count in lesson.pattern)
                  Expanded(
                    child: Column(
                      children: [
                        for (var i = 0; i < count; i += 2)
                          Row(
                            mainAxisAlignment: MainAxisAlignment.center,
                            children: [
                              for (var j = i; j < i + 2 && j < count; j++)
                                Flexible(
                                  child: SizedBox.square(
                                    dimension: context.tablet ? 60 : 36,
                                    child: IllustrationAsset(artwork.first),
                                  ),
                                ),
                            ],
                          ),
                        Text('$count', style: text.titleLarge),
                      ],
                    ),
                  ),
              ],
            )
          else
            SizedBox(
              height: context.shortScreen
                  ? 88
                  : context.tablet
                  ? 188
                  : 128,
              child: Row(
                spacing: AppLayout.gap,
                children: [
                  for (final key in artwork)
                    Expanded(child: IllustrationAsset(key)),
                ],
              ),
            ),
          if (example && lesson.groups > 0) ...[
            Text(
              List.filled(lesson.groups, lesson.perGroup).join('  +  '),
              style: text.headlineMedium!.copyWith(color: AppColors.amber),
              textAlign: TextAlign.center,
            ),
            Text(
              '${lesson.groups} kelompok berisi ${lesson.perGroup} jeruk',
              style: text.labelLarge!.copyWith(color: AppColors.amber),
              textAlign: TextAlign.center,
            ),
          ],
        ],
      ),
    );
  }
}
