import 'dart:math' as math;

import 'package:flutter_svg/flutter_svg.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_colors.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';

/// Positions are local to the illustration, independent of the screen size.
class MeadowIllustration extends StatelessWidget {
  const MeadowIllustration({
    super.key,
    required this.height,
    required this.children,
    this.width = 342,
    this.sky,
    this.sun = AppColors.sun,
    this.radius = 28,
    this.cloudDrop = 0,
  });
  final double width;
  final double height;
  final Color? sky;
  final Color sun;
  final double radius;
  final double cloudDrop;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final screen = MediaQuery.sizeOf(context);
    final limit = screen.height < 700
        ? (screen.height * .21).clamp(100.0, 150.0)
        : double.infinity;
    return LayoutBuilder(
      builder: (context, bounds) {
        // Widen the scenery to keep the characters visible on short screens.
        final canvas = math.max(
          width,
          bounds.maxWidth * height / math.min(limit, bounds.maxHeight),
        );
        final diameter = (height * .8).clamp(120.0, width * .48);
        return ClipRRect(
          borderRadius: BorderRadius.circular(radius),
          child: AspectRatio(
            aspectRatio: canvas / height,
            child: FittedBox(
              child: Container(
                width: canvas,
                height: height,
                decoration: BoxDecoration(
                  color: sky,
                  gradient: sky == null ? AppColors.sunrise : null,
                ),
                child: Stack(
                  children: [
                    Positioned(
                      right: canvas * .03,
                      top: height * .17 - diameter * .24,
                      child: Container(
                        width: diameter,
                        height: diameter,
                        decoration: BoxDecoration(
                          color: sun,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ),
                    Art(
                      'objects/cloud',
                      -width * .15,
                      height * .19 + cloudDrop,
                      width * .5,
                    ),
                    Art(
                      'objects/cloud',
                      canvas - width * .38,
                      height * .11 + cloudDrop,
                      width * .51,
                    ),
                    Positioned(
                      left: 0,
                      right: 0,
                      bottom: 0,
                      child: SvgPicture.asset(
                        'assets/scenery/meadow.svg',
                        width: canvas,
                        height: math.min(canvas * 201 / 390, height * 1.6),
                        fit: BoxFit.fill,
                        excludeFromSemantics: true,
                      ),
                    ),
                    Center(
                      child: SizedBox(
                        width: width,
                        height: height,
                        child: Stack(children: children),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

class Art extends StatelessWidget {
  const Art(this.asset, this.x, this.y, this.width, {super.key});
  final String asset;
  final double x, y, width;
  @override
  Widget build(BuildContext context) => Positioned(
    left: x,
    top: y,
    width: width,
    child: IllustrationAsset(asset),
  );
}
