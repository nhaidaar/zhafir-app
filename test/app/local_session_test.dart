import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/app/local_session.dart';
import 'package:zhafir/app/zhafir_app.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_controller.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_state.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_state.dart';
import 'package:zhafir/features/parent/presentation/view_models/family_settings_controller.dart';
import 'package:zhafir/features/quiz/data/quiz_catalog.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_state.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/study_path.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  late Directory dir;
  late File file;
  late List<StudyPath> paths;
  late LocalSession session;
  setUpAll(() async {
    paths = await loadSubjectCatalog(rootBundle);
  });
  setUp(() async {
    dir = await Directory.systemTemp.createTemp('zhafir-test');
    file = File('${dir.path}/family.json');
    session = await LocalSession.open(file, paths);
  });
  tearDown(() async {
    session.container.dispose();
    await dir.delete(recursive: true);
  });
  Future<void> restart() async {
    await session.flush();
    session.container.dispose();
    session = await LocalSession.open(file, paths);
  }

  Adventure game() => (
    child: session.container.read(profilesControllerProvider).profiles.first,
    path: paths.firstWhere((path) => path.id == 'b-mtk'),
  );
  test(
    'offline practice, prepared levels and pending sync belong to one child',
    () async {
      final g = game();
      final c = session.container;
      c.read(downloadsProvider.notifier).save(g, 1);
      c.read(downloadsProvider.notifier).toggleConnection();
      c.read(downloadsProvider.notifier).markProgress(g.child.id);
      c.read(lessonVisitsProvider.notifier).open(g, 1);
      c
          .read(lessonProvider(g, 1).notifier)
          .save(
            stage: LessonStage.practice,
            counted: {1, 2, 3},
            choosing: true,
            step: 1,
            retry: true,
          );
      await restart();
      final restored = session.container;
      final downloads = restored.read(downloadsProvider);
      expect(downloads.containsLevel(game(), 1), isTrue);
      expect(downloads.pending, {g.child.id});
      expect(downloads.offline, isTrue);
      final lesson = restored.read(lessonProvider(game(), 1));
      expect(
        (lesson.stage, lesson.step, lesson.retry),
        (LessonStage.practice, 1, true),
      );
      expect(lesson.counted, {1, 2, 3});
      restored
          .read(familySettingsControllerProvider.notifier)
          .removeChild(g.child.id);
      await restart();
      expect(session.container.read(lessonVisitsProvider), isEmpty);
      expect(session.container.read(downloadsProvider).saved, isEmpty);
      expect(session.container.read(downloadsProvider).pending, isEmpty);
    },
  );

  testWidgets(
    'a signed-in restart opens the picker and a signed-out restart opens Welcome',
    (tester) async {
      Future<void> launch(bool signedIn) async {
        await tester.pumpWidget(const SizedBox());
        await tester.runAsync(() async {
          if (signedIn) {
            session.container
                .read(profilesControllerProvider.notifier)
                .setSignedIn(true);
          } else {
            session.container
                .read(familySettingsControllerProvider.notifier)
                .signOut();
          }
          await restart();
        });
        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: session.container,
            child: ZhafirApp(session: session),
          ),
        );
        await tester.pumpAndSettle();
      }

      await launch(true);
      expect(find.text('Siapa yang belajar?'), findsOneWidget);
      await launch(false);
      expect(find.text('Sudah punya akun'), findsOneWidget);
    },
  );
  test('timed quiz restores the draw, answer, draft and remaining time before awarding XP once', () async {
    final g = game();
    final key = levelKey(g, 2);
    final provider = quizControllerProvider(key);
    final bank = (await loadQuizCatalog(rootBundle))[key.level]!;
    final quiz = Quiz(questions: bank.questions, count: 2, seconds: 90);
    final c = session.container;
    c.read(downloadsProvider.notifier).save(g, 2);
    c.read(lessonVisitsProvider.notifier).open(g, 2);
    c.read(lessonProvider(g, 2).notifier).save(stage: LessonStage.quiz);
    final controller = c.read(provider.notifier);
    controller.start(quiz, g.path, 2);
    List<String> answer(QuizState s) {
      final q = s.item.question;
      return q.type == ActivityType.fillBlank ? [q.answers.first] : q.answers;
    }

    controller.change(answer(c.read(provider)!));
    controller.submit();
    controller.change(answer(c.read(provider)!));
    await Future<void>.delayed(const Duration(milliseconds: 1100));
    final before = c.read(provider)!;
    expect(before.secondsLeft, lessThan(90));
    await restart();
    final after = session.container.read(provider)!;
    expect(after.paused, isTrue);
    expect(after.secondsLeft, before.secondsLeft);
    expect(after.draft, before.draft);
    expect(
      after.attempt.items.map((i) => i.choices),
      before.attempt.items.map((i) => i.choices),
    );
    expect(after.item.question.id, before.item.question.id);
    expect(
      after.attempt.answers.single.input,
      before.attempt.answers.single.input,
    );
    final resumed = session.container.read(provider.notifier);
    resumed.resume();
    expect(session.container.read(provider)!.secondsLeft, before.secondsLeft);
    resumed.submit();
    await restart();
    expect(session.container.read(provider)!.phase, QuizPhase.review);
    session.container.read(familySettingsControllerProvider.notifier).signOut();
    await restart();
    expect(session.container.read(downloadsProvider).saved, isEmpty);
    final history = session.container.read(quizResultsControllerProvider);
    expect(history.xpFor(g.child.id), 15);
    expect(history.single.result.attempt.answers, hasLength(2));
    expect(
      history.xpFor(
        session.container.read(profilesControllerProvider).profiles.last.id,
      ),
      0,
    );
    session.container
        .read(familySettingsControllerProvider.notifier)
        .removeChild(g.child.id);
    await restart();
    expect(session.container.read(quizResultsControllerProvider), isEmpty);
    expect(session.container.read(provider), isNull);
  });

  test('a failed replacement leaves the last good save intact and retry saves the newest changes', () async {
    final c = session.container;
    final settings = c.read(familySettingsControllerProvider.notifier);
    settings.toggleSound();
    await session.flush();
    final original = await file.readAsString();
    final obstacle = await Directory('${file.path}.tmp').create();
    settings.toggleMotion();
    await session.flush();
    expect(session.saveFailed.value, isTrue);
    expect(await file.readAsString(), original);
    await obstacle.delete();
    await session.flush();
    expect(session.saveFailed.value, isFalse);
    await restart();
    expect(session.container.read(familySettingsControllerProvider), (
      sound: false,
      reduceMotion: true,
    ));
  });
  testWidgets('startup errors only offer retry, including on a small phone', (
    tester,
  ) async {
    tester.view.devicePixelRatio = 1;
    tester.view.physicalSize = const Size(320, 568);
    tester.platformDispatcher.textScaleFactorTestValue = 2;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    var retried = false;
    await tester.pumpWidget(StorageProblem(onRetry: () => retried = true));
    await tester.pumpAndSettle();
    expect(find.byTooltip('Kembali'), findsNothing);
    final retry = find.text('Coba lagi');
    await tester.ensureVisible(retry);
    await tester.pumpAndSettle();
    await tester.tap(retry);
    expect(retried, isTrue);
  });

  test('unknown or damaged saves are never silently reset', () async {
    for (final content in ['{', '{"version":42}']) {
      await file.writeAsString(content);
      await expectLater(LocalSession.open(file, paths), throwsFormatException);
      expect(await file.readAsString(), content);
    }
  });

  test('family, stable sibling IDs, settings, sign-out and removal survive restart', () async {
    final profiles = profilesControllerProvider;
    final settings = familySettingsControllerProvider;
    final draft = ProfileDraft()
      ..name = 'Dara'
      ..grade = 5;
    session.container.read(profiles.notifier).save(draft);
    session.container.read(settings.notifier).toggleMotion();
    await restart();
    expect(session.container.read(profiles).signedIn, isTrue);
    expect(session.container.read(profiles).find(draft.saved!.id)?.grade, 5);
    expect(session.container.read(settings).reduceMotion, isTrue);
    session.container.read(settings.notifier).removeChild(draft.saved!.id);
    session.container.read(settings.notifier).signOut();
    await restart();
    expect(session.container.read(profiles).signedIn, isFalse);
    expect(session.container.read(profiles).profiles.map((p) => p.name), [
      'Dara',
      'Bima',
    ]);
    session.container.read(settings.notifier).deleteAccount();
    await restart();
    expect(session.container.read(profiles).profiles, isEmpty);
    session.container.read(profiles.notifier).setSignedIn(true);
    session.container.read(settings.notifier).deleteAccount();
    await restart();
    expect(session.container.read(profiles).signedIn, isFalse);
    expect(session.container.read(settings).reduceMotion, isFalse);
  });
}
