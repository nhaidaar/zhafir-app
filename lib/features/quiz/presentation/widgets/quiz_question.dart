import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/core/utils/screen_size.dart';
import 'package:zhafir/shared/widgets/app_icon.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/info_card.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/meadow_illustration.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';
import 'package:zhafir/shared/widgets/round_action.dart';

import '../../domain/quiz.dart';
import '../view_models/quiz_controller.dart';
import '../view_models/quiz_state.dart';
import 'activity_input.dart';

class QuizQuestion extends StatelessWidget {
  const QuizQuestion({
    super.key,
    required this.state,
    required this.controller,
    required this.title,
    required this.friend,
  });
  final QuizState state;
  final QuizController controller;
  final String title, friend;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final size = MediaQuery.sizeOf(context);
    final wide = size.width >= 900 && size.height >= 600;
    final question = state.item.question;
    final quiz = state.attempt.quiz;
    final hint = state.phase == QuizPhase.hint;
    final prompt = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      spacing: 10,
      children: [
        Text(title, style: text.labelMedium!.copyWith(color: AppColors.reward)),
        Semantics(
          header: true,
          child: Text(
            question.prompt,
            style: context.tablet ? text.headlineMedium : text.titleLarge,
          ),
        ),
      ],
    );
    final List<Widget> actions;
    if (state.phase == QuizPhase.feedback) {
      final last = state.attempt.answers.last;
      final correct = last.verdict == Judgement.correct;
      actions = [
        InfoCard(
          icon: correct ? 'done' : 'replay',
          title: 'Jawabanmu',
          description: question.describe(last.input),
          color: correct ? AppColors.success : AppColors.retry,
          background: correct ? AppColors.mint : AppColors.lesson,
        ),
        _Coach(
          friend: friend,
          heading: correct ? 'Benar!' : 'Ayo kita pelajari',
          message: question.explanation,
          positive: correct,
        ),
        PrimaryAction(
          state.attempt.pending.isEmpty ? 'Lihat hasil' : 'Soal berikutnya',
          onTap: controller.next,
        ),
      ];
    } else if (hint) {
      actions = [
        _Coach(
          friend: friend,
          heading: 'Petunjuk',
          message: question.hint,
          positive: false,
        ),
        PrimaryAction('Coba sendiri', onTap: controller.closeHint),
      ];
    } else {
      final instant =
          !state.timedRound &&
          switch (question.type) {
            ActivityType.singleChoice ||
            ActivityType.imageChoice ||
            ActivityType.trueFalse => true,
            ActivityType.fillBlank => question.mode == BlankMode.bank,
            _ => false,
          };
      final instruction = switch (question.type) {
        ActivityType.multipleChoice => 'Pilih semua jawaban yang tepat.',
        ActivityType.counting => 'Ketuk lagi untuk membatalkan pilihan.',
        ActivityType.matching => 'Pilih pasangan dari atas ke bawah.',
        ActivityType.ordering => 'Ketuk satu per satu sesuai urutan.',
        ActivityType.fillBlank when question.mode == BlankMode.tiles =>
          'Ketuk huruf untuk menyusun kata.',
        ActivityType.fillBlank when question.mode != BlankMode.bank =>
          'Tulis jawaban di kotak.',
        _ => 'Pilih satu jawaban.',
      };
      actions = [
        ActivityInput(
          item: state.item,
          value: state.draft,
          onChanged: (input) {
            controller.change(input);
            if (instant) controller.submit();
          },
        ),
        if (wide || question.isSequence || state.item.choices.length >= 4)
          Container(
            padding: const EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: AppColors.lavender,
              borderRadius: BorderRadius.circular(18),
            ),
            child: Row(
              spacing: 12,
              children: [
                const AppIcon('hint', color: AppColors.reward),
                Expanded(
                  child: Text(
                    instruction,
                    style: text.bodyMedium!.copyWith(color: AppColors.reward),
                  ),
                ),
              ],
            ),
          )
        else
          _Coach(
            friend: friend,
            heading: instruction,
            message: quiz.hints
                ? 'Kalau masih bingung, lihat petunjuk, ya.'
                : 'Baca pelan-pelan, ya.',
          ),
        if (quiz.hints || !instant)
          Column(
            spacing: AppLayout.gap,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (!instant)
                FilledButton(
                  style: const ButtonStyle(enableFeedback: false),
                  onPressed:
                      question.canSubmit(state.draft) &&
                          state.draft.every(
                            (v) => v.length <= Question.maxAnswerLength,
                          )
                      ? controller.submit
                      : null,
                  child: Text(
                    state.timedRound ? 'Kirim jawaban' : 'Periksa jawaban',
                  ),
                ),
              if (quiz.hints)
                OutlinedButton(
                  onPressed: controller.hint,
                  child: const Text('Lihat petunjuk'),
                ),
            ],
          ),
      ];
    }

    return LearningScaffold(
      contentKey: ValueKey((state.index, state.phase)),
      maxWidth: wide ? 984 : null,
      label: 'Kuis',
      header: _QuizHeader(state: state, controller: controller),
      sections: wide
          ? [
              Row(
                spacing: 24,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: Column(
                      spacing: 32,
                      children: [
                        prompt,
                        if (state.phase == QuizPhase.question)
                          MeadowIllustration(
                            height: 216,
                            children: [
                              Art('$friend-idle', 74, 8, 200),
                              const Art('objects/sparkle', 46, 38, 28),
                            ],
                          ),
                      ],
                    ),
                  ),
                  Expanded(
                    child: Column(
                      spacing: 36,
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: actions,
                    ),
                  ),
                ],
              ),
            ]
          : [prompt, ...actions],
    );
  }
}

