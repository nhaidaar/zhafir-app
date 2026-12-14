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
  final child = ChildProfile('Dara', Avatar.earth, 3);
  var exits = 0;
  var reviews = 0;
  setUp(() {
    exits = 0;
    reviews = 0;
  });
  setUpAll(() async {
    final paths = await loadSubjectCatalog(rootBundle);
    path = paths.singleWhere(
      (p) => p.subject == 'Matematika' && p.grades.contains(3),
    );
    await (FontLoader(
      'DM Sans',
    )..addFont(rootBundle.load('assets/fonts/DMSans.ttf'))).load();
  });

  Widget app({ChildProfile? profile, int number = 1}) => ProviderScope(
    child: MaterialApp(
      theme: AppTheme.light,
      home: PracticeView(
        game: (child: profile ?? child, path: path),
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
      expect(find.text('Latihan selesai!'), findsOneWidget);
      expect(find.text(path.levels.first.lesson.explanation), findsOneWidget);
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
    await tester.choose('Lihat petunjuk');
    expect(find.text(path.levels[1].lesson.material), findsOneWidget);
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
