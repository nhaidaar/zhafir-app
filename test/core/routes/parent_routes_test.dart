import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';

import 'route_tester.dart';

extension on WidgetTester {
  Future<void> journey({
    Size size = const Size(390, 844),
    double scale = 1,
  }) async {
    await launch(
      size: size,
      scale: scale,
      banks: {
        ...quizzes,
        'b-mtk-1': Quiz(
          questions: quizzes['b-mtk-1']!.questions,
          count: 1,
          shuffle: false,
        ),
      },
    );
    for (final label in [
      'Sudah punya akun',
      'Lanjutkan masuk',
      'Dara',
      size.shortestSide >= 600 ? 'Berikan kepada anak' : 'Aku siap!',
      'Simpan teman',
      'Selesai',
      'Matematika',
    ]) {
      await tapLabel(label);
    }
  }

  Future<void> openParentGate() async {
    await tap(find.byTooltip('Ruang orang tua'));
    await pumpAndSettle();
    expect(find.text('Panggil orang tua, ya'), findsOneWidget);
  }

  Future<void> enterParentArea() async {
    await openParentGate();
    await tapLabel('Konfirmasi akses');
  }

  Future<void> completeFirstLevel() async {
    for (final action in [
      'Lanjutkan',
      'Mulai level 1',
      'Mulai belajar',
      'Lihat contoh',
      'Coba latihan',
      '1',
      '2',
      '3',
      'Pilih jawaban',
      '6 jeruk',
      'Lanjut ke kuis',
      'Mulai kuis',
      '8 jeruk',
      'Lihat hasil',
      'Kembali ke peta',
    ]) {
      await tapLabel(action);
    }
    await backOne();
    expect(find.text('35 XP'), findsOneWidget);
  }
}

void main() {
  setUpRouteTests();

  testWidgets(
    'parent progress shows the last opened level and keeps grade records separate',
    (tester) async {
      await tester.journey();
      await tester.enterParentArea();
      await tester.tapLabel('Kemajuan belajar');
      expect(find.text('0 dari 10'), findsOneWidget);
      expect(find.text('Belum ada level yang dibuka.'), findsOneWidget);
      await tester.tapLabel('Kembali');
      await tester.tapLabel('Kembali belajar');
      await tester.completeFirstLevel();
      await tester.enterParentArea();
      expect(find.text('35 XP'), findsOneWidget);
      await tester.tapLabel('Kemajuan belajar');
      expect(find.text('35'), findsOneWidget);
      expect(find.text('1 dari 10'), findsOneWidget);
      expect(find.text('Kebun jeruk'), findsOneWidget);
      expect(find.text('Level 1  ·  Selesai'), findsOneWidget);
      await tester.backOne();
      await tester.tapLabel('Ubah kelas');
      await tester.tapLabel('Kelas 4');
      await tester.tapLabel('Kemajuan belajar');
      expect(find.text('35'), findsOneWidget);
      expect(find.text('0 dari 17'), findsOneWidget);
      expect(find.text('Belum ada level yang dibuka.'), findsOneWidget);
      await tester.backOne();
      await tester.tapLabel('Ubah kelas');
      await tester.tapLabel('Kelas 3');
      await tester.tapLabel('Kembali belajar');
      expect(find.text('Berbagi rata'), findsOneWidget);
      await tester.tapLabel('Level tersimpan');
      expect(find.text('Kebun jeruk'), findsOneWidget);
    },
  );

  testWidgets(
    'only the confirmed child changes name and grade on the journey and subject list',
    (tester) async {
      await tester.journey();
      await tester.enterParentArea();
      await tester.tapLabel('Ubah nama');
      await tester.tapLabel('Ubah nama');
      await tester.enterText(find.byType(TextField), 'Nala');
      await tester.tapLabel('Simpan nama');
      expect(find.text('Nala'), findsOneWidget);
      await tester.tapLabel('Ubah kelas');
      await tester.tapLabel('Tetap di kelas ini');
      expect(find.text('Kelas 3'), findsOneWidget);
      await tester.tapLabel('Ubah kelas');
      await tester.tapLabel('Kelas 1');
      expect(find.text('Kelas 1'), findsOneWidget);
      await tester.tapLabel('Kembali belajar');
      expect(find.text('Nala'), findsOneWidget);
      expect(find.text('Jeruk bertambah'), findsOneWidget);
      await tester.tapLabel('Semua pelajaran');
      expect(find.text('IPAS'), findsNothing);
      await tester.tapLabel('Perjalananku');
      await tester.enterParentArea();
      await tester.tapLabel('Ubah kelas');
      await tester.tapLabel('Kelas 3');
      await tester.backOne();
      expect(find.text('Kebun jeruk'), findsOneWidget);
      await tester.tapLabel('Nala');
      expect(find.text('Bima'), findsOneWidget);
      expect(find.text('Kelas 1'), findsOneWidget);
      expect(find.text('Kelas 3'), findsOneWidget);
    },
  );

  testWidgets('siblings can switch without access to profile management', (
    tester,
  ) async {
    await tester.journey();
    await tester.tapLabel('Dara');
    expect(find.text('Siapa yang belajar?'), findsOneWidget);
    expect(find.text('Tambah profil'), findsNothing);
    expect(find.byTooltip('Kelola profil'), findsNothing);
    await tester.tapLabel('Bima');
    expect(find.text('Kelas 1'), findsOneWidget);
    await tester.tapLabel('Bima');
    expect(find.text('Ubah nama anak'), findsNothing);
    await tester.backOne();
    await tester.backOne();
    expect(find.text('Kebun jeruk'), findsOneWidget);
    await tester.enterParentArea();
    await tester.tapLabel('Pilih profil lain');
    expect(find.text('Tambah profil'), findsOneWidget);
    expect(find.byTooltip('Kelola profil'), findsOneWidget);
  });

  testWidgets(
    'parents confirm on every visit and can return to the same journey',
    (tester) async {
      await tester.journey();
      await tester.openParentGate();
      await tester.tapLabel('Kembali belajar');
      expect(find.text('Kebun jeruk'), findsOneWidget);
      await tester.openParentGate();
      await tester.tapLabel('Konfirmasi akses');
      expect(find.text('Ruang orang tua'), findsOneWidget);
      expect(find.text('Dara'), findsOneWidget);
      expect(find.text('0 XP'), findsOneWidget);
      await tester.backOne();
      expect(find.text('Perjalananku'), findsOneWidget);
      await tester.openParentGate();
      await tester.backOne();
      expect(find.text('Kebun jeruk'), findsOneWidget);
      final router = GoRouter.of(tester.element(find.text('Perjalananku')));
      router.go('/family');
      await tester.pumpAndSettle();
      expect(find.text('Masuk sebagai orang tua'), findsOneWidget);
      expect(find.text('Dara'), findsNothing);
    },
  );
}
