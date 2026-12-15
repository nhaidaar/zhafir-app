import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

class ChangingPicture extends StatelessWidget {
  const ChangingPicture({
    super.key,
    required this.scene,
    required this.changed,
    required this.onTap,
  });
  final LessonScene scene;
  final bool changed;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final (asset, status, action) = switch ((scene, changed)) {
      (LessonScene.rotation, false) => ('bumi-siang', 'Siang', 'Putar Bumi'),
      (LessonScene.rotation, true) => ('bumi-malam', 'Malam', 'Putar Bumi'),
      (LessonScene.quarters, false) => (
        'kue-utuh',
        '1 kue utuh',
        'Ambil 1/4 kue',
      ),
      (LessonScene.quarters, true) => (
        'kue-sisa',
        'Tersisa 3/4 kue',
        'Kembalikan potongan',
      ),
      _ => throw StateError('Expected a two-state picture'),
    };
    return Column(
      spacing: AppLayout.gap,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Semantics(
          liveRegion: true,
          child: Text(
            status,
            style: Theme.of(context).textTheme.titleLarge,
            textAlign: TextAlign.center,
          ),
        ),
        GestureDetector(
          excludeFromSemantics: true,
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(24),
            child: AspectRatio(
              aspectRatio: 342 / 170,
              child: AnimatedSwitcher(
                duration: MediaQuery.disableAnimationsOf(context)
                    ? Duration.zero
                    : AppTheme.swapDuration,
                child: IllustrationAsset(
                  'subjects/$asset',
                  key: ValueKey(asset),
                ),
              ),
            ),
          ),
        ),
        OutlinedButton(
          onPressed: onTap,
          child: Text(action, textAlign: TextAlign.center),
        ),
      ],
    );
  }
}

class VillagePictures extends StatelessWidget {
  const VillagePictures({super.key, this.onAnswer});
  final ValueChanged<int>? onAnswer;

  @override
  Widget build(BuildContext context) {
    Widget area(String label, int answer) => Semantics(
      label: label,
      button: onAnswer != null,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onAnswer == null ? null : () => onAnswer!(answer),
      ),
    );
    return Row(
      spacing: AppLayout.gap,
      children: [
        for (final time in ['Dulu', 'Kini'])
          Expanded(
            child: Column(
              spacing: 8,
              children: [
                Text(time, style: Theme.of(context).textTheme.titleLarge),
                AspectRatio(
                  aspectRatio: 165 / 219,
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      IllustrationAsset(
                        'subjects/kampung-${time.toLowerCase()}',
                      ),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Expanded(child: area('$time, rumah biru', 1)),
                          LayoutBuilder(
                            builder: (context, constraints) => SizedBox(
                              height: (constraints.maxWidth * 62 / 165).clamp(
                                56,
                                200,
                              ),
                              child: area(
                                '$time, jalan ${time == 'Dulu' ? 'tanah' : 'aspal'}',
                                0,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class OrangeSharing extends StatelessWidget {
  const OrangeSharing({super.key, required this.rounds, required this.onShare});
  final int rounds;
  final VoidCallback onShare;

  @override
  Widget build(BuildContext context) {
    final left = 8 - rounds * 4;
    final columns = MediaQuery.textScalerOf(context).scale(14) > 16 ? 2 : 4;
    final text = Theme.of(context).textTheme;
    return Container(
      decoration: BoxDecoration(
        color: AppColors.sun,
        borderRadius: BorderRadius.circular(24),
      ),
      padding: const EdgeInsets.all(16),
      child: Column(
        spacing: AppLayout.gap,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Semantics(
            liveRegion: true,
            child: Text(
              left == 0 ? 'Semua jeruk sudah dibagikan!' : 'Sisa $left jeruk',
              style: text.titleLarge,
              textAlign: TextAlign.center,
            ),
          ),
          if (left > 0)
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < left; i++)
                  const Flexible(
                    child: SizedBox.square(
                      dimension: 40,
                      child: IllustrationAsset('subjects/jeruk'),
                    ),
                  ),
              ],
            ),
          for (var start = 1; start <= 4; start += columns)
            Row(
              spacing: 4,
              children: [
                for (int i = start; i < start + columns; i++)
                  Expanded(
                    child: Column(
                      children: [
                        ConstrainedBox(
                          constraints: const BoxConstraints(maxWidth: 128),
                          child: AspectRatio(
                            aspectRatio: 220 / 210,
                            child: IllustrationAsset(
                              rounds == 2
                                  ? 'subjects/keranjang'
                                  : 'subjects/keranjang-$rounds',
                            ),
                          ),
                        ),
                        Text(
                          'Teman $i',
                          semanticsLabel: 'Teman $i, $rounds jeruk',
                          textAlign: TextAlign.center,
                          style: text.labelMedium,
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          if (left > 0) PrimaryAction('Bagikan ke 4 teman', onTap: onShare),
        ],
      ),
    );
  }
}
