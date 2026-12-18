import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:rive/rive.dart' as rive;
import 'package:zhafir/shared/models/lesson_png.dart';

class IllustrationAsset extends StatelessWidget {
  const IllustrationAsset(this.asset, {super.key, this.label});

  final String asset;
  final String? label;

  static bool animationsEnabled(BuildContext context) =>
      !MediaQuery.disableAnimationsOf(context) && rive.RiveNative.isInitialized;

  @override
  Widget build(BuildContext context) {
    if (asset.startsWith(lessonPngPrefix)) {
      return Image.memory(
        lessonPngBytes(asset),
        fit: BoxFit.contain,
        semanticLabel: label,
        excludeFromSemantics: label == null,
      );
    }
    final stillAsset = asset.endsWith('-idle')
        ? asset.replaceFirst('-idle', '-ready')
        : asset;
    final still = SvgPicture.asset(
      'assets/$stillAsset.svg',
      excludeFromSemantics: true,
    );
    Widget art = still;
    if (asset.startsWith('characters/') && animationsEnabled(context)) {
      final parts = asset.substring('characters/'.length).split('-');
      final name = parts.first;
      final machine = switch (parts.last) {
        'idle' => 'Idle',
        'wave' => 'Welcome',
        'cheer' => 'Celebrate',
        'read' => 'Read',
        'think' => 'Think',
        'swing' => 'Swing',
        'jump' => 'Jump',
        'land' => 'Land',
        _ => null,
      };
      if (machine != null) {
        art = AspectRatio(
          aspectRatio: 1,
          child: _Mascot(name, machine, still, key: ValueKey(name)),
        );
      }
    }
    return label == null
        ? art
        : Semantics(image: true, label: label, child: art);
  }
}

class _Mascot extends StatefulWidget {
  const _Mascot(this.name, this.machine, this.still, {super.key});
  final String name;
  final String machine;
  final Widget still;

  @override
  State<_Mascot> createState() => _MascotState();
}

class _MascotState extends State<_Mascot> {
  late final loader = rive.FileLoader.fromAsset(
    'assets/rive/${widget.name}.riv',
    riveFactory: rive.Factory.rive,
  );

  @override
  void dispose() {
    loader.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => rive.RiveWidgetBuilder(
    fileLoader: loader,
    artboardSelector: switch (widget.machine) {
      'Idle' || 'Welcome' || 'Celebrate' => rive.ArtboardSelector.byDefault(),
      _ => rive.ArtboardSelector.byName(widget.machine),
    },
    stateMachineSelector: rive.StateMachineSelector.byName(widget.machine),
    builder: (context, state) => state is rive.RiveLoaded
        ? rive.RiveWidget(controller: state.controller)
        : widget.still,
  );
}
