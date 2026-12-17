import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:zhafir/app/zhafir_app.dart';
import 'package:zhafir/core/routes/subject_routes.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/features/quiz/domain/quiz_attempt.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late List<StudyPath> paths;
  late ProviderContainer scope;
  final child = ChildProfile('Ayu', Avatar.bird, 1);

  setUpAll(() async {
    paths = (await loadSubjectCatalog(rootBundle))
        .where((p) => p.grades.contains(1))
        .toList();
    await (FontLoader(
      'DM Sans',
    )..addFont(rootBundle.load('assets/fonts/DMSans.ttf'))).load();
  });

  setUp(() {
    scope = ProviderContainer.test(
      overrides: [subjectCatalogProvider.overrideWith((_) => paths)],
    );
  });

  void complete(
    StudyPath path,
    int level, {
    ChildProfile? profile,
    bool late = false,
  }) {
    const quiz = Quiz(
      count: 1,
      seconds: 90,
      questions: [
        Question(
          id: 'check',
          type: ActivityType.trueFalse,
          prompt: 'Dua lebih dari satu.',
          explanation: 'Dua lebih banyak dari satu.',
          hint: 'Hitung jarimu.',
          options: ['Benar', 'Salah'],
          answers: ['Benar'],
        ),
      ],
    );
    final attempt = QuizAttempt.start(quiz)
        .submit(['Benar'], usedHint: false, onTime: !late);
    final game = (child: profile ?? child, path: path);
    scope
        .read(quizResultsControllerProvider.notifier)
        .record(levelKey(game, level), attempt, path, level);
  }

  Future<GoRouter> open(
    WidgetTester tester, {
    Size size = const Size(390, 844),
    double scale = 1,
  }) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = size;
    tester.platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(
      UncontrolledProviderScope(container: scope, child: const ZhafirApp()),
    );
    await tester.pumpAndSettle();
    final router = GoRouter.of(tester.element(find.text('Mulai bersama')));
    router.push('/progress', extra: child);
    await tester.pumpAndSettle();
    return router;
  }

  testWidgets(
    'restored levels unlock the map without inventing local answers or paying for a replay twice',
    (tester) async {
      final game = (child: child, path: paths.first);
      final first = levelKey(game, 1);
      final second = levelKey(game, 2);
      scope.read(syncedScoresProvider.notifier).restore({
        first: (xp: 23, stars: 2),
        second: (xp: 0, stars: 1),
        (child: 'sibling', grade: 1, path: first.path, level: first.level): (
          xp: 35,
          stars: 3,
        ),
      });
      final router = await open(tester);
      expect(find.text('23 XP'), findsOneWidget);
      expect(find.text('2 dari 6 level selesai'), findsOneWidget);
      await tester.pick('Lencanaku');
      expect(find.text('2 dari 6 lencana'), findsOneWidget);
      expect(find.text('23 dari 50 XP'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      await tester.pick('Riwayat kuis');
      expect(find.text('Belum ada jawaban di perangkat ini'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      complete(paths.first, 1);
      complete(paths.first, 1);
      await tester.pumpAndSettle();
      final local = scope.read(quizResultsControllerProvider);
      expect(local.map((e) => e.result.earned), [12, 0]);
      expect(find.text('35 XP'), findsOneWidget);
    },
  );

  testWidgets(
    'the sticker book follows existing badges, including restored and zero-XP levels',
    (tester) async {
      final key = levelKey((child: child, path: paths.first), 1);
      scope.read(syncedScoresProvider.notifier).restore({
        key: (xp: 0, stars: 1),
      });
      final router = await open(tester, size: const Size(320, 568), scale: 2);
      await tester.pick('Buku stiker');
      expect(find.text('1 dari 6 stiker'), findsOneWidget);
      expect(find.text('Stiker Beru'), findsOneWidget);
      expect(find.text('Raih 3 bintang dalam satu kuis.'), findsOneWidget);
      for (final path in paths) {
        complete(path, 1);
        complete(path, 2);
      }
      await tester.pumpAndSettle();
      expect(find.text('6 dari 6 stiker'), findsOneWidget);
      expect(find.textContaining(RegExp('^Stiker ')), findsNWidgets(6));
      router.push('/stickers', extra: ChildProfile('Ayu', Avatar.bird, 1));
      await tester.pumpAndSettle();
      expect(find.text('0 dari 6 stiker'), findsOneWidget);
    },
  );

  testWidgets('daily progress counts a zero XP quiz and a replay once', (
    tester,
  ) async {
    complete(paths.first, 1, late: true);
    complete(paths.first, 1, late: true);
    await open(tester);
    expect(find.text('1 hari berturut-turut'), findsOneWidget);
    expect(find.text('Rekor 1 hari'), findsOneWidget);
    expect(find.text('10 koin'), findsOneWidget);
  });

  testWidgets(
    'preview confirms a purchase once and lets the child wear or remove it',
    (tester) async {
      complete(paths.first, 1, late: true);
      complete(paths.first, 1);
      await open(tester, size: const Size(320, 568), scale: 2);
      await tester.pick('Toko aksesori');
      await tester.pick('Beli pita');
      await tester.pick('Batal');
      expect(find.text('10 koin'), findsOneWidget);
      await tester.pick('Beli pita');
      await tester.pick('Gunakan 10 koin');
      expect(find.text('0 koin'), findsOneWidget);
      await tester.pick('Pakai pita');
      expect(find.text('Lepas pita'), findsOneWidget);
      tester.view.physicalSize = const Size(1024, 768);
      await tester.pumpAndSettle();
      await tester.pick('Lepas pita');
      expect(find.text('Pakai pita'), findsOneWidget);
      expect(find.text('Beli pita'), findsNothing);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('large type keeps map names and the back destination intact', (
    tester,
  ) async {
    await open(tester, size: const Size(320, 568), scale: 2);
    final name = find.text('Matematika');
    await tester.ensureVisible(name);
    await tester.pumpAndSettle();
    expect(tester.getSize(name).height, lessThanOrEqualTo(48));
    await tester.pick('Lencanaku');
    expect(
      tester.getSize(find.text('Kemajuanku')).height,
      lessThanOrEqualTo(40),
    );
    final last = find.text('Kumpulkan 150 XP.');
    await tester.ensureVisible(last);
    await tester.pumpAndSettle();
    expect(last.hitTestable(), findsOneWidget);
    expect(find.byTooltip('Kembali').hitTestable(), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('badges track 50, 100 and 150 XP without adding points', (
    tester,
  ) async {
    final router = await open(tester);
    await tester.pick('Lencanaku');
    for (final (i, goal) in [
      '50 dari 100 XP',
      '100 dari 150 XP',
      'Semua target XP tercapai!',
    ].indexed) {
      complete(paths[i], 1);
      complete(paths[i], 2);
      await tester.pumpAndSettle();
      expect(find.text('${4 + i} dari 6 lencana'), findsOneWidget);
      expect(find.text(goal), findsOneWidget);
    }
    complete(paths.first, 1);
    await tester.pumpAndSettle();
    expect(find.text('6 dari 6 lencana'), findsOneWidget);
    router.pop();
    await tester.pumpAndSettle();
    expect(find.text('150 XP'), findsOneWidget);
    expect(find.text('6 dari 6 level selesai'), findsOneWidget);
  });

  testWidgets(
    'tablet rotation keeps the map list and badge collection in reach',
    (tester) async {
      complete(paths.first, 1);
      await open(tester, size: const Size(768, 1024));
      tester.view.physicalSize = const Size(1080, 768);
      await tester.pumpAndSettle();
      final metric = tester.getRect(find.text('35 XP'));
      final subject = tester.getRect(find.text('Matematika'));
      expect(metric.right, lessThan(540));
      expect(subject.left, greaterThan(540));
      await tester.pick('Lencanaku');
      expect(find.text('Kumpulkan 150 XP.').hitTestable(), findsOneWidget);
      expect(
        tester.getCenter(find.text('Langkah pertama')).dy,
        tester.getCenter(find.text('Tiga bintang')).dy,
      );
      tester.view.physicalSize = const Size(768, 1024);
      await tester.pumpAndSettle();
      expect(find.text('2 dari 6 lencana'), findsOneWidget);
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'matching sibling names keep badges and answers private, grades keep their own maps',
    (tester) async {
      final sibling = ChildProfile(child.name, child.avatar, child.grade);
      final promoted = ChildProfile(
        'Laras',
        child.avatar,
        2,
        Companion.bilu,
        null,
        child.id,
      );
      complete(paths.first, 1);
      complete(paths.first, 2);
      final router = await open(tester);
      router.push('/progress', extra: sibling);
      await tester.pumpAndSettle();
      expect(find.text('0 XP'), findsOneWidget);
      await tester.pick('Lencanaku');
      expect(find.text('0 dari 6 lencana'), findsOneWidget);
      router.pop();
      await tester.pumpAndSettle();
      await tester.pick('Riwayat kuis');
      expect(find.text('Belum ada kuis yang selesai'), findsOneWidget);
      router.go('/progress', extra: promoted);
      await tester.pumpAndSettle();
      expect(find.text('50 XP'), findsOneWidget);
      expect(find.text('0 dari 2 level  ·  0 XP'), findsNWidgets(3));
      complete(paths.first, 1, profile: promoted);
      await tester.pumpAndSettle();
      expect(find.text('85 XP'), findsOneWidget);
      expect(find.text('1 dari 6 level selesai'), findsOneWidget);
      await tester.pick('Riwayat kuis');
      expect(find.text('Kelas 1 · Percobaan 1'), findsNWidgets(2));
      expect(find.text('Kelas 2 · Percobaan 1'), findsOneWidget);
    },
  );

  testWidgets(
    'progress, badge and review controls have accessible labels and touch targets',
    (tester) async {
      complete(paths.first, 1);
      final router = await open(tester);
      Future<void> check() async {
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(iOSTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
      }

      await check();
      for (final label in ['Buku stiker', 'Toko aksesori']) {
        await tester.pick(label);
        await check();
        router.pop();
        await tester.pumpAndSettle();
      }
      await tester.pick('Lencanaku');
      await check();
      router.pop();
      await tester.pumpAndSettle();
      await tester.pick('Riwayat kuis');
      await check();
      await tester.pick('Kelas 1 · Percobaan 1');
      await check();
    },
  );

  testWidgets(
    'long history loads nearby attempts and keeps the reading position after review',
    (tester) async {
      for (var i = 0; i < 40; i++) {
        complete(paths.first, 1, late: i == 0);
      }
      await open(tester);
      await tester.pick('Riwayat kuis');
      final oldest = find.text('Kelas 1 · Percobaan 1');
      expect(find.text('Kelas 1 · Percobaan 40').hitTestable(), findsOneWidget);
      expect(oldest, findsNothing);
      await tester.scrollUntilVisible(oldest, 540);
      await tester.pumpAndSettle();
      await tester.pick('Kelas 1 · Percobaan 1');
      expect(find.text('Dijawab setelah waktu habis.'), findsOneWidget);
      await tester.pick('Kembali ke riwayat');
      expect(oldest.hitTestable(), findsOneWidget);
    },
  );

  testWidgets(
    'late answers, a better replay and a zero-XP replay stay separate and newest first',
    (tester) async {
      complete(paths.first, 1, late: true);
      final router = await open(tester);
      expect(find.text('1 dari 6 level selesai'), findsOneWidget);
      expect(find.text('0 XP'), findsOneWidget);
      complete(paths.last, 1);
      complete(paths.first, 1);
      complete(paths.first, 1);
      await tester.pumpAndSettle();
      expect(find.text('70 XP'), findsOneWidget);
      await tester.pick('Riwayat kuis');
      final newest = find.text('Kelas 1 · Percobaan 3');
      final middle = find.text('Kelas 1 · Percobaan 2');
      expect(
        tester.getTopLeft(newest).dy,
        lessThan(tester.getTopLeft(middle).dy),
      );
      expect(
        tester.getTopLeft(middle).dy,
        lessThan(tester.getTopLeft(find.text('Pancasila · Level 1')).dy),
      );
      expect(find.text('+0 XP'), findsNWidgets(2));
      await tester.pick('Kelas 1 · Percobaan 3');
      expect(find.text('Dijawab setelah waktu habis.'), findsNothing);
      await tester.pick('Kembali ke riwayat');
      await tester.tap(find.text('Kelas 1 · Percobaan 1').last);
      await tester.pumpAndSettle();
      expect(find.text('Dijawab setelah waktu habis.'), findsOneWidget);
      await tester.pick('Kembali ke riwayat');
      router.pop();
      await tester.pumpAndSettle();
      await tester.pick('Lencanaku');
      expect(find.text('3 dari 6 lencana'), findsOneWidget);
    },
  );
}

extension on WidgetTester {
  Future<void> pick(String label) async {
    final target = find.text(label);
    await ensureVisible(target);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
  }
}
