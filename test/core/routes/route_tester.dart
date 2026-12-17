import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/app/zhafir_app.dart';
import 'package:zhafir/core/routes/subject_routes.dart';
import 'package:zhafir/features/quiz/data/quiz_catalog.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/study_path.dart';

late List<StudyPath> catalog;
late Map<String, Quiz> quizzes;

Map<String, Quiz> get shortMathQuizzes => {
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
};

extension RouteTester on WidgetTester {
  List<String> watchFeedback() {
    final cues = <String>[];
    final messenger = binding.defaultBinaryMessenger;
    messenger.setMockMethodCallHandler(SystemChannels.platform, (call) async {
      if (call.method == 'SystemSound.play' ||
          call.method == 'HapticFeedback.vibrate') {
        cues.add(call.arguments as String);
      }
      return null;
    });
    addTearDown(
      () => messenger.setMockMethodCallHandler(SystemChannels.platform, null),
    );
    return cues;
  }

  Future<void> launch({
    Size size = const Size(390, 844),
    double scale = 1,
    Map<String, Quiz>? banks,
    List<StudyPath>? paths,
  }) async {
    view.devicePixelRatio = 1;
    view.physicalSize = size;
    platformDispatcher.textScaleFactorTestValue = scale;
    addTearDown(view.reset);
    addTearDown(platformDispatcher.clearTextScaleFactorTestValue);
    await pumpWidget(
      ProviderScope(
        overrides: [
          subjectCatalogProvider.overrideWith((ref) => paths ?? catalog),
          quizClockProvider.overrideWithValue(binding.clock.stopwatch),
          quizCatalogProvider.overrideWith((ref) => banks ?? quizzes),
        ],
        child: const ZhafirApp(),
      ),
    );
    await pumpAndSettle();
  }

  Future<void> finishOrangePractice() async {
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
      '8 jeruk',
      'Lanjut ke kuis',
    ]) {
      await tapLabel(action);
    }
  }

  Future<void> completeFirstLevel() async {
    await finishOrangePractice();
    for (final action in [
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

  Future<void> checkAccessibility() async {
    await expectLater(this, meetsGuideline(androidTapTargetGuideline));
    await expectLater(this, meetsGuideline(iOSTapTargetGuideline));
    await expectLater(this, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(this, meetsGuideline(textContrastGuideline));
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

void setUpRouteTests() {
  TestWidgetsFlutterBinding.ensureInitialized();
  setUpAll(() async {
    catalog = await loadSubjectCatalog(rootBundle);
    quizzes = await loadQuizCatalog(rootBundle);
    await (FontLoader(
      'DM Sans',
    )..addFont(rootBundle.load('assets/fonts/DMSans.ttf'))).load();
  });
}
