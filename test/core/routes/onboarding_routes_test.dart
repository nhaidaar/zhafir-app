import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/app/zhafir_app.dart';
import 'package:zhafir/core/routes/subject_routes.dart';
import 'package:zhafir/features/quiz/data/quiz_catalog.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

late List<StudyPath> catalog;
late Map<String, Quiz> quizzes;

extension on WidgetTester {
  Future<void> launch({
    Size size = const Size(390, 844),
    double scale = 1,
    Map<String, Quiz>? banks,
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearTextScaleFactorTestValue);
    await pumpWidget(
      ProviderScope(
        overrides: [
          subjectCatalogProvider.overrideWith((ref) => catalog),
          quizClockProvider.overrideWithValue(binding.clock.stopwatch),
          quizCatalogProvider.overrideWith((ref) => banks ?? quizzes),
        ],
        child: const ZhafirApp(),
      ),
    );
    await pumpAndSettle();
  }

  Future<void> fillName(String name) async {
    await tapLabel('Tulis nama');
    await enterText(find.byType(TextField), name);
    await pumpAndSettle();
    await tapLabel('Pilih avatar');
  }

  Future<void> backOne() async {
    await binding.handlePopRoute();
    await pumpAndSettle();
  }

  Future<void> startProfile() async {
    await tapLabel('Mulai bersama');
    await tapLabel('Lanjutkan masuk');
    await tapLabel('Saya setuju');
  }

