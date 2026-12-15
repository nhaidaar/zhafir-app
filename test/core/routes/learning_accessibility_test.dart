import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';

import 'route_tester.dart';

void main() {
  setUpRouteTests();
  for (final tablet in [false, true]) {
    testWidgets(
      '200% text and reduced motion through rewards on ${tablet ? "tablet" : "phone"}',
      (tester) async {
        tester.platformDispatcher.accessibilityFeaturesTestValue =
            const FakeAccessibilityFeatures(disableAnimations: true);
        addTearDown(
          tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
        );
        await tester.launch(
          size: tablet ? const Size(768, 1024) : const Size(320, 568),
          scale: 2,
          banks: shortMathQuizzes,
        );
        tester.view.padding = const FakeViewPadding(top: 32, bottom: 20);
        for (final label in [
          'Sudah punya akun',
          'Lanjutkan masuk',
          'Dara',
          tablet ? 'Berikan kepada anak' : 'Aku siap!',
          'Simpan teman',
          'Selesai',
          'Matematika',
          'Lanjutkan',
        ]) {
          await tester.tapLabel(label);
        }
        expect(find.text('Daftar level'), findsOneWidget);
        await tester.checkAccessibility();
        await tester.tapLabel('Kebun jeruk');
        await tester.tapLabel('Mulai belajar');
        await tester.checkAccessibility();
        await tester.tapLabel('Lihat contoh');
        if (tablet) {
          tester.view.physicalSize = const Size(1080, 768);
          await tester.pumpAndSettle();
        }
        await tester.tapLabel('Coba latihan');
        await tester.checkAccessibility();
        await tester.tapLabel('1');
        expect(
          tester.getSemantics(find.text('1')),
          isSemantics(
            label: 'Keranjang 1, 2 jeruk',
            isButton: true,
            isSelected: true,
            hasTapAction: true,
          ),
        );
        if (tablet) {
          tester.view.physicalSize = const Size(552, 768);
          await tester.pumpAndSettle();
        }
        expect(find.text('2 jeruk'), findsOneWidget);
        for (final label in ['2', '3', 'Pilih jawaban', '6 jeruk']) {
          await tester.tapLabel(label);
        }
        expect(
          find.bySemanticsLabel('4 keranjang, masing-masing berisi 2 jeruk'),
          findsOneWidget,
        );
        for (final label in ['8 jeruk', 'Lanjut ke kuis', 'Mulai kuis']) {
          await tester.tapLabel(label);
        }
        await tester.checkAccessibility();
        if (!tablet) {
          tester.view.physicalSize = const Size(568, 320);
          await tester.pumpAndSettle();
        }
        await tester.tapLabel('8 jeruk');
        tester.view.physicalSize = tablet
            ? const Size(1080, 768)
            : const Size(320, 568);
        await tester.pumpAndSettle();
        await tester.tapLabel('Lihat hasil');
        await tester.checkAccessibility();
        final art = tester
            .widgetList<IllustrationAsset>(find.byType(IllustrationAsset))
            .map((image) => image.asset);
        expect(art, containsAll(['characters/beru-ready', 'objects/medal']));
        await tester.tapLabel('Kembali ke peta');
        await tester.backOne();
        expect(find.text('35 XP'), findsOneWidget);
      },
    );
  }
}
