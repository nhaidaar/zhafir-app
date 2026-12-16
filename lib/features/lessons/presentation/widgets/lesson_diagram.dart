import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';

import 'lesson_scene.dart';

class LessonDiagram extends StatelessWidget {
  const LessonDiagram(
    this.level, {
    super.key,
    this.groups,
    required this.moves,
    required this.onMove,
    this.onAnswer,
    this.example = false,
  });

  final Level level;
  final int? groups;
  final int moves;
  final VoidCallback onMove;
  final ValueChanged<int>? onAnswer;
  final bool example;

  @override
  Widget build(BuildContext context) {
    final lesson = level.lesson!;
    switch (lesson.scene) {
      case LessonScene.village:
        return VillagePictures(onAnswer: onAnswer);
      case LessonScene.shareOranges:
        return OrangeSharing(rounds: moves, onShare: onMove);
      case LessonScene.rotation || LessonScene.quarters:
        return ChangingPicture(
          scene: lesson.scene!,
          changed: moves.isOdd,
          onTap: onMove,
        );
      case null:
        break;
    }
    final count = groups ?? lesson.groups;
    final artwork = count > 0
        ? List.filled(count, lesson.artwork.first)
        : lesson.artwork;
    final text = Theme.of(context).textTheme;
    final diagram = Container(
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
          else if (count == 4)
            for (var row = 0; row < 2; row++)
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                spacing: AppLayout.gap,
                children: [
                  for (var i = 0; i < 2; i++)
                    Flexible(
                      child: SizedBox.square(
                        dimension: context.tablet ? 128 : 88,
                        child: IllustrationAsset(artwork.first),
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
    if (count == 0) return diagram;
    return Semantics(
      image: true,
      label: '$count keranjang, masing-masing berisi ${lesson.perGroup} jeruk',
      child: diagram,
    );
  }
}
