import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';

import 'app_icon.dart';
import 'choice_card.dart';
import 'learning_scaffold.dart';
import 'meadow_illustration.dart';
import 'primary_action.dart';
import 'round_action.dart';

class LessonHeader extends StatelessWidget {
  const LessonHeader({
    super.key,
    required this.number,
    required this.title,
    required this.onExit,
    this.practice = false,
  });

  final int number;
  final String title;
  final VoidCallback onExit;
  final bool practice;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      spacing: 20,
      children: [
        Row(
          children: [
            RoundAction(
              icon: 'close',
              label: 'Jeda',
              onTap: () => pauseLesson(
                context,
                onExit,
                number: number,
                title: title,
                practice: practice,
              ),
            ),
            Expanded(
              child: Column(
                spacing: 4,
                children: [
                  Text(
                    'Level $number',
                    style: text.labelMedium!.copyWith(
                      color: AppColors.textSecondary,
                    ),
                  ),
                  Text(practice ? 'Latihan' : 'Materi', style: text.labelLarge),
                ],
              ),
            ),
            Semantics(
              label: 'Level tersimpan di perangkat',
              child: const SizedBox.square(
                dimension: AppLayout.target,
                child: Center(
                  child: AppIcon(
                    'cloud-check',
                    size: 30,
                    color: AppColors.success,
                  ),
                ),
              ),
            ),
          ],
        ),
        Semantics(
          label: 'Tahap ${practice ? 2 : 1} dari 3',
          child: SizedBox(
            height: 12,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              spacing: AppLayout.gap,
              children: [
                for (var i = 0; i < 3; i++)
                  Expanded(
                    child: Container(
                      height: 9,
                      decoration: ShapeDecoration(
                        shape: const StadiumBorder(),
                        color: i <= (practice ? 1 : 0)
                            ? null
                            : AppColors.progressTrack,
                        gradient: i <= (practice ? 1 : 0)
                            ? AppColors.progressFill
                            : null,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

Future<void> pauseLesson(
  BuildContext context,
  VoidCallback onExit, {
  required int number,
  required String title,
  bool practice = false,
}) async {
  final leave = await showDialog<bool>(
    context: context,
    builder: (context) {
      final text = Theme.of(context).textTheme;
      void resume() => Navigator.pop(context, false);
      return LearningScaffold(
        label: 'Jeda',
        sections: [
          Column(
            spacing: 16,
            children: [
              const MeadowIllustration(
                height: 214,
                children: [
                  Art('objects/bird', 32, 110, 80),
                  Art('characters/beru-read', 76, 12, 198),
                ],
              ),
              Text(
                'Mau istirahat?',
                style: text.headlineMedium,
                textAlign: TextAlign.center,
              ),
              Text(
                'Kamu bisa melanjutkan dari sini saat kembali nanti.',
                style: text.bodyLarge,
                textAlign: TextAlign.center,
              ),
            ],
          ),
          ChoiceCard(
            onTap: resume,
            padding: 16,
            child: Row(
              spacing: AppLayout.gap,
              children: [
                const AppIcon('book', color: AppColors.reward),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(title, style: text.labelLarge),
                      Text(
                        'Level $number · ${practice ? 'Latihan' : 'Materi'}',
                        style: text.bodyMedium,
                      ),
                    ],
                  ),
                ),
                const AppIcon('next', color: AppColors.reward),
              ],
            ),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            spacing: AppLayout.gap,
            children: [
              PrimaryAction('Lanjut belajar', onTap: resume),
              OutlinedButton(
                onPressed: () => Navigator.pop(context, true),
                child: const Text('Simpan dan keluar'),
              ),
            ],
          ),
        ],
      );
    },
  );
  if (leave == true && context.mounted) onExit();
}
