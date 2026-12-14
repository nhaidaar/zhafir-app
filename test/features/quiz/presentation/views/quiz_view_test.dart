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
  Widget app({ChildProfile? child, int count = 2, int? seconds, bool? hints}) =>
      ProviderScope(
        overrides: [
          quizClockProvider.overrideWithValue(
            TestWidgetsFlutterBinding.instance.clock.stopwatch,
          ),
        ],
        child: MaterialApp(
          theme: AppTheme.light,
          home: QuizView(
            game: (child: child ?? dara, path: path),
            number: 1,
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
