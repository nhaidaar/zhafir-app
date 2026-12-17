import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import 'route_tester.dart';

extension on WidgetTester {
  Future<void> journey() async {
    await launch(banks: shortMathQuizzes);
    await signInDara('Matematika');
  }

  Future<void> signInDara(String destination) async {
    for (final label in [
      'Sudah punya akun',
      'Lanjutkan masuk',
      'Dara',
      'Aku siap!',
      'Simpan teman',
      'Selesai',
      destination,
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

  Future<void> familySettings() async {
    await enterParentArea();
    await tapLabel('Pengaturan keluarga');
  }
}

void main() {
  setUpRouteTests();

  const click = 'SystemSoundType.click';
  const pulse = 'HapticFeedbackType.lightImpact';

  testWidgets('only unsynced work blocks family sign-out until sync finishes', (
    tester,
  ) async {
    await tester.journey();
    for (final label in ['Lanjutkan', 'Mulai level 1', 'Mulai belajar']) {
      await tester.tapLabel(label);
    }
    await tester.backOne();
    await tester.tapLabel('Simpan dan keluar');
    await tester.backOne();
    Future<void> signOut() async {
      await tester.familySettings();
      await tester.tapLabel('Keluar dari akun');
    }

    await tester.tap(find.byTooltip('Simulasikan tanpa internet'));
    await tester.pumpAndSettle();
    await signOut();
    expect(find.text('Keluar dari akun?'), findsOneWidget);
    await tester.tapLabel('Kembali ke pengaturan');
    await tester.tapLabel('Selesai');
    await tester.tapLabel('Kembali belajar');
    await tester.tapLabel('Level tersimpan');
    await tester.tapLabel('Kebun jeruk');
    await tester.tapLabel('Lihat contoh');
    await tester.backOne();
    await tester.tapLabel('Simpan dan keluar');
    await tester.backOne();
    await signOut();
    expect(find.text('Simpan kemajuan dulu'), findsOneWidget);
    expect(find.text('Simpan dan keluar'), findsNothing);
    await tester.checkAccessibility();
    await tester.tapLabel('Kembali belajar');
    await tester.tap(find.byTooltip('Simulasikan internet kembali'));
    await tester.pumpAndSettle();
    await tester.pump(const Duration(seconds: 3));
    await signOut();
    await tester.tapLabel('Simpan dan keluar');
    expect(find.text('Mulai bersama'), findsOneWidget);
  });

  testWidgets(
    'an offline quiz answer protects the whole family after switching children',
    (tester) async {
      await tester.journey();
      final cues = tester.watchFeedback();
      await tester.finishOrangePractice();
      await tester.tapLabel('Mulai kuis');
      await tester.backOne();
      await tester.tapLabel('Simpan dan keluar');
      await tester.backOne();
      await tester.tap(find.byTooltip('Simulasikan tanpa internet'));
      await tester.pumpAndSettle();
      for (final label in [
        'Level tersimpan',
        'Kebun jeruk',
        'Lanjutkan kuis',
      ]) {
        await tester.tapLabel(label);
      }
      expect(cues, isEmpty);
      await tester.tapLabel('8 jeruk');
      expect(cues, [click, pulse]);
      await tester.tapLabel('Lihat hasil');
      await tester.tapLabel('Kembali ke level tersimpan');
      await tester.backOne();
      expect(find.text('35 XP'), findsOneWidget);
      for (final label in [
        'Dara',
        'Bima',
        'Aku siap!',
        'Simpan teman',
        'Selesai',
        'Perjalananku',
      ]) {
        await tester.tapLabel(label);
      }
      expect(find.text('0 XP'), findsOneWidget);
      await tester.familySettings();
      await tester.tapLabel('Keluar dari akun');
      expect(find.text('Simpan kemajuan dulu'), findsOneWidget);
      await tester.tapLabel('Kembali ke pengaturan');
      expect(find.text('Pengaturan keluarga'), findsOneWidget);
      expect(cues, [click, pulse]);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

  testWidgets('family screens have accessible labels, targets and contrast', (
    tester,
  ) async {
    await tester.journey();
    await tester.checkAccessibility();
    await tester.openParentGate();
    await tester.checkAccessibility();
    for (final action in [
      'Konfirmasi akses',
      'Kemajuan belajar',
      'Kembali',
      'Ubah kelas',
      'Tetap di kelas ini',
      'Pengaturan keluarga',
      'Izin data anak',
      'Tarik izin dan hapus profil',
      'Batalkan',
      'Pertahankan izin',
      'Keluar dari akun',
      'Kembali ke pengaturan',
      'Hapus akun',
      'Lanjut hapus akun',
      'Konfirmasi dan hapus',
    ]) {
      await tester.tapLabel(action);
      await tester.checkAccessibility();
    }
  });

  testWidgets('large family controls fit a small phone and survive rotation', (
    tester,
  ) async {
    await tester.launch();
    await tester.signInDara('IPAS');
    await tester.tapLabel('Sejarah');
    expect(find.text('Foto kampung'), findsOneWidget);
    tester.view.physicalSize = const Size(320, 568);
    tester.view.padding = const FakeViewPadding(top: 38, bottom: 22);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    await tester.pumpAndSettle();
    await tester.enterParentArea();
    expect(
      tester.getSize(find.text('Pengaturan keluarga')).height,
      lessThanOrEqualTo(96),
    );
    await tester.tapLabel('Pengaturan keluarga');
    expect(
      tester.getSize(find.text('Kurangi gerakan')).height,
      lessThanOrEqualTo(96),
    );
    await tester.tapLabel('Kurangi gerakan');
    tester.view.physicalSize = const Size(1024, 768);
    tester.view.resetPadding();
    await tester.pumpAndSettle();
    expect(tester.widget<Switch>(find.byType(Switch).last).value, isTrue);
    await tester.tapLabel('Selesai');
    await tester.tapLabel('Ubah kelas');
    await tester.tapLabel('Kelas 5');
    expect(find.text('Kelas 5'), findsOneWidget);
    await tester.tapLabel('Kembali belajar');
    expect(find.text('Surat Kartini'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  for (final device in [false, true]) {
    testWidgets(
      'a double tap cannot remove the account with ${device ? "device" : "app"} motion reduced',
      (tester) async {
        if (device) {
          tester.platformDispatcher.accessibilityFeaturesTestValue =
              const FakeAccessibilityFeatures(disableAnimations: true);
          addTearDown(
            tester.platformDispatcher.clearAccessibilityFeaturesTestValue,
          );
        }
        await tester.journey();
        await tester.familySettings();
        if (!device) await tester.tapLabel('Kurangi gerakan');
        await tester.tapLabel('Hapus akun');
        final next = find.text('Lanjut hapus akun');
        await tester.ensureVisible(next);
        await tester.pumpAndSettle();
        final position = tester.getCenter(next);
        await tester.tapAt(position);
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 80));
        await tester.tapAt(position);
        await tester.pumpAndSettle();
        expect(find.text('Konfirmasi orang tua'), findsOneWidget);
        await tester.tapLabel('Batalkan');
        expect(find.text('Lanjut hapus akun'), findsOneWidget);
      },
    );
  }

  testWidgets(
    'account removal needs a second confirmation and never restores sample children',
    (tester) async {
      await tester.journey();
      await tester.completeFirstLevel();
      await tester.familySettings();
      await tester.tapLabel('Hapus akun');
      await tester.tapLabel('Lanjut hapus akun');
      expect(find.text('Konfirmasi orang tua'), findsOneWidget);
      await tester.tapLabel('Batalkan');
      await tester.backOne();
      await tester.tapLabel('Selesai');
      expect(find.text('35 XP'), findsOneWidget);
      await tester.tapLabel('Pengaturan keluarga');
      await tester.tapLabel('Hapus akun');
      await tester.tapLabel('Lanjut hapus akun');
      await tester.tapLabel('Konfirmasi dan hapus');
      expect(find.text('Akun sudah dihapus'), findsOneWidget);
      await tester.tapLabel('Kembali ke awal');
      await tester.tapLabel('Sudah punya akun');
      await tester.tapLabel('Lanjutkan masuk');
      expect(find.text('Dara'), findsNothing);
      expect(find.text('Bima'), findsNothing);
      expect(find.text('Belum ada profil anak'), findsOneWidget);
      expect(find.byTooltip('Kelola profil'), findsNothing);
      await tester.tapLabel('Tambah profil');
      await tester.tapLabel('Saya setuju');
      await tester.fillName('Dara');
      for (final label in [
        'Burung',
        'Kelas 3',
        'Aku siap!',
        'Simpan teman',
        'Selesai',
        'Matematika',
      ]) {
        await tester.tapLabel(label);
      }
      expect(find.text('0 XP'), findsOneWidget);
      expect(find.text('Kebun jeruk'), findsOneWidget);
      await tester.tapLabel('Level tersimpan');
      expect(find.text('Belum ada level tersimpan'), findsOneWidget);
      await tester.backOne();
      await tester.familySettings();
      await tester.tapLabel('Izin data anak');
      await tester.tapLabel('Tarik izin dan hapus profil');
      await tester.tapLabel('Konfirmasi dan hapus');
      expect(find.text('Profil sudah dihapus'), findsOneWidget);
      await tester.tapLabel('Kembali ke awal');
      expect(find.text('Mulai bersama'), findsOneWidget);
    },
  );

  testWidgets(
    'withdrawing permission requires confirmation and preserves sibling work',
    (tester) async {
      await tester.journey();
      await tester.completeFirstLevel();
      for (final label in [
        'Dara',
        'Bima',
        'Aku siap!',
        'Simpan teman',
        'Selesai',
        'Perjalananku',
      ]) {
        await tester.tapLabel(label);
      }
      await tester.familySettings();
      await tester.tapLabel('Izin data anak');
      expect(find.text('Bima'), findsOneWidget);
      expect(find.text('Izin aktif'), findsOneWidget);
      await tester.tapLabel('Tarik izin dan hapus profil');
      expect(find.text('Hapus profil Bima?'), findsOneWidget);
      await tester.tapLabel('Batalkan');
      expect(find.text('Izin aktif'), findsOneWidget);
      await tester.tapLabel('Pertahankan izin');
      await tester.tapLabel('Izin data anak');
      await tester.tapLabel('Tarik izin dan hapus profil');
      await tester.tapLabel('Konfirmasi dan hapus');
      expect(find.text('Profil sudah dihapus'), findsOneWidget);
      await tester.tapLabel('Pilih profil lain');
      expect(find.text('Bima'), findsNothing);
      for (final label in [
        'Dara',
        'Aku siap!',
        'Simpan teman',
        'Selesai',
        'Perjalananku',
      ]) {
        await tester.tapLabel(label);
      }
      expect(find.text('35 XP'), findsOneWidget);
      await tester.tapLabel('Level tersimpan');
      await tester.tapLabel('Kebun jeruk');
      await tester.tapLabel('Lihat pembahasan');
      expect(find.text('Jawabanmu · 8 jeruk'), findsOneWidget);
    },
  );

  testWidgets(
    'sign-out clears downloads only after confirmation and keeps answers and progress',
    (tester) async {
      await tester.journey();
      await tester.completeFirstLevel();
      await tester.familySettings();
      await tester.tapLabel('Keluar dari akun');
      await tester.tapLabel('Kembali ke pengaturan');
      await tester.tapLabel('Selesai');
      await tester.tapLabel('Kembali belajar');
      await tester.tapLabel('Level tersimpan');
      expect(find.text('Kebun jeruk'), findsOneWidget);
      await tester.backOne();

      await tester.familySettings();
      await tester.tapLabel('Keluar dari akun');
      await tester.tapLabel('Simpan dan keluar');
      expect(find.text('Mulai bersama'), findsOneWidget);
      expect(
        GoRouter.of(tester.element(find.text('Mulai bersama'))).canPop(),
        isFalse,
      );
      await tester.signInDara('Perjalananku');
      expect(find.text('Berbagi rata'), findsOneWidget);
      await tester.tapLabel('Level tersimpan');
      expect(find.text('Belum ada level tersimpan'), findsOneWidget);
      await tester.backOne();
      await tester.tapLabel('35 XP');
      await tester.tapLabel('Riwayat kuis');
      await tester.tapLabel('Kebun jeruk');
      expect(find.text('Jawabanmu · 8 jeruk'), findsOneWidget);
    },
  );

  testWidgets(
    'a paused timed quiz keeps submitted and draft answers across sign-out',
    (tester) async {
      await tester.journey();
      await tester.completeFirstLevel();
      for (final label in [
        'Lanjutkan',
        'Lanjutkan',
        'Mulai belajar',
        'Lihat contoh',
        'Coba latihan',
        'Bagikan ke 4 teman',
        'Bagikan ke 4 teman',
        '2 jeruk',
        'Lanjut ke kuis',
        'Mulai kuis',
      ]) {
        await tester.tapLabel(label);
      }
      await tester.enterText(find.byType(TextField), '3');
      await tester.pumpAndSettle();
      await tester.tapLabel('Kirim jawaban');
      await tester.tapLabel('Salah');
      await tester.backOne();
      await tester.tapLabel('Simpan dan keluar');
      await tester.backOne();
      await tester.enterParentArea();
      await tester.tapLabel('Kemajuan belajar');
      expect(find.text('Berbagi rata'), findsOneWidget);
      expect(find.text('Level 2  ·  Kuis'), findsOneWidget);
      await tester.backOne();
      await tester.tapLabel('Pengaturan keluarga');
      await tester.tapLabel('Keluar dari akun');
      await tester.tapLabel('Simpan dan keluar');
      await tester.pump(const Duration(seconds: 100));
      await tester.signInDara('Perjalananku');
      await tester.tapLabel('Lanjutkan');
      await tester.tapLabel('Lanjutkan');
      await tester.tapLabel('Mulai belajar');
      expect(find.text('Waktu dijeda'), findsOneWidget);
      expect(find.text('Soal 2 dari 2'), findsOneWidget);
      await tester.tapLabel('Lanjutkan kuis');
      final cues = tester.watchFeedback();
      await tester.tapLabel('Kirim jawaban');
      expect(find.text('+15 XP'), findsOneWidget);
      expect(cues, [click, pulse]);
    },
  );

  testWidgets('muted quiz completion gives one light pulse after corrections', (
    tester,
  ) async {
    await tester.journey();
    await tester.familySettings();
    await tester.tapLabel('Efek suara');
    await tester.tapLabel('Selesai');
    await tester.tapLabel('Kembali belajar');
    await tester.finishOrangePractice();
    await tester.tapLabel('Mulai kuis');
    final cues = tester.watchFeedback();
    await tester.tapLabel('6 jeruk');
    expect(cues, isEmpty);
    await tester.tapLabel('Lihat hasil');
    await tester.tapLabel('Coba lagi');
    cues.clear();
    await tester.tapLabel('8 jeruk');
    expect(cues, [pulse]);
  }, variant: TargetPlatformVariant.only(TargetPlatform.android));

  testWidgets(
    'family preferences control quiz sound, vibration and motion across visits',
    (tester) async {
      final cues = tester.watchFeedback();
      await tester.journey();
      await tester.familySettings();
      expect(
        tester.widgetList<Switch>(find.byType(Switch)).map((s) => s.value),
        [true, true, false],
      );
      await tester.tapLabel('Getaran');
      await tester.tapLabel('Efek suara');
      await tester.tapLabel('Kurangi gerakan');
      await tester.tapLabel('Selesai');
      await tester.tapLabel('Kembali belajar');
      expect(
        MediaQuery.disableAnimationsOf(
          tester.element(find.text('Perjalananku')),
        ),
        isTrue,
      );
      await tester.completeFirstLevel();
      expect(cues, isEmpty);
      await tester.familySettings();
      expect(
        tester.widgetList<Switch>(find.byType(Switch)).map((s) => s.value),
        [false, false, true],
      );
      await tester.tapLabel('Efek suara');
      await tester.tapLabel('Kurangi gerakan');
      await tester.backOne();
      await tester.backOne();
      expect(
        MediaQuery.disableAnimationsOf(
          tester.element(find.text('Perjalananku')),
        ),
        isFalse,
      );
      for (final label in [
        'Level tersimpan',
        'Kebun jeruk',
        'Main lagi',
        'Mulai kuis',
        '8 jeruk',
        'Lihat hasil',
      ]) {
        await tester.tapLabel(label);
      }
      expect(cues, [click]);
      await tester.tapLabel('Kembali ke level tersimpan');
      await tester.tapLabel('Kebun jeruk');
      expect(cues, [click]);
    },
    variant: TargetPlatformVariant.only(TargetPlatform.iOS),
  );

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
      await tester.tapLabel('Kembali belajar');
      expect(find.text('Matematika'), findsOneWidget);
      expect(find.text('Kebun jeruk'), findsOneWidget);
      expect(find.text('Berbagi rata'), findsNothing);
      await tester.enterParentArea();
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
      for (final route in [
        '/family',
        '/child-progress',
        '/change-grade',
        '/family-settings',
        '/child-permission',
        '/remove-profile',
        '/delete-account',
        '/confirm-account',
        '/sign-out',
      ]) {
        router.go(route, extra: true);
        await tester.pumpAndSettle();
        expect(
          find.text('Masuk sebagai orang tua'),
          findsOneWidget,
          reason: route,
        );
        expect(find.text('Dara'), findsNothing);
      }
    },
  );
}
