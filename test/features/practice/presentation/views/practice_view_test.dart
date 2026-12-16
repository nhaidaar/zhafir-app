import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/features/practice/presentation/views/practice_view.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StudyPath path;
  late List<StudyPath> paths;
  final child = ChildProfile('Dara', Avatar.earth, 3);
  var exits = 0;
  var reviews = 0;
  setUp(() {
    exits = 0;
    reviews = 0;
  });
  setUpAll(() async {
    paths = await loadSubjectCatalog(rootBundle);
    path = paths.singleWhere(
      (p) => p.subject == 'Matematika' && p.grades.contains(3),
    );
    await (FontLoader(
      'DM Sans',
    )..addFont(rootBundle.load('assets/fonts/DMSans.ttf'))).load();
  });

  Widget app({StudyPath? subject, ChildProfile? profile, int number = 1}) =>
      ProviderScope(
        child: MaterialApp(
          theme: AppTheme.light,
          home: PracticeView(
            game: (child: profile ?? child, path: subject ?? path),
            number: number,
            onReadMaterial: () => reviews++,
            onExit: () => exits++,
            onQuiz: () {},
          ),
        ),
      );

  testWidgets(
    'each basket counts once, then practice allows retries and replay',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(390, 844);
      addTearDown(tester.view.reset);
      await tester.pumpWidget(app());
      await tester.pumpAndSettle();
      expect(
        tester.getRect(find.bySemanticsLabel('Tahap 2 dari 3')),
        const Rect.fromLTWH(24, 112, 342, 12),
      );
      expect(
        tester.getTopLeft(find.text('Latihan')).dy -
            tester.getBottomLeft(find.text('Level 1')).dy,
        4,
      );
      expect(find.text('0 jeruk'), findsOneWidget);
      await tester.choose('2');
      await tester.choose('2');
      expect(find.text('2 jeruk'), findsOneWidget);
      await tester.choose('Hitung semua dulu');
      expect(find.text('8 jeruk'), findsNothing);
      await tester.choose('1');
      await tester.choose('3');
      expect(find.text('6 jeruk'), findsOneWidget);
      await tester.choose('Pilih jawaban');
      await tester.choose('8 jeruk');
      expect(find.text('Coba sekali lagi, yuk!'), findsOneWidget);
      await tester.choose('Coba lagi');
      await tester.choose('6 jeruk');
      expect(find.text('Lanjut ke kuis'), findsNothing);
      expect(find.text('Latihan 2 dari 2'), findsOneWidget);
      await tester.choose('6 jeruk');
      await tester.choose('Coba lagi');
      expect(find.text('Latihan 2 dari 2'), findsOneWidget);
      await tester.choose('8 jeruk');
      expect(find.text('Latihan selesai!'), findsOneWidget);
      expect(find.text('4 × 2 = 8. Jadi, ada 8 jeruk.'), findsOneWidget);
      expect(find.textContaining('XP'), findsNothing);
      await tester.choose('Coba sekali lagi');
      expect(find.text('0 jeruk'), findsOneWidget);
    },
  );
  testWidgets('a paused count belongs to one profile, grade and level', (
    tester,
  ) async {
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.choose('3');
    await tester.binding.handlePopRoute();
    await tester.pumpAndSettle();
    await tester.choose('Simpan dan keluar');
    expect(exits, 1);
    await tester.pumpWidget(
      app(profile: ChildProfile('Dara', Avatar.earth, 3)),
    );
    await tester.pumpAndSettle();
    expect(find.text('0 jeruk'), findsOneWidget);
    await tester.pumpWidget(
      app(
        profile: ChildProfile(
          'Dara',
          Avatar.earth,
          4,
          Companion.rubi,
          null,
          child.id,
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('0 jeruk'), findsOneWidget);
    await tester.pumpWidget(app(number: 2));
    await tester.pumpAndSettle();
    expect(find.text('Sudah dihitung'), findsNothing);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    expect(find.text('2 jeruk'), findsOneWidget);
  });

  for (final (id, action, correct) in [
    ('c-alam-1', 'Putar Bumi', 'Bumi berputar pada porosnya'),
    ('c-mtk-1', 'Ambil 1/4 kue', '3/4 kue'),
  ]) {
    testWidgets(
      '$id requires the practice action before answering and on replay',
      (tester) async {
        final subject = paths.firstWhere((p) => p.levels.first.id == id);
        await tester.pumpWidget(app(subject: subject));
        await tester.pumpAndSettle();
        expect(find.text(correct), findsNothing);
        await tester.choose(action);
        await tester.choose(correct);
        expect(find.text('Lanjut ke kuis'), findsOneWidget);
        await tester.choose('Coba sekali lagi');
        expect(find.text(correct), findsNothing);
      },
    );
  }

  testWidgets('compare the village by picture or by answer', (tester) async {
    final village = paths.firstWhere((p) => p.levels.first.id == 'b-sjr-1');
    await tester.pumpWidget(app(subject: village));
    await tester.pumpAndSettle();
    expect(find.text('Dulu'), findsOneWidget);
    expect(find.text('Kini'), findsOneWidget);
    await tester.tap(find.bySemanticsLabel('Dulu, rumah biru'));
    await tester.pumpAndSettle();
    await tester.choose('Coba lagi');
    await tester.tap(find.bySemanticsLabel('Kini, jalan aspal'));
    await tester.pumpAndSettle();
    expect(find.text('Lanjut ke kuis'), findsOneWidget);
    await tester.choose('Coba sekali lagi');
    await tester.choose('Permukaan jalan');
    expect(find.text('Lanjut ke kuis'), findsOneWidget);
  });

  testWidgets('choice practice offers a hint and review on a small phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pumpWidget(app(number: 2));
    await tester.pumpAndSettle();
    expect(find.text('2 jeruk'), findsNothing);
    expect(tester.getSize(find.text('Teman 1')).height, lessThan(60));
    await tester.choose('Bagikan ke 4 teman');
    expect(find.text('Sisa 4 jeruk'), findsOneWidget);
    expect(find.bySemanticsLabel('Teman 1, 1 jeruk'), findsOneWidget);
    await tester.pumpWidget(app());
    await tester.pumpAndSettle();
    await tester.pumpWidget(app(number: 2));
    await tester.pumpAndSettle();
    expect(find.text('Sisa 4 jeruk'), findsOneWidget);
    await tester.choose('Bagikan ke 4 teman');
    await tester.choose('Lihat petunjuk');
    expect(find.text(path.levels[1].lesson!.material), findsOneWidget);
    await tester.choose('4 jeruk');
    await tester.choose('Baca materi');
    expect(reviews, 1);
    await tester.choose('2 jeruk');
    await tester.choose('Kembali ke peta');
    expect(exits, 1);
  });
}

extension on WidgetTester {
  Future<void> choose(String text) async {
    final target = find.text(text);
    await ensureVisible(target);
    await pumpAndSettle();
    await tap(target);
    await pumpAndSettle();
  }
}
