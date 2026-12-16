import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_controller.dart';
import 'package:zhafir/features/lessons/presentation/widgets/lesson_diagram.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/choice_card.dart';
import 'package:zhafir/shared/widgets/heading.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/lesson_header.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

class PracticeView extends ConsumerWidget {
  const PracticeView({
    super.key,
    required this.game,
    required this.number,
    required this.onExit,
    required this.onQuiz,
    this.exitLabel = 'Kembali ke peta',
    required this.onReadMaterial,
  });

  final Adventure game;
  final int number;
  final String exitLabel;
  final VoidCallback onExit, onQuiz;
  final VoidCallback onReadMaterial;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final level = game.path.levels[number - 1];
    final lesson = level.lesson!;
    final provider = lessonProvider(game, number);
    final state = ref.watch(provider);
    final save = ref.read(provider.notifier).save;
    final text = Theme.of(context).textTheme;
    final friend = 'characters/${game.child.companion.name}';
    final step = lesson.practice[state.step];
    final readyToAnswer = switch (lesson.scene) {
      LessonScene.shareOranges => state.practiceMoves == 2,
      LessonScene.rotation || LessonScene.quarters => state.practiceMoves > 0,
      _ => true,
    };
    final counting = lesson.groups > 0 && !state.choosing;
    final ready = state.counted.length == lesson.groups;

