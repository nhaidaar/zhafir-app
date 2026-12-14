import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  for (final name in ['beru', 'rubi', 'bilu', 'luna']) {
    test('$name animation is bundled as a Rive file', () async {
      final bytes = await rootBundle.load('assets/rive/$name.riv');
      final file = String.fromCharCodes(
        bytes.buffer.asUint8List(bytes.offsetInBytes, bytes.lengthInBytes),
      );
      expect(file, startsWith('RIVE'));
      for (final motion in [
        'Idle',
        'Welcome',
        'Celebrate',
        'Swing',
        'Jump',
        'Land',
        'Read',
        'Think',
      ]) {
        expect(
          file.contains(motion),
          isTrue,
          reason: '$name is missing $motion',
        );
      }
    });
  }

  test(
    'all four companions have eight poses and every bundled SVG loads',
    () async {
      final manifest = await AssetManifest.loadFromAssetBundle(rootBundle);
      final assets = manifest
          .listAssets()
          .where((path) => path.startsWith('assets/') && path.endsWith('.svg'))
          .toSet();
      const poses = [
        'cheer',
        'jump',
        'land',
        'read',
        'ready',
        'swing',
        'think',
        'wave',
      ];
      for (final name in ['beru', 'rubi', 'bilu', 'luna']) {
        for (final pose in poses) {
          expect(assets, contains('assets/characters/$name-$pose.svg'));
        }
      }
      for (final path in assets) {
        final picture = await vg.loadPicture(SvgAssetLoader(path), null);
        picture.picture.dispose();
        expect(picture.size.isEmpty, isFalse, reason: path);
      }
    },
  );
}