  Future<void> tapLabel(String label) async {
    final target = find.text(label);
    expect(target, findsOneWidget);
    if (target.hitTestable().evaluate().isEmpty) {
      await ensureVisible(target);
      await pumpAndSettle();
    }
    await tap(target);
    await pumpAndSettle();
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    catalog = await loadSubjectCatalog(rootBundle);
    quizzes = await loadQuizCatalog(rootBundle);
    await (FontLoader(
      'DM Sans',
    )..addFont(rootBundle.load('assets/fonts/DMSans.ttf'))).load();
  });

  testWidgets('parents can retry access or leave from help', (tester) async {
    await tester.launch();
    await tester.tapLabel('Sudah punya akun');
    await tester.tapLabel('Perlu bantuan masuk?');
    expect(find.text('Sulit masuk?'), findsOneWidget);
    await tester.tapLabel('Coba masuk lagi');
    expect(find.text('Masuk sebagai orang tua'), findsOneWidget);
    await tester.tapLabel('Perlu bantuan masuk?');
    await tester.tapLabel('Kembali ke awal');
    expect(find.text('Mulai bersama'), findsOneWidget);
  });

  testWidgets('new families can decline, review and exit without a profile', (
    tester,
  ) async {
    await tester.launch();
    await tester.tapLabel('Mulai bersama');
    await tester.tapLabel('Lanjutkan masuk');
    expect(find.text('Izin untuk belajar'), findsOneWidget);
    expect(find.text('Kendali orang tua'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
    await tester.tapLabel('Belum setuju');
    expect(find.text('Profil belum dibuat'), findsOneWidget);
    await tester.tapLabel('Tinjau izin');
    expect(find.text('Izin untuk belajar'), findsOneWidget);
    await tester.tapLabel('Belum setuju');
    await tester.tapLabel('Kembali ke awal');
    expect(find.text('Mulai bersama'), findsOneWidget);
  });

  testWidgets(
    'returning families see sample children and can start another profile',
    (tester) async {
      await tester.launch();
      await tester.tapLabel('Sudah punya akun');
      await tester.tapLabel('Lanjutkan masuk');
      expect(find.text('Siapa yang belajar?'), findsOneWidget);
      for (final label in ['Dara', 'Kelas 3', 'Bima', 'Kelas 1']) {
        expect(find.text(label).hitTestable(), findsOneWidget);
      }
      await tester.tapLabel('Tambah profil');
      expect(find.text('Izin untuk belajar'), findsOneWidget);
      await tester.backOne();
      expect(find.text('Siapa yang belajar?'), findsOneWidget);
    },
  );

  testWidgets(
    'the nickname form moves above the keyboard without changing screens',
    (tester) async {
      await tester.launch(size: const Size(402, 874));
      tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
      await tester.pumpAndSettle();
      await tester.startProfile();
      final field = find.byType(TextField);
      final title = find.text('Siapa namanya?');
      final original = tester.getRect(field);
      await tester.tap(field);
      await tester.pumpAndSettle();
      expect(title.hitTestable(), findsOneWidget);
      expect(find.text('Halo!'), findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding(bottom: 346);
      tester.view.padding = const FakeViewPadding(top: 62);
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(field).dy, lessThan(original.top));
      expect(field.hitTestable(), findsOneWidget);
      expect(title.hitTestable(), findsOneWidget);
      expect(find.text('Halo!').hitTestable(), findsOneWidget);
      expect(
        tester.getBottomLeft(find.byType(FilledButton)).dy,
        lessThanOrEqualTo(516),
      );
      await tester.enterText(field, 'Ayu');
      tester.view.resetViewInsets();
      tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
      await tester.pumpAndSettle();
      expect(find.text('Ayu'), findsOneWidget);
      expect(find.text('Halo!').hitTestable(), findsOneWidget);
    },
  );

  testWidgets(
    'nicknames use the native keyboard and allow up to 12 characters',
    (tester) async {
      await tester.launch();
      await tester.startProfile();
      expect(find.text('Siapa namanya?'), findsOneWidget);
      final field = find.byType(TextField);
      await tester.tapLabel('Tulis nama');
      expect(tester.testTextInput.isVisible, isTrue);
      expect(
        tester.testTextInput.setClientArgs?['enableIMEPersonalizedLearning'],
        isFalse,
      );
      expect(find.text('Nama panggilan anak'), findsOneWidget);
      await tester.enterText(field, '   ');
      await tester.tapLabel('Pilih avatar');
      expect(find.text('Isi nama dulu, ya'), findsOneWidget);
      expect(find.text('Nama panggilan belum diisi.'), findsOneWidget);
      expect(tester.testTextInput.isVisible, isFalse);
      await tester.tapLabel('Isi nama');
      expect(find.text('0 / 12'), findsOneWidget);
      await tester.enterText(field, 'Di4!');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('Gunakan huruf dan spasi saja.'), findsOneWidget);
      await tester.enterText(field, 'Dara Jelajahi');
      await tester.pumpAndSettle();
      expect(find.text('Dara Jelajah'), findsOneWidget);
      expect(find.text('12 / 12'), findsOneWidget);
      await tester.tap(find.byTooltip('Hapus nama'));
      await tester.pumpAndSettle();
      expect(find.text('0 / 12'), findsOneWidget);
    },
  );

  testWidgets(
    'the nickname survives Back and any avatar leads to the six grade choices',
    (tester) async {
      await tester.launch();
      await tester.startProfile();
      final field = find.byType(TextField);
      await tester.tap(field);
      await tester.enterText(field, 'Nala Putri');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(find.text('Pilih avatar anak'), findsOneWidget);
      await tester.backOne();
      expect(find.text('Nala Putri'), findsOneWidget);
      await tester.tapLabel('Pilih avatar');
      for (final avatar in ['Burung', 'Jeruk', 'Tunas', 'Bumi']) {
        await tester.tapLabel(avatar);
        expect(find.text('Sekarang kelas berapa?'), findsOneWidget);
        for (var grade = 1; grade <= 6; grade++) {
          expect(find.text('Kelas $grade').hitTestable(), findsOneWidget);
        }
        await tester.backOne();
      }
    },
  );

  testWidgets('Beru stays in view between grade selection and handoff', (
    tester,
  ) async {
    await tester.launch();
    await tester.startProfile();
    await tester.fillName('Nara');
    await tester.tapLabel('Bumi');
    await tester.tap(find.text('Kelas 3'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 120));
    final bear = find.byWidgetPredicate(
      (widget) =>
          widget is SvgPicture &&
          [
            const SvgAssetLoader('assets/characters/beru-ready.svg'),
            const SvgAssetLoader('assets/characters/beru-cheer.svg'),
          ].contains(widget.bytesLoader),
    );
    expect(bear, findsOneWidget);
    expect(tester.getCenter(bear).dx, inExclusiveRange(0, 390));
    await tester.pumpAndSettle();
    expect(find.text('Aku siap!'), findsOneWidget);
  });

  testWidgets('handoff shows the chosen avatar, trimmed nickname and grade', (
    tester,
  ) async {
    await tester.launch();
    await tester.startProfile();
    await tester.fillName('  Ayu Lía  ');
    await tester.tapLabel('Tunas');
    await tester.tapLabel('Kelas 6');
    expect(find.text('Sekarang giliran anak'), findsOneWidget);
    expect(find.text('Ayu Lía'), findsOneWidget);
    expect(find.text('Kelas 6'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('Avatar Tunas')), findsOneWidget);
    await tester.tapLabel('Aku siap!');
    expect(find.text('Hai, Ayu Lía!'), findsOneWidget);
    await tester.backOne();
    await tester.backOne();
    await tester.tapLabel('Kelas 2');
    expect(find.text('Kelas 2'), findsOneWidget);
    expect(find.text('Kelas 6'), findsNothing);
  });

  testWidgets(
    'returning siblings reach their own handoff without repeating setup',
    (tester) async {
      await tester.launch();
      await tester.tapLabel('Sudah punya akun');
      await tester.tapLabel('Lanjutkan masuk');
      for (final (name, grade, avatar) in [
        ('Dara', 3, 'Burung'),
        ('Bima', 1, 'Jeruk'),
      ]) {
        await tester.tapLabel(name);
        expect(find.text('Sekarang giliran anak'), findsOneWidget);
        expect(find.text(name), findsOneWidget);
        expect(find.text('Kelas $grade'), findsOneWidget);
        expect(find.bySemanticsLabel(RegExp('Avatar $avatar')), findsOneWidget);
        await tester.backOne();
      }
    },
  );

  testWidgets(
    'the child can preview all companions and save one for their own profile',
    (tester) async {
      await tester.launch();
      await tester.startProfile();
      await tester.fillName('Naya');
      await tester.tapLabel('Bumi');
      await tester.tapLabel('Kelas 4');
      await tester.tapLabel('Aku siap!');
      expect(find.text('Aku Rubi. Ayo main!'), findsOneWidget);
      await tester.tapLabel('Luna');
      expect(find.text('Aku Luna. Salam kenal!'), findsOneWidget);
      await tester.tapLabel('Bilu');
      expect(find.text('Aku Bilu. Ayo cari tahu!'), findsOneWidget);
      await tester.tapLabel('Simpan teman');
      expect(find.text('Bilu siap menemanimu!'), findsOneWidget);
      await tester.tapLabel('Selesai');
      expect(find.text('Mau belajar apa?'), findsOneWidget);
      await tester.backOne();
      await tester.tapLabel('Sudah punya akun');
      await tester.tapLabel('Lanjutkan masuk');
      await tester.tapLabel('Naya');
      await tester.tapLabel('Aku siap!');
      expect(find.text('Aku Bilu. Ayo cari tahu!'), findsOneWidget);
      await tester.backOne();
      await tester.backOne();
      await tester.tapLabel('Bima');
      await tester.tapLabel('Aku siap!');
      expect(find.text('Aku Rubi. Ayo main!'), findsOneWidget);
    },
  );

  testWidgets('renaming or cancelling preserves both siblings’ grades', (
    tester,
  ) async {
    await tester.launch();
    await tester.tapLabel('Sudah punya akun');
    await tester.tapLabel('Lanjutkan masuk');
    await tester.tap(find.byTooltip('Kelola profil'));
    await tester.pumpAndSettle();
    await tester.tapLabel('Dara');
    expect(find.text('Ubah nama anak'), findsOneWidget);
    expect(find.text('Kemajuan tetap sama'), findsOneWidget);
    await tester.tapLabel('Ubah nama');
    await tester.enterText(find.byType(TextField), 'Dita');
    await tester.backOne();
    expect(find.text('Dara'), findsOneWidget);
    expect(find.text('Dita'), findsNothing);
    await tester.tapLabel('Dara');
    await tester.tapLabel('Dara');
    await tester.tapLabel('Ubah nama');
    await tester.enterText(find.byType(TextField), 'Dita');
    await tester.tapLabel('Simpan nama');
    expect(find.text('Dita'), findsOneWidget);
    expect(find.text('Kelas 3'), findsOneWidget);
    await tester.backOne();
    expect(find.text('Dita'), findsOneWidget);
    expect(find.text('Dara'), findsNothing);
    expect(find.text('Bima'), findsOneWidget);
    expect(find.text('Kelas 1'), findsOneWidget);
  });

  testWidgets(
    'tablet review allows a last avatar or name change before handoff',
    (tester) async {
      await tester.launch(size: const Size(768, 1024));
      await tester.startProfile();
      await tester.fillName('Azka');
      await tester.tapLabel('Burung');
      await tester.tapLabel('Kelas 4');
      expect(find.text('Profil anak'), findsOneWidget);
      await tester.tapLabel('Bumi');
      expect(find.bySemanticsLabel(RegExp('Avatar Bumi')), findsOneWidget);
      await tester.tapLabel('Ubah nama');
      await tester.tapLabel('Ubah nama');
      await tester.enterText(find.byType(TextField), 'Zaki');
      await tester.tapLabel('Simpan nama');
      expect(find.text('Hai, Zaki!'), findsOneWidget);
      expect(find.text('Berikan kepada anak').hitTestable(), findsOneWidget);
      await tester.tapLabel('Berikan kepada anak');
      expect(find.text('Hai, Zaki!'), findsOneWidget);
      expect(find.text('Simpan teman').hitTestable(), findsOneWidget);
      await tester.tapLabel('Luna');
      expect(find.text('Aku Luna. Salam kenal!'), findsOneWidget);
      tester.view.physicalSize = const Size(1024, 768);
      await tester.pumpAndSettle();
      expect(find.text('Aku Luna. Salam kenal!'), findsOneWidget);
      await tester.tapLabel('Simpan teman');
      expect(find.text('Luna siap menemanimu!'), findsOneWidget);
      expect(find.bySemanticsLabel('Langkah 2 dari 2'), findsOneWidget);
    },
  );

  for (final (size, scale, inset) in [
    (const Size(320, 568), 2.0, 248.0),
    (const Size(568, 320), 1.0, 156.0),
    (const Size(600, 800), 2.0, 306.0),
  ]) {
    testWidgets('onboarding remains usable at $size with text scale $scale', (
      tester,
    ) async {
      await tester.launch(size: size, scale: scale);
      tester.view.padding = const FakeViewPadding(top: 24, bottom: 16);
      await tester.pumpAndSettle();
      await tester.startProfile();
      await tester.tapLabel('Tulis nama');
      tester.view.viewInsets = FakeViewPadding(bottom: inset);
      await tester.enterText(find.byType(TextField), 'Cahaya Putri');
      await tester.pumpAndSettle();
      await tester.tapLabel('Pilih avatar');
      tester.view.resetViewInsets();
      await tester.pumpAndSettle();
      await tester.tapLabel('Jeruk');
      await tester.tapLabel('Kelas 5');
      expect(find.text('Cahaya Putri'), findsOneWidget);
      await tester.tapLabel(
        size.shortestSide >= 600 ? 'Berikan kepada anak' : 'Aku siap!',
      );
      await tester.tapLabel('Luna');
      await tester.tapLabel('Simpan teman');
      expect(find.text('Luna siap menemanimu!'), findsOneWidget);
      await tester.tapLabel('Selesai');
      expect(find.text('Mau belajar apa?'), findsOneWidget);
      await tester.tapLabel('Matematika');
      expect(
        tester.getSize(find.text('Cahaya Putri')).height,
        lessThanOrEqualTo(112),
      );
      expect(find.text('0 XP').hitTestable(), findsOneWidget);
      await tester.backOne();
      await tester.backOne();
      expect(find.text('Mulai bersama'), findsOneWidget);
    });
  }

  testWidgets(
    'journey balances earned XP and the level card within the gutters',
    (tester) async {
      await tester.launch();
      for (final action in [
        'Sudah punya akun',
        'Lanjutkan masuk',
        'Dara',
        'Aku siap!',
        'Simpan teman',
        'Selesai',
        'Matematika',
      ]) {
        await tester.tapLabel(action);
      }
      final xp = tester.getRect(find.text('0 XP'));
      expect(xp.center.dy, tester.getCenter(find.text('Perjalananku')).dy);
      expect(390 - xp.right, closeTo(24 + 12, 1));
      final title = tester.getRect(find.text('Kebun jeruk'));
      final stage = tester.getRect(find.text('Level 1  ·  Materi'));
      final button = tester.getRect(
        find.widgetWithText(FilledButton, 'Lanjutkan'),
      );
      expect(tester.getTopLeft(find.text('Ayo lanjut!')).dx, 24 + 16 + 16);
      expect(title.left, 24 + 16);
      expect(stage.top - title.bottom, 4);
      expect(button.top - stage.bottom, 16);
      expect(button.left, 390 - button.right);
    },
  );

  testWidgets('the XP button opens grade maps before the first quiz', (
    tester,
  ) async {
    await tester.launch();
    for (final action in [
      'Sudah punya akun',
      'Lanjutkan masuk',
      'Dara',
      'Aku siap!',
      'Simpan teman',
      'Selesai',
      'Matematika',
      '0 XP',
    ]) {
      await tester.tapLabel(action);
    }
    expect(find.text('Kemajuanku'), findsOneWidget);
    expect(find.text('Selesaikan satu level.'), findsOneWidget);
    expect(find.text('0 dari 2 level  ·  0 XP'), findsNWidgets(5));
    expect(find.text('IPAS · Alam'), findsOneWidget);
    await tester.tapLabel('Lencanaku');
    expect(find.text('0 dari 6 lencana'), findsOneWidget);
    expect(find.text('0 dari 50 XP'), findsOneWidget);
    expect(
      find.bySemanticsLabel(
        'Langkah pertama. Belum didapat. Selesaikan satu level.',
      ),
      findsOneWidget,
    );
    await tester.backOne();
    await tester.tapLabel('Riwayat kuis');
    expect(find.text('Belum ada kuis yang selesai'), findsOneWidget);
    await tester.tapLabel('Pilih pelajaran');
    expect(find.text('Kemajuanku'), findsOneWidget);
    await tester.tapLabel('IPAS · Sejarah');
    expect(find.text('Foto kampung'), findsNWidgets(2));
    await tester.tap(find.byTooltip('Kemajuanku'));
    await tester.pumpAndSettle();
    expect(find.text('Kemajuanku'), findsOneWidget);
    await tester.backOne();
    expect(find.text('Perjalananku'), findsOneWidget);
  });

  testWidgets('back and family controls stay pinned above scrolling content', (
    tester,
  ) async {
    await tester.launch(size: const Size(360, 600));
    tester.view.padding = const FakeViewPadding(top: 34, bottom: 16);
    await tester.pumpAndSettle();
    await tester.tapLabel('Sudah punya akun');
    await tester.tapLabel('Lanjutkan masuk');
    await tester.tapLabel('Dara');
    await tester.tapLabel('Aku siap!');
    await tester.tapLabel('Simpan teman');
    await tester.tapLabel('Selesai');

    Future<void> checkHeader(String control, String title) async {
      final action = find.byTooltip(control);
      final before = tester.getRect(action);
      final heading = find.text(title);
      final top = tester.getTopLeft(heading).dy;
      await tester.dragFrom(const Offset(180, 390), const Offset(0, -240));
      await tester.pumpAndSettle();
      expect(tester.getTopLeft(heading).dy, lessThan(top));
      expect(tester.getRect(action), before);
      expect(action.hitTestable(), findsOneWidget);
    }

    await checkHeader('Kembali', 'Mau belajar apa?');
    await tester.tapLabel('Matematika');
    await checkHeader('Pilih profil anak', 'Perjalananku');
    final avatar = find.byType(CircleAvatar).first;
    final viewport = find.byType(SingleChildScrollView);
    expect(
      tester.getTopLeft(viewport).dy - tester.getBottomLeft(avatar).dy,
      greaterThanOrEqualTo(8),
    );
  });

  testWidgets('grade 3 can choose a topic, return and switch subjects', (
    tester,
  ) async {
    await tester.launch();
    await tester.tapLabel('Sudah punya akun');
    await tester.tapLabel('Lanjutkan masuk');
    await tester.tapLabel('Dara');
    await tester.tapLabel('Aku siap!');
    await tester.tapLabel('Luna');
    await tester.tapLabel('Simpan teman');
    await tester.tapLabel('Selesai');
    await tester.tapLabel('IPAS');
    await tester.tapLabel('Sejarah');
    expect(find.text('Foto kampung'), findsOneWidget);
    expect(find.text('Luna'), findsOneWidget);
    await tester.tapLabel('Semua pelajaran');
    await tester.tapLabel('Perjalananku');
    expect(find.text('Foto kampung'), findsOneWidget);
    await tester.tapLabel('Semua pelajaran');
    await tester.tapLabel('Matematika');
    expect(find.text('Kebun jeruk'), findsOneWidget);
    expect(find.text('Level 1  ·  Materi'), findsOneWidget);
    await tester.tapLabel('Level tersimpan');
    expect(find.text('Belum ada level tersimpan'), findsOneWidget);
    await tester.backOne();
    await tester.tapLabel('Ganti teman belajar');
    await tester.tapLabel('Bilu');
    await tester.tapLabel('Simpan teman');
    await tester.tapLabel('Selesai');
    await tester.tapLabel('Perjalananku');
    expect(find.text('Bilu'), findsOneWidget);
    expect(find.text('Kebun jeruk'), findsOneWidget);
  });

  testWidgets(
    'level details show the reward and timed quiz above a reachable action',
    (tester) async {
      await tester.launch(size: const Size(402, 874));
      tester.view.padding = const FakeViewPadding(top: 62, bottom: 34);
      await tester.pumpAndSettle();
      for (final label in [
        'Sudah punya akun',
        'Lanjutkan masuk',
        'Dara',
        'Aku siap!',
        'Simpan teman',
        'Selesai',
        'Bahasa Indonesia',
        'Lanjutkan',
        'Mulai level 1',
      ]) {
        await tester.tapLabel(label);
      }
      final reward = tester.getCenter(find.text('Hadiah setelah kuis'));
      expect(tester.getCenter(find.text('35 XP')).dy, reward.dy);
      expect(find.text('3 soal'), findsOneWidget);
      expect(find.text('90 detik'), findsOneWidget);
      expect(
        tester
            .getBottomLeft(find.widgetWithText(FilledButton, 'Mulai belajar'))
            .dy,
        lessThanOrEqualTo(840),
      );
    },
  );

  testWidgets('counting practice resumes offline and exits to its origin', (
    tester,
  ) async {
    await tester.launch();
    for (final action in [
      'Sudah punya akun',
      'Lanjutkan masuk',
      'Dara',
      'Aku siap!',
      'Simpan teman',
      'Selesai',
      'Matematika',
      'Lanjutkan',
      'Mulai level 1',
      'Mulai belajar',
      'Lihat contoh',
      'Coba latihan',
      '1',
    ]) {
      await tester.tapLabel(action);
    }
    expect(find.text('2 jeruk'), findsOneWidget);
    await tester.backOne();
    await tester.tapLabel('Simpan dan keluar');
    await tester.backOne();
    expect(find.text('Level 1  ·  Latihan'), findsOneWidget);
    final signal = find.byTooltip('Simulasikan tanpa internet');
    await tester.ensureVisible(signal);
    await tester.pumpAndSettle();
    await tester.tap(signal);
    await tester.pumpAndSettle();
    await tester.tapLabel('Level tersimpan');
    await tester.tapLabel('Kebun jeruk');
    expect(find.text('2 jeruk'), findsOneWidget);
    for (final action in [
      '2',
      '3',
      'Pilih jawaban',
      '8 jeruk',
      'Baca materi',
      'Lihat contoh',
      'Coba latihan',
      '6 jeruk',
    ]) {
      await tester.tapLabel(action);
    }
    expect(find.text('Latihan selesai!'), findsOneWidget);
    await tester.tapLabel('Lanjut ke kuis');
    expect(find.text('Siap ikut kuis?'), findsOneWidget);
    await tester.backOne();
    await tester.tapLabel('Coba sekali lagi');
    expect(find.text('0 jeruk'), findsOneWidget);
    for (final action in [
      '1',
      '2',
      '3',
      'Pilih jawaban',
      '6 jeruk',
      'Kembali ke level tersimpan',
    ]) {
      await tester.tapLabel(action);
    }
    expect(find.byTooltip('Kelola unduhan'), findsOneWidget);
    await tester.backOne();
    await tester.tapLabel('Lanjutkan');
    await tester.tapLabel('Mulai level 1');
    await tester.tapLabel('Lanjut belajar');
    await tester.tapLabel('Kembali ke peta');
    expect(find.byTooltip('Daftar level'), findsOneWidget);
  });

  testWidgets(
    'a quiz unlocks the next stop and the map shows earned XP after a timed finish',
    (tester) async {
      await tester.launch(
        banks: {
          'b-mtk-1': Quiz(
            questions: quizzes['b-mtk-1']!.questions,
            count: 1,
            shuffle: false,
          ),
          'b-mtk-2': Quiz(
            questions: quizzes['b-mtk-2']!.questions,
            count: 2,
            shuffle: false,
            seconds: 90,
          ),
        },
      );
      for (final action in [
        'Sudah punya akun',
        'Lanjutkan masuk',
        'Dara',
        'Aku siap!',
        'Simpan teman',
        'Selesai',
        'Matematika',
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
      ]) {
        await tester.tapLabel(action);
      }
      expect(find.text('2 lencana baru!'), findsOneWidget);
      await tester.tapLabel('Kembali ke peta');
      expect(find.text('Level 2 dari 2'), findsOneWidget);
      await tester.backOne();
      expect(find.text('35 XP'), findsOneWidget);
      expect(find.text('Level 2  ·  Materi'), findsOneWidget);
      await tester.tapLabel('Level tersimpan');
      await tester.tapLabel('Kebun jeruk');
      expect(find.textContaining('lencana baru'), findsNothing);
      expect(find.text('Level 2 terbuka!'), findsNothing);
      expect(find.text('+35 XP'), findsNothing);
      expect(find.text('35 XP'), findsOneWidget);
      expect(find.text('Hasil terakhir'), findsOneWidget);
      await tester.tapLabel('Lihat pembahasan');
      expect(find.text('Jawabanmu · 8 jeruk'), findsOneWidget);
      await tester.tapLabel('Kembali ke hasil');
      await tester.tapLabel('Kembali ke level tersimpan');
      await tester.backOne();
      expect(find.text('35 XP'), findsOneWidget);
      for (final action in [
        'Lanjutkan',
        'Lanjutkan',
        'Mulai belajar',
        'Lihat contoh',
        'Coba latihan',
        '2 jeruk',
        'Lanjut ke kuis',
        'Mulai kuis',
      ]) {
        await tester.tapLabel(action);
      }
      await tester.enterText(find.byType(TextField), '3');
      await tester.pumpAndSettle();
      await tester.tapLabel('Kirim jawaban');
      await tester.pump(const Duration(seconds: 91));
      await tester.pumpAndSettle();
      await tester.tapLabel('Lanjutkan sisa soal');
      await tester.tapLabel('Salah');
      await tester.tapLabel('Kirim jawaban');
      expect(find.text('+7 XP'), findsOneWidget);
      expect(find.text('Peta selesai!'), findsOneWidget);
      expect(find.text('Berbagi rata'), findsOneWidget);
      expect(find.text('Level 3 terbuka!'), findsNothing);
      await tester.backOne();
      await tester.tapLabel('Lihat hasil');
      await tester.tapLabel('Lanjut belajar');
      expect(find.text('Hasil terakhir'), findsOneWidget);
      expect(find.text('7 XP'), findsOneWidget);
      expect(find.text('Peta selesai!'), findsNothing);
      expect(find.textContaining('lencana baru'), findsNothing);
      await tester.tapLabel('Kembali ke peta');
      expect(find.text('Semua level selesai!'), findsOneWidget);
      await tester.tap(find.byTooltip('Daftar level'));
      await tester.pumpAndSettle();
      expect(find.text('42 / 50 XP'), findsOneWidget);
      expect(find.text('Selesai'), findsNWidgets(2));
      await tester.backOne();
      expect(find.text('42 XP'), findsOneWidget);
      await tester.tapLabel('42 XP');
      expect(find.text('2 dari 10 level selesai'), findsOneWidget);
      expect(find.text('2 dari 2 level  ·  42 XP'), findsOneWidget);
      expect(find.text('0 dari 2 level  ·  0 XP'), findsNWidgets(4));
      await tester.tapLabel('Lencanaku');
      expect(find.text('3 dari 6 lencana'), findsOneWidget);
      expect(find.text('42 dari 50 XP'), findsOneWidget);
      expect(
        find.bySemanticsLabel(
          'Penjelajah. Sudah didapat. Selesaikan satu peta.',
        ),
        findsOneWidget,
      );
      await tester.backOne();
      await tester.tapLabel('Riwayat kuis');
      final last = find.text('Berbagi rata');
      final first = find.text('Kebun jeruk');
      expect(tester.getTopLeft(last).dy, lessThan(tester.getTopLeft(first).dy));
      expect(find.text('+7 XP'), findsOneWidget);
      expect(find.text('+35 XP'), findsOneWidget);
      await tester.tapLabel('Berbagi rata');
      expect(find.text('Dijawab setelah waktu habis.'), findsOneWidget);
      expect(find.text('Jawabanmu · 3'), findsOneWidget);
      await tester.tapLabel('Kembali ke riwayat');
      await tester.tapLabel('Kebun jeruk');
      expect(find.text('Jawabanmu · 8 jeruk'), findsOneWidget);
      expect(find.text('Dijawab setelah waktu habis.'), findsNothing);
      await tester.backOne();
      await tester.backOne();
      expect(find.text('42 XP'), findsOneWidget);
    },
  );

  testWidgets('a prepared level can be reopened offline and removed', (
    tester,
  ) async {
    await tester.launch(size: const Size(320, 568), scale: 2);
    for (final action in [
      'Sudah punya akun',
      'Lanjutkan masuk',
      'Bima',
      'Aku siap!',
      'Simpan teman',
      'Selesai',
      'Matematika',
      'Lanjutkan',
      'Jeruk bertambah',
      'Mulai belajar',
    ]) {
      await tester.tapLabel(action);
    }
    await tester.tapLabel('Lihat contoh');
    await tester.backOne();
    await tester.tapLabel('Simpan dan keluar');
    await tester.backOne();
    await tester.ensureVisible(find.byTooltip('Simulasikan tanpa internet'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Simulasikan tanpa internet'));
    await tester.pumpAndSettle();
    expect(find.text('Kamu tetap bisa belajar dan ikut kuis.'), findsOneWidget);
    await tester.tapLabel('Level tersimpan');
    await tester.tapLabel('Jeruk bertambah');
    expect(find.text('Materi 2 dari 2'), findsOneWidget);
    await tester.backOne();
    await tester.tapLabel('Simpan dan keluar');
    await tester.ensureVisible(find.byTooltip('Kelola unduhan'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('Kelola unduhan'));
    await tester.pumpAndSettle();
    await tester.tapLabel('Jeruk bertambah');
    await tester.tapLabel('Tetap simpan');
    await tester.tapLabel('Jeruk bertambah');
    await tester.tapLabel('Hapus dari perangkat');
    expect(find.text('Belum ada level tersimpan'), findsOneWidget);
  });

  testWidgets('grade 1 shows its own paths without IPAS', (tester) async {
    await tester.launch(size: const Size(320, 568), scale: 2);
    await tester.tapLabel('Sudah punya akun');
    await tester.tapLabel('Lanjutkan masuk');
    await tester.tapLabel('Bima');
    await tester.tapLabel('Aku siap!');
    await tester.tapLabel('Simpan teman');
    await tester.tapLabel('Selesai');
    expect(find.text('IPAS'), findsNothing);
    await tester.tapLabel('Bahasa Indonesia');
    expect(find.text('Kiki si burung'), findsOneWidget);
  });

  testWidgets('long maps expose only five upcoming levels', (tester) async {
    await tester.launch();
    await tester.startProfile();
    await tester.fillName('Nara');
    await tester.tapLabel('Bumi');
    await tester.tapLabel('Kelas 4');
    await tester.tapLabel('Aku siap!');
    await tester.tapLabel('Simpan teman');
    await tester.tapLabel('Selesai');
    await tester.tapLabel('Matematika');
    await tester.tapLabel('Lanjutkan');
    expect(find.text('Level 1 dari 9'), findsOneWidget);
    await tester.drag(find.byType(ListView), const Offset(0, 1400));
    await tester.pumpAndSettle();
    expect(find.text('Sampai level 5'), findsOneWidget);
    await tester.tap(find.byTooltip('Daftar level'));
    await tester.pumpAndSettle();
    expect(find.text('Pasar buah'), findsOneWidget);
    expect(find.text('Barisan pohon'), findsNothing);
    await tester.tapLabel('Pola buah');
    expect(find.text('Level terkunci'), findsOneWidget);
  });

  testWidgets(
    'IPAS supports large tablet text, topic changes and a return to profiles',
    (tester) async {
      await tester.launch(size: const Size(768, 1024), scale: 2);
      await tester.tapLabel('Sudah punya akun');
      await tester.tapLabel('Lanjutkan masuk');
      await tester.tapLabel('Dara');
      await tester.tapLabel('Berikan kepada anak');
      await tester.tapLabel('Simpan teman');
      await tester.tapLabel('Selesai');
      await tester.tapLabel('IPAS');
      await tester.tapLabel('Pelajaran lain');
      await tester.tapLabel('IPAS');
      await tester.tapLabel('Alam');
      expect(find.text('Es yang mencair'), findsOneWidget);
      await tester.tapLabel('Lanjutkan');
      expect(find.text('Daftar level'), findsOneWidget);
      await tester.tapLabel('Tarik dan dorong');
      expect(find.text('Level terkunci'), findsOneWidget);
      await tester.backOne();
      await tester.tapLabel('Es yang mencair');
      expect(find.text('Mulai belajar'), findsOneWidget);
      await tester.backOne();
      await tester.backOne();
      await tester.ensureVisible(find.byTooltip('Pilih profil anak'));
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Pilih profil anak'));
      await tester.pumpAndSettle();
      await tester.tapLabel('Bima');
      await tester.tapLabel('Berikan kepada anak');
      await tester.tapLabel('Simpan teman');
      await tester.tapLabel('Selesai');
      await tester.tapLabel('Perjalananku');
      expect(find.text('Jeruk bertambah'), findsOneWidget);
    },
  );

  testWidgets('each stage has labeled controls with accessible tap targets', (
    tester,
  ) async {
    await tester.launch();
    Future<void> checkPage() async {
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
    }

    for (final action in [
      'Sudah punya akun',
      'Lanjutkan masuk',
      'Tambah profil',
      'Saya setuju',
      'Tulis nama',
    ]) {
      await tester.tapLabel(action);
      await checkPage();
    }
    await tester.enterText(find.byType(TextField), 'Anisa');
    await tester.pumpAndSettle();
    await checkPage();
    for (final action in [
      'Pilih avatar',
      'Jeruk',
      'Kelas 4',
      'Aku siap!',
      'Bilu',
      'Simpan teman',
    ]) {
      await tester.tapLabel(action);
      await checkPage();
    }
  });

  testWidgets('main choices stay in reach on a 320 × 568 phone', (
    tester,
  ) async {
    await tester.launch(size: const Size(320, 568));
    tester.view.padding = const FakeViewPadding(top: 24, bottom: 16);
    await tester.pumpAndSettle();
    await tester.startProfile();
    expect(find.text('Tulis nama').hitTestable(), findsOneWidget);
    await tester.tapLabel('Tulis nama');
    tester.view.viewInsets = const FakeViewPadding(bottom: 238);
    await tester.enterText(find.byType(TextField), 'Ayu');
    await tester.pumpAndSettle();
    expect(
      tester.getBottomLeft(find.byType(FilledButton)).dy,
      lessThanOrEqualTo(330),
    );
    await tester.tapLabel('Pilih avatar');
    tester.view.resetViewInsets();
    await tester.pumpAndSettle();
    expect(find.text('Bumi').hitTestable(), findsOneWidget);
    await tester.tapLabel('Bumi');
    expect(find.text('Kelas 6').hitTestable(), findsOneWidget);
    await tester.tapLabel('Kelas 6');
    expect(find.text('Aku siap!').hitTestable(), findsOneWidget);
    await tester.tapLabel('Aku siap!');
    final speech = find.text('Aku Rubi. Ayo main!');
    final visibleHeight =
        tester.getBottomLeft(speech).dy - tester.getTopLeft(speech).dy;
    expect(visibleHeight, greaterThanOrEqualTo(20));
    expect(find.text('Simpan teman').hitTestable(), findsOneWidget);
    expect(
      tester.getBottomLeft(find.byType(FilledButton)).dy,
      lessThanOrEqualTo(552),
    );
  });

  testWidgets(
    'a profile only joins the family after saving, even on repeated saves',
    (tester) async {
      await tester.launch();
      await tester.tapLabel('Sudah punya akun');
      await tester.tapLabel('Lanjutkan masuk');
      await tester.tapLabel('Tambah profil');
      await tester.tapLabel('Saya setuju');
      await tester.fillName('Ayu');
      await tester.tapLabel('Bumi');
      await tester.tapLabel('Kelas 3');
      await tester.tapLabel('Aku siap!');
      await tester.tapLabel('Bilu');
      for (var page = 0; page < 6; page++) {
        await tester.backOne();
      }
      expect(find.text('Siapa yang belajar?'), findsOneWidget);
      expect(find.text('Ayu'), findsNothing);
      await tester.tapLabel('Tambah profil');
      await tester.tapLabel('Saya setuju');
      await tester.fillName('Ayu');
      await tester.tapLabel('Jeruk');
      await tester.tapLabel('Kelas 4');
      await tester.tapLabel('Aku siap!');
      await tester.tapLabel('Simpan teman');
      await tester.tapLabel('Bilu');
      await tester.tapLabel('Simpan teman');
      await tester.tapLabel('Selesai');
      expect(find.text('Mau belajar apa?'), findsOneWidget);
      await tester.backOne();
      await tester.tapLabel('Sudah punya akun');
      await tester.tapLabel('Lanjutkan masuk');
      expect(find.text('Ayu'), findsOneWidget);
    },
  );

  testWidgets('rapid taps on a grade open a single handoff', (tester) async {
    await tester.launch();
    await tester.startProfile();
    await tester.fillName('Raya');
    await tester.tapLabel('Jeruk');
    final grade = find.text('Kelas 3');
    await tester.tap(grade);
    await tester.pump(const Duration(milliseconds: 45));
    await tester.tapAt(tester.getCenter(grade));
    await tester.pumpAndSettle();
    expect(find.text('Sekarang giliran anak'), findsOneWidget);
    await tester.backOne();
    expect(find.text('Sekarang kelas berapa?'), findsOneWidget);
  });

  testWidgets(
    'leaving a second grade choice unfinished preserves the saved grade',
    (tester) async {
      await tester.launch();
      await tester.tapLabel('Sudah punya akun');
      await tester.tapLabel('Lanjutkan masuk');
      await tester.tapLabel('Tambah profil');
      await tester.tapLabel('Saya setuju');
      await tester.fillName('Ayu');
      await tester.tapLabel('Bumi');
      await tester.tapLabel('Kelas 4');
      await tester.tapLabel('Aku siap!');
      await tester.tapLabel('Simpan teman');
      await tester.backOne();
      await tester.backOne();
      await tester.tapLabel('Kelas 5');
      for (var i = 0; i < 5; i++) {
        await tester.backOne();
      }
      expect(find.text('Ayu'), findsOneWidget);
      expect(find.text('Kelas 4'), findsOneWidget);
    },
  );

  testWidgets('go_router tracks consent and rejects missing profile drafts', (
    tester,
  ) async {
    await tester.launch();
    final router = GoRouter.of(tester.element(find.text('Mulai bersama')));
    await tester.tapLabel('Mulai bersama');
    await tester.tapLabel('Lanjutkan masuk');
    expect(router.state.uri.path, '/consent');
    router.go('/companion');
    await tester.pumpAndSettle();
    expect(find.text('Mulai bersama'), findsOneWidget);
  });

  testWidgets('locked levels cannot open through a direct route', (
    tester,
  ) async {
    await tester.launch();
    final router = GoRouter.of(tester.element(find.text('Mulai bersama')));
    final game = (
      child: ChildProfile('Dara', Avatar.earth, 3),
      path: catalog.firstWhere(
        (p) => p.grades.contains(3) && p.levels.length > 1,
      ),
    );
    for (final route in ['/level', '/download', '/lesson']) {
      router.go(route, extra: (game: game, number: 2));
      await tester.pumpAndSettle();
      expect(find.text('Mulai bersama'), findsOneWidget);
    }
  });

  testWidgets('a direct family link still opens parent access first', (
    tester,
  ) async {
    await tester.launch();
    final router = GoRouter.of(tester.element(find.text('Mulai bersama')));
    router.go('/profiles');
    await tester.pumpAndSettle();
    expect(find.text('Masuk sebagai orang tua'), findsOneWidget);
    expect(find.text('Dara'), findsNothing);
    await tester.tapLabel('Lanjutkan masuk');
    expect(find.text('Siapa yang belajar?'), findsOneWidget);
  });
}