    Widget countingHint() => Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.blossom,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        spacing: AppLayout.gap,
        children: [
          SizedBox.square(
            dimension: 64,
            child: IllustrationAsset('$friend-idle'),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: 4,
              children: [
                Text(
                  ready ? 'Semua sudah dihitung!' : 'Mulai dari mana saja',
                  style: text.labelLarge!.copyWith(color: AppColors.plum),
                ),
                Text(
                  'Setiap keranjang berisi ${lesson.perGroup} jeruk.',
                  style: text.bodyMedium!.copyWith(color: AppColors.plum),
                ),
              ],
            ),
          ),
        ],
      ),
    );

    void answer(int index) {
      if (index != step.correctIndex) {
        save(retry: true);
      } else if (state.step + 1 < lesson.practice.length) {
        save(step: state.step + 1, practiceMoves: 0);
      } else {
        save(success: true);
      }
    }

    final List<Widget> sections;
    if (state.success || state.retry) {
      final done = state.success;
      sections = [
        MeadowIllustration(
          height: 200,
          sky: AppColors.mint,
          children: [
            Art(done ? '$friend-cheer' : '$friend-think', 78, 4, 186),
            const Art('objects/sparkle', 46, 50, 34),
            const Art('objects/sparkle', 264, 22, 24),
          ],
        ),
        Heading(done ? 'Latihan selesai!' : 'Coba sekali lagi, yuk!'),
        InfoCard(
          icon: done ? 'done' : 'hint',
          title: done ? 'Begini caranya' : 'Ingat contohnya',
          description: done
              ? step.explanation
              : state.step == 0
              ? lesson.example
              : step.hint,
          background: done ? AppColors.mint : AppColors.lavender,
          color: done ? AppColors.success : AppColors.reward,
        ),
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          spacing: AppLayout.gap,
          children: [
            PrimaryAction(
              done ? 'Lanjut ke kuis' : 'Coba lagi',
              onTap: done ? onQuiz : () => save(retry: false),
            ),
            OutlinedButton(
              onPressed: () {
                if (done) {
                  save(
                    step: 0,
                    practiceMoves: 0,
                    success: false,
                    counted: {},
                    choosing: false,
                  );
                } else {
                  save(retry: false);
                  onReadMaterial();
                }
              },
              child: Text(done ? 'Coba sekali lagi' : 'Baca materi'),
            ),
            if (done)
              TextButton(
                style: TextButton.styleFrom(minimumSize: const Size(56, 56)),
                onPressed: onExit,
                child: Text(exitLabel, textAlign: TextAlign.center),
              ),
          ],
        ),
      ];
    } else if (counting) {
      sections = [
        const Heading(
          'Ketuk tiap keranjang',
          description: 'Berapa jumlah semua jeruk?',
        ),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.sun,
            borderRadius: BorderRadius.circular(24),
          ),
          child: Column(
            spacing: 20,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Row(
                spacing: AppLayout.gap,
                children: [
                  for (int i = 1; i <= lesson.groups; i++)
                    Expanded(
                      child: ChoiceCard(
                        padding: 4,
                        selected: state.counted.contains(i),
                        onTap: () => save(counted: {...state.counted, i}),
                        child: Column(
                          spacing: 6,
                          children: [
                            AspectRatio(
                              aspectRatio: 1,
                              child: IllustrationAsset(lesson.artwork.first),
                            ),
                            Text(
                              '$i',
                              semanticsLabel:
                                  'Keranjang $i, ${lesson.perGroup} jeruk',
                              style: text.labelLarge,
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
              Semantics(
                liveRegion: true,
                child: Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: AppColors.surface,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Text('Sudah dihitung', style: text.bodyMedium),
                      Text(
                        '${state.counted.length * lesson.perGroup} jeruk',
                        style: text.headlineMedium!.copyWith(
                          color: AppColors.amber,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
        countingHint(),
        FilledButton(
          onPressed: ready ? () => save(choosing: true) : null,
          child: Text(ready ? 'Pilih jawaban' : 'Hitung semua dulu'),
        ),
      ];
    } else {
      sections = [
        Heading(
          step.prompt,
          description: lesson.practice.length > 1
              ? 'Latihan ${state.step + 1} dari ${lesson.practice.length}'
              : null,
        ),
        LessonDiagram(
          level,
          groups: step.groups,
          moves: state.practiceMoves,
          onMove: () => save(practiceMoves: state.practiceMoves + 1),
          onAnswer: answer,
        ),
        if (lesson.scene == LessonScene.village)
          const Text(
            'Ketuk gambar atau pilih jawaban.',
            textAlign: TextAlign.center,
          ),
        if (readyToAnswer)
          Column(
            spacing: AppLayout.gap,
            children: [
              for (final (i, choice) in step.choices.indexed)
                ChoiceCard(
                  onTap: () => answer(i),
                  child: Row(
                    spacing: AppLayout.gap,
                    children: [
                      CircleAvatar(
                        backgroundColor: AppColors.lavender,
                        child: Text(
                          String.fromCharCode(65 + i),
                          style: text.titleLarge!.copyWith(
                            color: AppColors.reward,
                          ),
                        ),
                      ),
                      Expanded(child: Text(choice, style: text.labelLarge)),
                    ],
                  ),
                ),
            ],
          ),
        ExpansionTile(
          trailing: const AppIcon('hint', color: AppColors.plum),
          leading: SizedBox.square(
            dimension: 48,
            child: IllustrationAsset('$friend-idle'),
          ),
          backgroundColor: AppColors.blossom,
          collapsedBackgroundColor: AppColors.blossom,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          collapsedShape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: Text(
            'Lihat petunjuk',
            style: text.labelLarge!.copyWith(color: AppColors.plum),
          ),
          subtitle: const Text('Kamu boleh mencoba lagi.'),
          childrenPadding: const EdgeInsets.all(16),
          children: [
            Text(
              !readyToAnswer ? lesson.example : step.hint,
              style: text.bodyLarge,
            ),
          ],
        ),
      ];
    }

    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) {
          pauseLesson(
            context,
            onExit,
            number: number,
            title: level.title,
            practice: true,
          );
        }
      },
      child: LearningScaffold(
        contentKey: ValueKey((
          state.success,
          state.retry,
          counting,
          state.step,
        )),
        label: 'Latihan',
        header: LessonHeader(
          number: number,
          title: level.title,
          onExit: onExit,
          practice: true,
        ),
        sections: sections,
      ),
    );
  }
}
