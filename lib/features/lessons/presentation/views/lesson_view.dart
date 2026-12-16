import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/lesson_header.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

import '../view_models/lesson_controller.dart';
import '../widgets/lesson_diagram.dart';

class LessonView extends ConsumerWidget {
  const LessonView({
    super.key,
    required this.game,
    required this.number,
    required this.onPractice,
    required this.onExit,
  });
  final Adventure game;
  final int number;
  final VoidCallback onPractice;
  final VoidCallback onExit;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final provider = lessonProvider(game, number);
    final state = ref.watch(provider);
    final example = state.example;
    final level = game.path.levels[number - 1];
    final lesson = level.lesson!;
    final text = Theme.of(context).textTheme;
    final split =
        context.tablet &&
        MediaQuery.sizeOf(context).width >= 960 &&
        MediaQuery.orientationOf(context) == Orientation.landscape;
    final subject = [game.path.subject, ?game.path.topic?.name].join(' · ');
    final scene = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: context.shortScreen ? 12 : 24,
      children: [
        Heading(
          example && lesson.groups > 0 ? 'Kelompok yang sama' : level.title,
          start: split,
        ),
        LessonDiagram(
          level,
          example: example,
          moves: state.materialMoves,
          onMove: () => ref
              .read(provider.notifier)
              .save(materialMoves: state.materialMoves + 1),
        ),
      ],
    );
    final reading = Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: example ? AppColors.blossom : AppColors.surface,
        borderRadius: BorderRadius.circular(24),
        border: example ? null : Border.all(color: AppColors.divider),
        boxShadow: example ? null : const [AppTheme.bubble],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        spacing: 16,
        children: [
          Row(
            spacing: AppLayout.gap,
            children: [
              if (example)
                SizedBox.square(
                  dimension: 64,
                  child: IllustrationAsset(
                    'characters/${game.child.companion.name}-read',
                  ),
                )
              else
                const CircleAvatar(
                  backgroundColor: AppColors.lavender,
                  child: AppIcon('book', color: AppColors.reward),
                ),
              Expanded(
                child: Text(
                  example
                      ? (lesson.groups > 0 ? 'Ingat kelompoknya' : 'Contoh')
                      : subject,
                  style: text.labelLarge!.copyWith(
                    color: example ? AppColors.plum : AppColors.reward,
                  ),
                ),
              ),
            ],
          ),
          Text(
            example ? lesson.example : lesson.material,
            style: text.titleMedium,
          ),
          Text(
            'Materi ${example ? 2 : 1} dari 2',
            style: text.labelMedium!.copyWith(color: AppColors.textSecondary),
          ),
        ],
      ),
    );
    final next = PrimaryAction(
      example ? 'Coba latihan' : 'Lihat contoh',
      onTap: () {
        if (example) {
          onPractice();
        } else {
          ref.read(provider.notifier).save(example: true);
        }
      },
    );
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (popped, _) {
        if (!popped) {
          pauseLesson(context, onExit, number: number, title: level.title);
        }
      },
      child: LearningScaffold(
        contentKey: ValueKey(example),
        label: 'Materi',
        maxWidth: split ? 1080 : null,
        header: LessonHeader(
          number: number,
          title: level.title,
          onExit: onExit,
        ),
        sections: [
          if (split)
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppLayout.gutter,
              children: [
                Expanded(child: scene),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    spacing: 32,
                    children: [reading, next],
                  ),
                ),
              ],
            )
          else ...[
            scene,
            reading,
            next,
          ],
        ],
      ),
    );
  }
}
