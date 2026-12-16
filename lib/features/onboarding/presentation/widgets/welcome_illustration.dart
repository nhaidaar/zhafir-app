import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/core/theme/app_layout.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';

class WelcomeIllustration extends StatelessWidget {
  const WelcomeIllustration({
    super.key,
    required this.top,
    this.height,
    this.compact = false,
  });

  final double top;
  final double? height;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    final padding = MediaQuery.sizeOf(context).width >= 600
        ? AppLayout.tabletGutter
        : AppLayout.gutter;
    final brand = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SvgPicture.asset(
          'assets/objects/sparkle.svg',
          width: 28,
          excludeFromSemantics: true,
        ),
        const SizedBox(width: 9),
        Flexible(child: Text('Zhafir', style: text.titleLarge)),
      ],
    );
    final greeting = Container(
      constraints: BoxConstraints(minWidth: compact ? 0 : 218),
      decoration: const ShapeDecoration(
        shape: StadiumBorder(),
        color: AppColors.surface,
        shadows: [AppTheme.bubble],
      ),
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 14 : 20,
        vertical: compact ? 8 : 12,
      ),
      child: Text(
        'Halo, aku Beru!',
        textAlign: TextAlign.center,
        style: text.labelLarge,
      ),
    );
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: AppColors.sunrise),
      child: Column(
        // Paint the sky behind the greeting, even when the text wraps.
        verticalDirection: VerticalDirection.up,
        mainAxisSize: height == null ? MainAxisSize.max : MainAxisSize.min,
        children: [
          if (height == null)
            const Expanded(child: _Illustration())
          else
            SizedBox(
              height: math.max(168, height! - top - (compact ? 40 : 96)),
              child: const _Illustration(),
            ),
          SafeArea(
            top: false,
            bottom: false,
            minimum: EdgeInsets.fromLTRB(padding, top, padding, 0),
            child: compact
                ? SizedBox(
                    width: double.infinity,
                    child: Wrap(
                      alignment: WrapAlignment.spaceBetween,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      runSpacing: AppLayout.gap,
                      spacing: AppLayout.gap,
                      children: [brand, greeting],
                    ),
                  )
                : SizedBox(
                    width: double.infinity,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [brand, const SizedBox(height: 20), greeting],
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

class _Illustration extends StatelessWidget {
  const _Illustration();

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, bounds) {
        // Figma's art sits between the greeting at y=140 and sheet at y=472.
        final scale = math.min(bounds.maxWidth / 390, bounds.maxHeight / 332);
        final tight =
            scale < 0.97 || MediaQuery.textScalerOf(context).scale(17) > 18;
        final margin = (bounds.maxWidth - 390 * scale) / 2;
        double x(double left) => margin + left * scale;
        double y(double top) => bounds.maxHeight - (472 - top) * scale;
        Widget art(String asset, double left, double top, double width) =>
            Positioned(
              left: x(left),
              top: y(top),
              width: width * scale,
              child: IllustrationAsset(asset),
            );

        return Stack(
          clipBehavior: Clip.none,
          children: [
            Positioned(
              left: x(191),
              top: y(87),
              width: 187 * scale,
              height: 187 * scale,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.sun,
                  shape: BoxShape.circle,
                ),
              ),
            ),
            Positioned(
              left: -58 * scale,
              top: y(98),
              width: 195 * scale,
              child: SvgPicture.asset(
                'assets/objects/cloud.svg',
                excludeFromSemantics: true,
              ),
            ),
            Positioned(
              right: -51 * scale,
              top: y(57),
              width: 199 * scale,
              child: SvgPicture.asset(
                'assets/objects/cloud.svg',
                excludeFromSemantics: true,
              ),
            ),
            Positioned(
              left: 0,
              right: 0,
              top: y(279),
              height: 201 * scale,
              child: SvgPicture.asset(
                'assets/scenery/meadow.svg',
                fit: BoxFit.fill,
                excludeFromSemantics: true,
              ),
            ),
            art('subjects/globe', 238, tight ? 151 : 127, tight ? 98 : 109),
            art('subjects/sempoa', 264, 255, 90),
            art('subjects/cerita', 236, 354, 120),
            Positioned(
              left: x(46),
              top: y(436),
              width: 170 * scale,
              height: 20 * scale,
              child: const DecoratedBox(
                decoration: BoxDecoration(
                  color: AppColors.groundShadow,
                  borderRadius: BorderRadius.all(Radius.elliptical(850, 100)),
                ),
              ),
            ),
            Positioned(
              left: x(-21),
              top: y(159),
              width: 304 * scale,
              height: 304 * scale,
              child: const IllustrationAsset(
                'characters/beru-wave',
                label: 'Beru melambaikan tangan',
              ),
            ),
            if (!IllustrationAsset.animationsEnabled(context))
              art('objects/wave-marks', 21, 215, 43),
            if (!tight) art('objects/sparkle', 318, 110, 25),
            art('objects/sparkle', 225, 248, 18),
            art('objects/sparkle', 51, 365, 24),
          ],
        );
      },
    );
  }
}
