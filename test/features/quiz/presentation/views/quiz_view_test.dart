import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/features/quiz/data/quiz_catalog.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/features/quiz/presentation/views/quiz_view.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/illustration_asset.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StudyPath path;
  late List<StudyPath> paths;
  late List<Question> questions;
  final dara = ChildProfile('Dara', Avatar.bird, 3);
  setUpAll(() async {
    paths = await loadSubjectCatalog(rootBundle);
    path = paths.singleWhere((p) => p.id == 'b-mtk');
    questions = (await loadQuizCatalog(rootBundle))['b-mtk-1']!.questions;
    await (FontLoader(
      'DM Sans',
    )..addFont(rootBundle.load('assets/fonts/DMSans.ttf'))).load();
  });
  int exits = 0;
  Widget app({
    ChildProfile? child,
    int count = 2,
    int? seconds,
    bool? hints,
    int number = 1,
  }) => ProviderScope(
    overrides: [
      quizClockProvider.overrideWithValue(
        TestWidgetsFlutterBinding.instance.clock.stopwatch,
      ),
    ],
    child: MaterialApp(
      theme: AppTheme.light,
      home: QuizView(
        paths: paths,
        game: (child: child ?? dara, path: path),
        number: number,
        quiz: Quiz(
          questions: questions,
          count: count,
          seconds: seconds,
          hints: hints,
          shuffle: false,
          shuffleChoices: false,
        ),
        onBack: () {},
        onExit: () => exits++,
        exitLabel: 'Kembali ke peta',
      ),
    ),
  );

  testWidgets(
    'finishing another map never celebrates a first-map badge already restored on a different subject',
    (tester) async {
      tester.sizeFor(const Size(390, 844));
      await tester.pumpWidget(app(count: 1, number: 2));
      final scope = ProviderScope.containerOf(
        tester.element(find.byType(QuizView)),
        listen: false,
      );
      final other = paths.firstWhere((p) => p.id == 'b-bhs');
      scope.read(syncedScoresProvider.notifier).restore({
        levelKey((child: dara, path: path), 1): (xp: 0, stars: 1),
        levelKey((child: dara, path: other), 1): (xp: 0, stars: 1),
        levelKey((child: dara, path: other), 2): (xp: 0, stars: 1),
      });
      await tester.pumpAndSettle();
      await tester.pick('Mulai kuis');
      await tester.pick('8 jeruk');
      await tester.pick('Lihat hasil');
      expect(find.text('Peta selesai!'), findsOneWidget);
      expect(find.text('1 lencana baru!'), findsOneWidget);
    },
  );

  testWidgets('the timed quiz keeps the clock, question and progress aligned', (
    tester,
  ) async {
    tester.sizeFor(const Size(390, 844));
    await tester.pumpWidget(app(seconds: 90, count: 3));
    await tester.pumpAndSettle();
    await tester.pick('Mulai kuis');
    final title = find.text('Soal 1 dari 3');
    expect(tester.getCenter(title), const Offset(160, 76));
    expect(tester.getCenter(find.text('01:30')), const Offset(320, 64));
    expect(
      tester.getRect(find.bySemanticsLabel('Kemajuan kuis')),
      const Rect.fromLTWH(24, 114, 342, 10),
    );
  });

  testWidgets(
    'progress fills between questions without moving the pinned controls',
    (tester) async {
      tester.sizeFor(const Size(390, 844));
      await tester.pumpWidget(app(count: 3));
      await tester.pumpAndSettle();
      await tester.pick('Mulai kuis');
      await tester.pick('8 jeruk');
      final pause = tester.getRect(find.byTooltip('Jeda'));
      final fill = find.descendant(
        of: find.bySemanticsLabel('Kemajuan kuis'),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is DecoratedBox &&
              widget.decoration is ShapeDecoration &&
              (widget.decoration as ShapeDecoration).gradient != null,
        ),
      );
      expect(tester.getSize(fill).width, closeTo(114, 1));
      await tester.tap(find.text('Soal berikutnya'));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 90));
      expect(tester.getSize(fill).width, inExclusiveRange(114, 228));
      expect(tester.getRect(find.byTooltip('Jeda')), pause);
      await tester.pumpAndSettle();
      expect(tester.getSize(fill).width, closeTo(228, 1));
    },
  );

  testWidgets(
    'a regular quiz gives a hint and immediate feedback, then saves a partial answer per child',
    (tester) async {
      tester.sizeFor(const Size(390, 844));
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(find.text('Siap ikut kuis?'), findsOneWidget);
      expect(find.text('2 soal'), findsOneWidget);
      await tester.pick('Mulai kuis');
      expect(find.text('Soal 1 dari 2'), findsOneWidget);
      await tester.pick('Lihat petunjuk');
      expect(find.text(questions.first.hint), findsOneWidget);
      await tester.pick('Coba sendiri');
      await tester.pick('6 jeruk');
      expect(find.text(questions.first.explanation), findsOneWidget);
      await tester.pick('Soal berikutnya');
      await tester.pick('3 × 2');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      await tester.pick('Simpan dan keluar');
      expect(exits, 1);
      await tester.pumpWidget(app(child: ChildProfile('Dara', Avatar.bird, 3)));
      await tester.pumpAndSettle();
      expect(find.text('Siap ikut kuis?'), findsOneWidget);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.pick('Lanjutkan kuis');
      expect(find.text('Soal 2 dari 2'), findsOneWidget);
      await tester.pick('2 + 2 + 2');
      await tester.pick('Periksa jawaban');
      expect(find.text('Benar!'), findsOneWidget);
    },
  );
  testWidgets(
    'a single quiz timer pauses in the background and on exit, then preserves the unfinished draft',
    (tester) async {
      tester.sizeFor(const Size(390, 844));
      await tester.pumpWidget(app(seconds: 90));
      await tester.pumpAndSettle();
      await tester.pump(const Duration(minutes: 3));
      expect(find.text('Kuis 90 detik'), findsOneWidget);
      await tester.pick('Mulai kuis');
      expect(find.text('01:30'), findsOneWidget);
      expect(find.text('Lihat petunjuk'), findsNothing);
      await tester.pump(const Duration(seconds: 10));
      final transition = tester.binding.handleAppLifecycleStateChanged;
      transition(AppLifecycleState.resumed);
      transition(AppLifecycleState.inactive);
      transition(AppLifecycleState.hidden);
      transition(AppLifecycleState.paused);
      await tester.pump(const Duration(minutes: 2));
      transition(AppLifecycleState.hidden);
      transition(AppLifecycleState.inactive);
      transition(AppLifecycleState.resumed);
      await tester.pumpAndSettle();
      expect(find.text('01:20'), findsOneWidget);
      await tester.pick('8 jeruk');
      await tester.pick('Kirim jawaban');
      expect(find.text(questions.first.explanation), findsNothing);
      expect(find.text('Soal 2 dari 2'), findsOneWidget);
      await tester.pick('3 × 2');
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(find.text('Waktu dijeda'), findsOneWidget);
      await tester.pump(const Duration(minutes: 3));
      await tester.pick('Lanjutkan kuis');
      await tester.pump(const Duration(seconds: 81));
      await tester.pumpAndSettle();
      expect(find.text('Waktu habis'), findsOneWidget);
      expect(find.textContaining('17 XP'), findsOneWidget);
      await tester.pick('Lanjutkan sisa soal');
      await tester.pump(const Duration(minutes: 3));
      expect(find.text('Soal 2 dari 2'), findsOneWidget);
      await tester.pick('2 + 2 + 2');
      await tester.pick('Kirim jawaban');
      expect(find.text('Waktu habis'), findsNothing);
      expect(find.text('Soal 2 dari 2'), findsNothing);
    },
  );

  testWidgets(
    'an enabled timed hint stops the clock and saves the same question',
    (tester) async {
      tester.sizeFor(const Size(320, 568));
      await tester.pumpWidget(app(seconds: 10, hints: true));
      await tester.pumpAndSettle();
      await tester.pick('Mulai kuis');
      await tester.pick('Lihat petunjuk');
      await tester.pump(const Duration(seconds: 20));
      await tester.pick('Coba sendiri');
      expect(find.text(questions.first.prompt), findsOneWidget);
      await tester.pump(const Duration(seconds: 10));
      expect(find.text('Waktu habis'), findsOneWidget);
    },
  );
  testWidgets(
    'review explanations, retry only misses, replay for stars and keep the XP cap',
    (tester) async {
      tester.sizeFor(const Size(390, 844));
      await tester.pumpWidget(app(count: 1));
      await tester.pumpAndSettle();
      await tester.pick('Mulai kuis');
      await tester.pick('6 jeruk');
      await tester.pick('Lihat hasil');
      expect(find.text('1 soal lagi'), findsOneWidget);
      await tester.pick('Lihat pembahasan');
      expect(find.text(questions.first.explanation), findsOneWidget);
      await tester.pick('Kembali ke hasil');
      await tester.pick('Coba lagi');
      expect(find.text('Perbaikan'), findsOneWidget);
      expect(find.text('Soal 1 dari 1'), findsOneWidget);
      await tester.pick('8 jeruk');
      await tester.pick('Lihat hasil');
      expect(find.text('Level 1 selesai!'), findsOneWidget);
      expect(find.text('Kebun jeruk'), findsOneWidget);
      expect(find.text('Level 2 terbuka!'), findsOneWidget);
      expect(find.text('+35 XP'), findsOneWidget);
      expect(find.text('Koinmu sekarang 10'), findsOneWidget);
      expect(find.text('1 lencana baru!'), findsOneWidget);
      expect(find.bySemanticsLabel('1 dari 3 bintang'), findsOneWidget);
      await tester.pick('Main lagi');
      await tester.pick('Mulai kuis');
      await tester.pick('8 jeruk');
      await tester.pick('Lihat hasil');
      expect(find.text('+0 XP'), findsOneWidget);
      expect(find.bySemanticsLabel('3 dari 3 bintang'), findsOneWidget);
      expect(find.text('Rekor baru!'), findsOneWidget);
      expect(find.text('Koinmu sekarang 10'), findsOneWidget);
      expect(find.text('Level 2 terbuka!'), findsNothing);
      expect(find.text('1 lencana baru!'), findsOneWidget);
      await tester.pick('Main lagi');
      await tester.pick('Mulai kuis');
      await tester.pick('8 jeruk');
      await tester.pick('Lihat hasil');
      expect(find.textContaining('lencana baru'), findsNothing);
      expect(find.text('+0 XP'), findsOneWidget);
    },
  );

  testWidgets(
    'switching back to a child shows a still recap until they finish a new attempt',
    (tester) async {
      tester.sizeFor(const Size(390, 844));
      await tester.pumpWidget(app(count: 1));
      await tester.pumpAndSettle();
      await tester.pick('Mulai kuis');
      await tester.pick('6 jeruk');
      await tester.pick('Lihat hasil');
      await tester.pick('Coba lagi');
      await tester.pick('8 jeruk');
      await tester.pick('Lihat hasil');
      expect(find.text('1 lencana baru!'), findsOneWidget);

      await tester.pumpWidget(
        app(child: ChildProfile('Bima', Avatar.bird, 3), count: 1),
      );
      await tester.pumpAndSettle();
      expect(find.text('Siap ikut kuis?'), findsOneWidget);
      await tester.pumpWidget(app(count: 1));
      await tester.pumpAndSettle();
      expect(find.text('Hasil terakhir'), findsOneWidget);
      expect(find.textContaining('lencana baru'), findsNothing);
      expect(find.bySemanticsLabel('1 dari 3 bintang'), findsOneWidget);
      final art = tester
          .widgetList<IllustrationAsset>(find.byType(IllustrationAsset))
          .map((asset) => asset.asset);
      expect(art, contains('characters/beru-ready'));
      expect(art, isNot(contains('objects/sunbeams')));

      await tester.pick('Main lagi');
      await tester.pick('Mulai kuis');
      await tester.pick('8 jeruk');
      await tester.pick('Lihat hasil');
      expect(find.text('Rekor baru!'), findsOneWidget);
      expect(find.text('1 lencana baru!'), findsOneWidget);
      expect(find.text('+0 XP'), findsOneWidget);
    },
  );

  testWidgets(
    'timed results keep the best XP and stars across several replays',
    (tester) async {
      tester.sizeFor(const Size(390, 844));
      await tester.pumpWidget(app(seconds: 90));
      await tester.pumpAndSettle();
      for (final (first, earned) in [
        ('6 jeruk', 17),
        ('8 jeruk', 18),
        ('6 jeruk', 0),
      ]) {
        await tester.pick('Mulai kuis');
        await tester.pick(first);
        await tester.pick('Kirim jawaban');
        await tester.pick('2 + 2 + 2');
        await tester.pick('3 × 2');
        await tester.pick('Kirim jawaban');
        if (first == '6 jeruk') {
          await tester.pick('Coba lagi');
          await tester.pick('8 jeruk');
          await tester.pick('Lihat hasil');
        }
        expect(find.text('+$earned XP'), findsOneWidget);
        if (earned == 0) {
          expect(find.text('Makin lancar!'), findsOneWidget);
          expect(find.text('Level 2 terbuka!'), findsNothing);
        }
        await tester.pick('Main lagi');
      }
    },
  );
  testWidgets('a timed replay explains the cap and timeout shows only new XP', (
    tester,
  ) async {
    tester.sizeFor(const Size(390, 844));
    await tester.pumpWidget(app(seconds: 90, count: 1));
    await tester.pumpAndSettle();
    await tester.pick('Mulai kuis');
    await tester.pick('8 jeruk');
    await tester.pick('Kirim jawaban');
    await tester.pick('Main lagi');
    expect(find.text('XP sudah penuh'), findsOneWidget);
    await tester.pick('Mulai kuis');
    await tester.pump(const Duration(seconds: 91));
    await tester.pumpAndSettle();
    expect(find.text('Tambahan 0 XP'), findsOneWidget);
    await tester.pick('Lanjutkan sisa soal');
    await tester.pick('8 jeruk');
    await tester.pick('Kirim jawaban');
    expect(find.text('+0 XP'), findsOneWidget);
    expect(
      find.textContaining('Rekor terbaikmu · 3 bintang · 35 XP'),
      findsOneWidget,
    );
  });
  testWidgets(
    'the four choices, submit and hint fit above the phone bottom inset',
    (tester) async {
      tester.sizeFor(const Size(390, 844));
      tester.view.padding = const FakeViewPadding(top: 44, bottom: 34);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      await tester.pick('Mulai kuis');
      await tester.pick('8 jeruk');
      await tester.pick('Soal berikutnya');
      final hint = find.widgetWithText(OutlinedButton, 'Lihat petunjuk');
      final submit = find.widgetWithText(FilledButton, 'Periksa jawaban');
      expect(tester.getBottomLeft(hint).dy, lessThanOrEqualTo(810));
      expect(
        tester.getTopLeft(hint).dy - tester.getBottomLeft(submit).dy,
        greaterThanOrEqualTo(12),
      );
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    },
  );

  testWidgets(
    'large text, insets, rotation and keyboard keep typed answers accessible',
    (tester) async {
      tester.sizeFor(const Size(320, 568));
      tester.view.padding = const FakeViewPadding(top: 38, bottom: 24);
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpWidget(app(seconds: 90, count: 3));
      await tester.pumpAndSettle();
      await tester.pick('Mulai kuis');
      await tester.pick('8 jeruk');
      await tester.pick('Kirim jawaban');
      await tester.pick('3 × 2');
      await tester.pick('2 + 2 + 2');
      await tester.pick('Kirim jawaban');
      tester.view.viewInsets = const FakeViewPadding(bottom: 200);
      await tester.enterText(find.byType(TextField), '10');
      await tester.pumpAndSettle();
      final progress = find.bySemanticsLabel('Kemajuan kuis');
      expect(tester.getBottomLeft(progress).dy, lessThan(148));
      expect(find.byType(TextField).hitTestable(), findsOneWidget);
      tester.view.physicalSize = const Size(568, 320);
      tester.view.padding = const FakeViewPadding(top: 16);
      tester.view.viewInsets = const FakeViewPadding(bottom: 156);
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(progress).dy, lessThan(100));
      expect(find.byTooltip('Jeda').hitTestable(), findsOneWidget);
      expect(find.byType(EditableText).hitTestable(), findsOneWidget);
      tester.view.viewInsets = const FakeViewPadding();
      await tester.pumpAndSettle();
      expect(find.text('10'), findsOneWidget);
      await tester.pick('Kirim jawaban');
      expect(find.text('Level 1 selesai!'), findsOneWidget);
      await tester.pick('Lihat pembahasan');
      await tester.pick('Kembali ke hasil');
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'tablet rotation preserves the selection and puts choices beside the prompt',
    (tester) async {
      tester.sizeFor(const Size(768, 1024));
      await tester.pumpWidget(app(seconds: 90, count: 1));
      await tester.pumpAndSettle();
      await tester.pick('Mulai kuis');
      await tester.pick('8 jeruk');
      tester.view.physicalSize = const Size(1080, 768);
      await tester.pumpAndSettle();
      expect(tester.getCenter(find.text('Soal 1 dari 1')).dx, closeTo(540, 1));
      expect(
        tester.getTopLeft(find.byTooltip('Jeda')).dy,
        greaterThanOrEqualTo(40),
      );
      expect(
        tester.getBottomRight(find.text('Kirim jawaban')).dy,
        inInclusiveRange(605, 740),
      );
      expect(tester.getTopLeft(find.text('8 jeruk')).dx, greaterThan(540));
      expect(
        tester.getTopRight(find.text(questions.first.prompt)).dx,
        lessThan(540),
      );
      await tester.pick('Kirim jawaban');
      expect(find.text('+35 XP'), findsOneWidget);
      final stars = find.bySemanticsLabel('3 dari 3 bintang');
      expect(tester.getRect(stars).right, lessThan(540));
      expect(tester.getRect(find.text('Kebun jeruk')).left, greaterThan(540));
      expect(find.text('Kembali ke peta').hitTestable(), findsOneWidget);
    },
  );
  testWidgets(
    'Beru and the selected companion celebrate as the medal settles',
    (tester) async {
      tester.sizeFor(const Size(390, 844));
      await tester.pumpWidget(
        app(
          child: ChildProfile('Ayu', Avatar.bird, 3, Companion.bilu),
          count: 1,
        ),
      );
      await tester.pumpAndSettle();
      await tester.pick('Mulai kuis');
      await tester.pick('8 jeruk');
      await tester.tap(find.text('Lihat hasil'));
      await tester.pump();
      Finder art(String asset) => find.byWidgetPredicate(
        (widget) => widget is IllustrationAsset && widget.asset == asset,
      );
      expect(art('characters/beru-cheer'), findsOneWidget);
      expect(art('characters/bilu-cheer'), findsOneWidget);
      final medal = art('objects/medal').first;
      final initial = tester.getRect(medal);
      await tester.pump(const Duration(milliseconds: 400));
      final settled = tester.getRect(medal);
      expect(settled.width, greaterThan(initial.width));
      await tester.pump(const Duration(seconds: 1));
      expect(tester.getRect(medal), settled);
    },
  );

  testWidgets('reduced motion keeps the medal and both companions still', (
    tester,
  ) async {
    tester.sizeFor(const Size(390, 844));
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(
      app(
        child: ChildProfile('Dara', Avatar.bird, 3, Companion.luna),
        count: 1,
      ),
    );
    await tester.pumpAndSettle();
    await tester.pick('Mulai kuis');
    await tester.pick('8 jeruk');
    await tester.pick('Lihat hasil');
    final art = tester
        .widgetList<IllustrationAsset>(find.byType(IllustrationAsset))
        .map((asset) => asset.asset);
    expect(
      art,
      containsAll([
        'characters/beru-ready',
        'characters/luna-ready',
        'objects/medal',
      ]),
    );
    expect(art, isNot(contains('objects/sunbeams')));
    expect(find.text('2 lencana baru!'), findsOneWidget);
    expect(find.text('Kembali ke peta').hitTestable(), findsOneWidget);
  });
  testWidgets(
    'a renamed child keeps earned XP while a sibling starts a separate record',
    (tester) async {
      tester.sizeFor(const Size(390, 844));
      await tester.pumpWidget(app(count: 1));
      await tester.pumpAndSettle();
      await tester.pick('Mulai kuis');
      await tester.pick('8 jeruk');
      await tester.pick('Lihat hasil');
      expect(find.text('+35 XP'), findsOneWidget);
      final renamed = ChildProfile(
        'Laras',
        Avatar.bird,
        3,
        Companion.bilu,
        null,
        dara.id,
      );
      await tester.pumpWidget(app(child: renamed, count: 1));
      await tester.pumpAndSettle();
      await tester.pick('Main lagi');
      expect(find.text('XP sudah penuh'), findsOneWidget);
      await tester.pumpWidget(
        app(child: ChildProfile('Laras', Avatar.bird, 3), count: 1),
      );
      await tester.pumpAndSettle();
      expect(find.text('XP sudah penuh'), findsNothing);
      await tester.pick('Mulai kuis');
      await tester.pick('8 jeruk');
      await tester.pick('Lihat hasil');
      expect(find.text('+35 XP'), findsOneWidget);
    },
  );
}

extension on WidgetTester {
  void sizeFor(Size size) {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    addTearDown(view.reset);
  }

  Future<void> pick(String text) async {
    final finder = find.text(text);
    expect(finder, findsOneWidget);
    await ensureVisible(finder);
    await pumpAndSettle();
    await tap(finder);
    await pumpAndSettle();
  }
}
