import 'package:flutter/services.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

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
