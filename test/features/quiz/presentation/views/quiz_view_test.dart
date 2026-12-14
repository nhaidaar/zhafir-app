import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/core/theme/app_theme.dart';
import 'package:zhafir/features/quiz/data/quiz_catalog.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/features/quiz/presentation/views/quiz_view.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late StudyPath path;
  late List<Question> questions;
  final dara = ChildProfile('Dara', Avatar.bird, 3);
  setUpAll(() async {
    path = (await loadSubjectCatalog(rootBundle))
        .singleWhere((p) => p.id == 'b-mtk');
    questions = (await loadQuizCatalog(rootBundle))['b-mtk-1']!.questions;
    await (FontLoader(
      'DM Sans',
    )..addFont(rootBundle.load('assets/fonts/DMSans.ttf'))).load();
  });
  int exits = 0;
  Widget app({ChildProfile? child, int count = 2}) => ProviderScope(
    child: MaterialApp(
      theme: AppTheme.light,
      home: QuizView(
        game: (child: child ?? dara, path: path),
        number: 1,
        quiz: Quiz(
          questions: questions,
          count: count,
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
