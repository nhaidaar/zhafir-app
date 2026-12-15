import 'package:flutter/widgets.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';

class BeruHero extends StatelessWidget {
  const BeruHero(this.pose, this.x, this.y, this.size, {super.key, this.label});

  final String pose;
  final double x, y, size;
  final String? label;

  @override
  Widget build(BuildContext context) {
    final bear = IllustrationAsset('characters/beru-$pose', label: label);
    return Positioned(
      left: x,
      top: y,
      width: size,
      height: size,
      child: MediaQuery.disableAnimationsOf(context)
          ? bear
          : Hero(
              tag: BeruHero,
              transitionOnUserGestures: true,
              createRectTween: (begin, end) =>
                  RectTween(begin: begin, end: end),
              child: bear,
            ),
    );
  }
}