class _Coach extends StatelessWidget {
  const _Coach({
    required this.friend,
    required this.heading,
    required this.message,
    this.positive,
  });
  final String friend, heading, message;
  final bool? positive;
  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final (tone, ink, pose) = switch (positive) {
      null => (AppColors.blossom, AppColors.plum, 'idle'),
      true => (AppColors.mint, AppColors.success, 'cheer'),
      false => (AppColors.honey, AppColors.amber, 'think'),
    };
    return Semantics(
      liveRegion: positive != null,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: tone,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          spacing: AppLayout.gap,
          children: [
            SizedBox.square(
              dimension: 64,
              child: IllustrationAsset('$friend-$pose'),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                spacing: 4,
                children: [
                  Text(heading, style: text.labelLarge!.copyWith(color: ink)),
                  Text(message, style: text.bodyMedium!.copyWith(color: ink)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuizHeader extends StatelessWidget {
  const _QuizHeader({required this.state, required this.controller});
  final QuizState state;
  final QuizController controller;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final size = MediaQuery.sizeOf(context);
    final timed = state.secondsLeft > 0;
    final hint = state.phase == QuizPhase.hint;
    final compact =
        size.height - MediaQuery.viewInsetsOf(context).bottom < 440 ||
        MediaQuery.textScalerOf(context).scale(240) > size.width;
    final roomy =
        (size.width - MediaQuery.paddingOf(context).horizontal) >= 380 &&
        MediaQuery.textScalerOf(context).scale(16) <= 17;
    final tone = state.secondsLeft <= 10 ? AppColors.amber : AppColors.reward;

    Widget side(Widget child, Alignment alignment) => context.tablet && roomy
        ? Expanded(
            child: Align(alignment: alignment, child: child),
          )
        : child;
    final clock = Semantics(
      label: 'Sisa waktu ${state.secondsLeft} detik',
      excludeSemantics: true,
      child: Container(
        constraints: roomy
            ? const BoxConstraints(minWidth: 126, minHeight: 54)
            : null,
        padding: EdgeInsets.symmetric(
          horizontal: 12,
          vertical: compact ? 4 : 8,
        ),
        decoration: ShapeDecoration(
          shape: const StadiumBorder(),
          color: state.secondsLeft <= 10 ? AppColors.honey : AppColors.lavender,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          spacing: 8,
          children: [
            if (roomy) AppIcon('clock', size: 26, color: tone),
            Text(
              state.time,
              style: (roomy ? text.titleLarge : text.labelLarge)!.copyWith(
                color: tone,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
          ],
        ),
      ),
    );
    return Padding(
      padding: EdgeInsets.only(
        top: context.tablet && size.height >= 740 && size.height < 810 ? 32 : 0,
      ),
      child: Column(
        spacing: compact ? 8 : 22,
        children: [
          Row(
            spacing: roomy ? AppLayout.gap : 4,
            children: [
              side(
                RoundAction(
                  icon: hint
                      ? 'back'
                      : timed
                      ? 'pause'
                      : 'close',
                  label: hint ? 'Kembali' : 'Jeda',
                  onTap: hint ? controller.closeHint : controller.pause,
                ),
                Alignment.centerLeft,
              ),
              Expanded(
                child: Column(
                  spacing: 4,
                  children: [
                    if (!compact)
                      Text(
                        state.attempt.roundStart > 0
                            ? 'Perbaikan'
                            : timed
                            ? 'Kuis cepat'
                            : 'Kuis',
                        textAlign: TextAlign.center,
                        style: text.labelMedium!.copyWith(
                          color: AppColors.textSecondary,
                        ),
                      ),
                    Text(
                      compact
                          ? '${state.position} / ${state.total}'
                          : state.progress,
                      semanticsLabel: state.progress,
                      textAlign: TextAlign.center,
                      style: text.labelLarge,
                    ),
                  ],
                ),
              ),
              side(
                timed
                    ? clock
                    : const CircleAvatar(
                        radius: 28,
                        backgroundColor: AppColors.lavender,
                        child: Padding(
                          padding: EdgeInsets.all(7),
                          child: IllustrationAsset('objects/quiz'),
                        ),
                      ),
                Alignment.centerRight,
              ),
            ],
          ),
          Semantics(
            label: 'Kemajuan kuis',
            value: state.progress,
            child: Container(
              height: 10,
              alignment: Alignment.centerLeft,
              decoration: const ShapeDecoration(
                shape: StadiumBorder(),
                color: AppColors.progressTrack,
              ),
              child: AnimatedFractionallySizedBox(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppTheme.progressDuration,
                curve: Curves.easeOut,
                heightFactor: 1,
                widthFactor: state.position / state.total,
                child: const DecoratedBox(
                  decoration: ShapeDecoration(
                    shape: StadiumBorder(),
                    gradient: AppColors.progressFill,
                  ),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
