import 'dart:ui' show Size;

import 'package:flutter_test/flutter_test.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/shared/models/study_path.dart';

import 'route_tester.dart';

extension on WidgetTester {
  Future<void> simulate(String label) async {
    await longPress(find.byTooltip('Simulasikan tanpa internet'));
    await pumpAndSettle();
    await tapLabel(label);
  }

  Future<void> subjects({
    List<StudyPath>? paths,
    Map<String, Quiz>? banks,
  }) async {
    await launch(paths: paths, banks: banks);
    for (final label in [
      'Sudah punya akun',
      'Lanjutkan masuk',
      'Dara',
      'Aku siap!',
      'Simpan teman',
      'Selesai',
    ]) {
      await tapLabel(label);
    }
  }
}

void main() {
  setUpRouteTests();
  const StudyPath emptyMath = (
    id: 'b-mtk',
    subject: 'Matematika',
    grades: [3],
    revision: 0,
    art: 'sempoa',
    topic: null,
    levels: <Level>[],
  );

  testWidgets(
    'home still offers profiles and subjects when every map is empty',
    (tester) async {
      await tester.subjects(paths: [emptyMath]);
      await tester.tapLabel('Perjalananku');
      expect(find.text('Peta sedang disiapkan'), findsOneWidget);
      expect(find.text('Lanjutkan'), findsNothing);
      expect(find.byTooltip('Ruang orang tua'), findsOneWidget);
      await tester.tapLabel('Semua pelajaran');
      expect(find.text('Mau belajar apa?'), findsOneWidget);
    },
  );

  testWidgets(
    'a missing quiz bank offers another subject and keeps XP unchanged',
    (tester) async {
      await tester.subjects(banks: {});
      await tester.tapLabel('Matematika');
      await tester.finishOrangePractice();
      expect(find.text('Materi sedang diperbarui'), findsOneWidget);
      await tester.tapLabel('Kembali ke beranda');
      expect(find.text('0 XP'), findsOneWidget);
      await tester.tapLabel('Semua pelajaran');
      expect(find.text('Mau belajar apa?'), findsOneWidget);
    },
  );

  testWidgets('an empty map can be left from subject selection and progress', (
    tester,
  ) async {
    await tester.subjects(
      paths: [emptyMath, catalog.firstWhere((p) => p.id == 'b-bhs')],
    );
    await tester.tapLabel('Matematika');
    expect(find.text('Peta sedang disiapkan'), findsOneWidget);
    await tester.checkAccessibility();
    await tester.tapLabel('Pilih pelajaran lain');
    await tester.tapLabel('Perjalananku');
    expect(find.text('Sepeda Raka'), findsOneWidget);
    await tester.tapLabel('0 XP');
    await tester.tapLabel('Matematika');
    await tester.tapLabel('Kembali ke beranda');
    expect(find.text('Sepeda Raka'), findsOneWidget);
  });
  testWidgets(
    'unavailable content offers another subject or a parent handoff',
    (tester) async {
      await tester.subjects();
      await tester.tapLabel('Matematika');
      await tester.simulate('Materi tidak tersedia');
      expect(find.text('Materi sedang diperbarui'), findsOneWidget);
      await tester.checkAccessibility();
      await tester.tapLabel('Pilih pelajaran lain');
      await tester.tapLabel('Bahasa Indonesia');
      await tester.simulate('Versi belum mendukung');
      expect(find.text('Minta bantuan orang tua'), findsOneWidget);
      await tester.checkAccessibility();
      await tester.tapLabel('Panggil orang tua');
      await tester.tapLabel('Konfirmasi akses');
      await tester.tapLabel('Kembali belajar');
      await tester.tapLabel('Kembali ke beranda');
      expect(find.text('Sepeda Raka'), findsOneWidget);
    },
  );
  testWidgets(
    'expired access requires a fresh confirmation for the same child',
    (tester) async {
      await tester.subjects();
      await tester.tapLabel('Matematika');
      await tester.simulate('Akses orang tua berakhir');
      expect(find.textContaining('Waktu akses'), findsOneWidget);
      await tester.tapLabel('Kembali belajar');
      expect(find.text('Kebun jeruk'), findsOneWidget);
      await tester.simulate('Akses orang tua berakhir');
      await tester.tapLabel('Masuk lagi');
      await tester.tapLabel('Konfirmasi akses');
      expect(find.text('Ruang orang tua'), findsOneWidget);
      expect(find.text('Dara'), findsOneWidget);
      await tester.backOne();
      expect(find.text('Kebun jeruk'), findsOneWidget);
    },
  );
  testWidgets(
    'newer progress opens the next example without changing XP or previous answers',
    (tester) async {
      await tester.subjects(banks: shortMathQuizzes);
      await tester.tapLabel('Matematika');
      await tester.completeFirstLevel();
      await tester.simulate('Kemajuan di perangkat lain');
      expect(find.text('Sudah lebih jauh!'), findsOneWidget);
      await tester.checkAccessibility();
      await tester.tapLabel('Lanjut dari langkah terbaru');
      expect(find.text('Materi 2 dari 2'), findsOneWidget);
      expect(find.text('Berbagi rata'), findsOneWidget);
      await tester.backOne();
      await tester.tapLabel('Simpan dan keluar');
      await tester.tapLabel('35 XP');
      await tester.tapLabel('Riwayat kuis');
      await tester.tapLabel('Kebun jeruk');
      expect(find.text('Jawabanmu · 8 jeruk'), findsOneWidget);
    },
  );
  testWidgets(
    'compact landscape and enlarged text keep recovery actions reachable',
    (tester) async {
      await tester.subjects();
      await tester.tapLabel('Matematika');
      tester.view.physicalSize = const Size(320, 568);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      await tester.pumpAndSettle();
      await tester.simulate('Peta kosong');
      expect(find.text('Peta sedang disiapkan'), findsOneWidget);
      await tester.tapLabel('Kembali ke beranda');
      tester.view.physicalSize = const Size(568, 320);
      await tester.pumpAndSettle();
      await tester.simulate('Versi belum mendukung');
      await tester.tapLabel('Pilih pelajaran lain');
      expect(find.text('Mau belajar apa?'), findsOneWidget);
    },
  );
}
