import 'dart:convert';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/app/local_session.dart';
import 'package:zhafir/app/zhafir_app.dart';
import 'package:zhafir/features/downloads/data/curriculum_codec.dart';
import 'package:zhafir/features/downloads/domain/curriculum_repository.dart';
import 'package:zhafir/features/downloads/presentation/view_models/curriculum_controller.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/family/data/family_database.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/features/family/presentation/view_models/family_access.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_controller.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_state.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_state.dart';
import 'package:zhafir/features/parent/presentation/view_models/family_settings_controller.dart';
import 'package:zhafir/features/progress/domain/achievements.dart';
import 'package:zhafir/features/progress/domain/rewards.dart';
import 'package:zhafir/features/progress/presentation/view_models/rewards_controller.dart';
import 'package:zhafir/features/quiz/data/quiz_catalog.dart';
import 'package:zhafir/features/quiz/data/saved_attempt.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/features/quiz/domain/quiz_attempt.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_state.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

class _Curriculum extends Fake implements CurriculumRepository {
  _Curriculum(this.lesson, this.quiz);
  final Lesson lesson;
  final Quiz quiz;
  @override
  Future<LevelPackage> download(
    String child,
    StudyPath path,
    int number,
  ) async => (path: withLesson(path, number, lesson), quiz: quiz);
}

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
  test('preview purchases and equipped items persist only for their owner until deletion', () async {
    final adventure = game();
    final child = adventure.child.id;
    final path = adventure.path;
    final quiz = (await loadQuizCatalog(rootBundle))['b-mtk-2']!;
    final one = Quiz(count: 1, questions: quiz.questions, shuffle: false);
    final attempt = QuizAttempt.start(one)
        .submit(['3'], usedHint: false, onTime: true);
    session.container
        .read(quizResultsControllerProvider.notifier)
        .record(levelKey(adventure, 2), attempt, path, 2);
    final shop = session.container.read(rewardsControllerProvider.notifier);
    await shop.buy(child, (item: 'bow', price: 10));
    shop.equip(child, 'bow');
    await restart();
    expect(
      session.container.read(rewardsControllerProvider)[child]?.equipped,
      'bow',
    );
    expect(session.container.read(rewardsProvider(child)).balance, 0);
    expect(session.container.read(rewardsProvider(child)).days, hasLength(1));
    session.container
        .read(familySettingsControllerProvider.notifier)
        .deleteAccount();
    expect(session.container.read(rewardsControllerProvider), isEmpty);
    await restart();
    expect(session.container.read(rewardsControllerProvider), isEmpty);
  });

  test('local-only answers survive Drift without rewards and replay can earn full XP', () async {
    final child = ChildProfile(
      'Ayu',
      Avatar.bird,
      3,
      Companion.rubi,
      null,
      'kid',
    );
    final db = FamilyDatabase(File('${dir.path}/local-only.sqlite'));
    addTearDown(db.close);
    final path = readPath({
      'grade': 3,
      'revision': 5,
      'pathId': 'map',
      'subject': {'name': 'Matematika', 'art': 'sempoa'},
      'levels': [
        {
          'id': 'quiz',
          'position': 1,
          'title': 'Soal',
          'art': 'kebun-jeruk',
          'xp': 35,
        },
      ],
    }, 3);
    final bank = (await loadQuizCatalog(rootBundle))['b-mtk-2']!;
    final quiz = Quiz(questions: bank.questions, count: 1, shuffle: false);
    QuizAttempt play() =>
        QuizAttempt.start(quiz).submit(['3'], usedHint: false, onTime: true);
    final key = levelKey((child: child, path: path), 1);
    session.container.dispose();
    session = await LocalSession.connected(db, 'owner', (
      children: [child],
      scores: {},
      pinSet: true,
    ));
    final results = session.container.read(
      quizResultsControllerProvider.notifier,
    );
    results.record(key, play(), path, 1);
    final first = session.container.read(quizResultsControllerProvider).single;
    results.keepLocal(first);
    await session.finish();
    session.container.dispose();
    session = await LocalSession.connected(db, 'owner', null);
    final scope = session.container;
    final history = scope.read(quizResultsControllerProvider);
    expect(history.single.pendingId, isNull);
    expect(history.single.localOnly, isTrue);
    final rewards = childRewards(const Rewards(), history, preview: false);
    expect(rewards.days, isEmpty);
    expect(rewards.balance, 0);
    expect(history.single.result.attempt.answers.single.input, ['3']);
    expect(scope.read(levelScoresProvider), isEmpty);
    expect(
      Achievements(history, child: 'kid', synced: {}, paths: [path]).count,
      0,
    );
    final replays = scope.read(quizResultsControllerProvider.notifier);
    replays.record(key, play(), path, 1);
    expect(scope.read(quizResultsControllerProvider).last.result.earned, 35);
    replays.record(key, play(), path, 1);
    final queued = scope.read(quizResultsControllerProvider);
    replays.keepLocal(queued[1]);
    expect(scope.read(quizResultsControllerProvider).last.result.earned, 35);
    expect(
      scope.read(quizResultsControllerProvider).last.pendingId,
      queued.last.pendingId,
    );
    await session.finish();
    session.container.dispose();
    session = await LocalSession.connected(db, 'owner', null);
    expect(
      session.container.read(quizResultsControllerProvider).last.attemptNumber,
      3,
    );
    expect(session.container.read(levelScoresProvider)[key]?.xp, 35);
  });

  test('Batch 6 timed results keep their grade, timing and retry IDs across offline Drift restarts', () async {
    final child = ChildProfile(
      'Ayu',
      Avatar.bird,
      3,
      Companion.rubi,
      null,
      'kid',
    );
    final db = FamilyDatabase(File('${dir.path}/history.sqlite'));
    addTearDown(db.close);
    final path = readPath({
      'grade': 3,
      'revision': 5,
      'pathId': 'map',
      'subject': {'name': 'Matematika', 'art': 'sempoa'},
      'levels': [
        {
          'id': 'quiz',
          'position': 1,
          'title': 'Soal',
          'art': 'kebun-jeruk',
          'xp': 35,
        },
      ],
    }, 3);
    final bank = (await loadQuizCatalog(rootBundle))['b-mtk-2']!;
    final quiz = Quiz(
      questions: bank.questions,
      count: 2,
      seconds: 90,
      shuffle: false,
    );
    final key = levelKey((child: child, path: path), 1);
    final bundled = game().path;
    session.container.dispose();
    session = await LocalSession.connected(db, 'owner', (
      children: [child],
      scores: {},
      pinSet: true,
    ));
    final results = session.container.read(
      quizResultsControllerProvider.notifier,
    );
    final late = QuizAttempt.start(quiz)
        .submit(['1'], usedHint: false, onTime: true)
        .submit(['Salah'], usedHint: false, onTime: false)
        .retry()
        .submit(['3'], usedHint: false, onTime: true);
    results.record(key, late, path, 1);
    results.record(
      key,
      QuizAttempt.start(quiz)
          .submit(['3'], usedHint: false, onTime: true)
          .submit(['Salah'], usedHint: false, onTime: true),
      path,
      1,
    );
    results.record(
      levelKey((child: child, path: bundled), 2),
      late,
      bundled,
      2,
    );
    await session.finish();
    final old = (await db.read('owner'))!;
    for (final row in old.data['history']) {
      row.remove('pendingId');
      row.remove('completedDay');
      for (final answer in row['attempt']['answers']) {
        answer.remove('elapsedMs');
      }
    }
    await db.save('owner', old.data);
    Future<QuizHistory> reopen() async {
      session.container.dispose();
      session = await LocalSession.connected(db, 'owner', null);
      return session.container.read(quizResultsControllerProvider);
    }

    final history = await reopen();
    expect(history.first.result.attempt.answers.map((a) => a.elapsedMs), [
      89999,
      90000,
      90000,
    ]);
    expect(history.last.pendingId, isNull);
    expect(history.first.completedDay, isNull);
    final ids = history.take(2).map((entry) => entry.pendingId).toSet();
    expect(ids, hasLength(2));
    expect(ids, isNot(contains(null)));
    final restored = await reopen();
    expect(restored.take(2).map((entry) => entry.pendingId).toSet(), ids);
    final controller = session.container.read(
      quizResultsControllerProvider.notifier,
    );
    controller.confirm(restored.first, (levelXp: 30, earnedXp: 0));
    controller.confirm(restored.first, (levelXp: 30, earnedXp: 0));
    await session.finish();
    final after = await reopen();
    expect(after.first.pendingId, isNull);
    expect(after.first.receiptId, restored.first.pendingId);
    expect(after[1].pendingId, restored[1].pendingId);
    expect(after[1].result.earned, 5);
    expect(after[1].result.bestXp, 35);
    expect(after.first.key, key);
  });
  test(
    'a paused downloaded quiz reopens offline only for its original child',
    () async {
      final child = ChildProfile(
        'Dara',
        Avatar.bird,
        3,
        Companion.rubi,
        null,
        'a',
      );
      final sibling = ChildProfile(
        'Tari',
        Avatar.earth,
        3,
        Companion.luna,
        null,
        'b',
      );
      final math = game().path;
      final StudyPath path = (
        id: math.id,
        grades: [3],
        revision: 5,
        subject: math.subject,
        art: math.art,
        topic: math.topic,
        levels: math.levels,
      );
      final g = (child: child, path: path);
      final bank = (await loadQuizCatalog(rootBundle))['b-mtk-2']!;
      final quiz = Quiz(questions: bank.questions, count: 2, seconds: 90);
      final db = FamilyDatabase(File('${dir.path}/paused.sqlite'));
      addTearDown(db.close);
      session.container.dispose();
      session = await LocalSession.connected(db, 'owner', (
        children: [child, sibling],
        scores: {},
        pinSet: true,
      ));
      final c = session.container;
      c.read(downloadsProvider.notifier).save(g, 2, quiz: quiz);
      c.read(lessonVisitsProvider.notifier).open(g, 2);
      c.read(lessonProvider(g, 2).notifier).save(stage: LessonStage.quiz);
      final provider = quizControllerProvider(levelKey(g, 2));
      final controller = c.read(provider.notifier);
      controller.start(quiz, path, 2);
      controller.change(c.read(provider)!.item.question.answers);
      controller.submit();
      controller.change(c.read(provider)!.item.question.answers);
      controller.pause();
      final before = c.read(provider)!;
      final remaining = controller.remaining;
      await session.finish();
      c.dispose();
      session = await LocalSession.connected(db, 'owner', null);
      final restored = session.container;
      final other = (child: sibling, path: path);
      expect(restored.read(quizControllerProvider(levelKey(other, 2))), isNull);
      expect(restored.read(downloadsProvider).levelsFor(sibling), isEmpty);
      expect(restored.read(quizResultsControllerProvider), isEmpty);
      final after = restored.read(provider)!;
      expect(after.paused, isTrue);
      expect(after.draft, before.draft);
      expect(saveAttempt(after.attempt), saveAttempt(before.attempt));
      final resumed = restored.read(provider.notifier);
      expect(resumed.remaining, remaining);
      resumed.resume();
      resumed.submit();
      final result = restored.read(quizResultsControllerProvider).single;
      expect(result.key, levelKey(g, 2));
      expect(result.path.revision, 5);
      expect(result.pendingId, isNotEmpty);
    },
  );

  test('a downloaded package stays on its revision across restarts, grade refresh and removal', () async {
    final child = ChildProfile(
      'Dara',
      Avatar.bird,
      3,
      Companion.rubi,
      null,
      'a',
    );
    final sibling = ChildProfile(
      'Tari',
      Avatar.earth,
      3,
      Companion.luna,
      null,
      'b',
    );
    StudyPath remote(int revision) => readPath({
      'grade': 3,
      'pathId': 'new',
      'revision': revision,
      'subject': {'name': 'Baru', 'art': 'sempoa'},
      'levels': [
        {
          'id': 'fresh',
          'title': 'Materi $revision',
          'art': 'kebun-jeruk',
          'xp': 10,
          'position': 1,
        },
      ],
    }, 3);
    final old = remote(1);
    const png =
        'data:image/png;base64,iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mNk+A8AAQUBAScY42YAAAAASUVORK5CYII=';
    final lesson = readDownloadedLesson({
      ...saveLesson(game().path.levels.first.lesson!),
      'artwork': [png],
    });
    final quiz = (await loadQuizCatalog(rootBundle))['b-mtk-1']!;
    final db = FamilyDatabase(File('${dir.path}/cache.sqlite'));
    addTearDown(db.close);
    session.container.dispose();
    session = await LocalSession.connected(db, 'owner', (
      children: [child, sibling],
      scores: {},
      pinSet: true,
    ));
    final scope = session.container;
    scope.read(curriculumControllerProvider.notifier).replace(3, [old]);
    final hydrated = withLesson(old, 1, lesson);
    final g = (child: child, path: hydrated);
    scope.read(downloadsProvider.notifier).save(g, 1, quiz: quiz);
    scope.read(lessonVisitsProvider.notifier).open(g, 1);
    scope
        .read(lessonProvider(g, 1).notifier)
        .save(stage: LessonStage.practice, step: 1);
    scope.read(curriculumControllerProvider.notifier).replace(3, [remote(2)]);
    var fail = false;
    Future<void> reopen() async {
      await session.finish();
      expect(session.saveFailed.value, isFalse);
      session.container.dispose();
      session = await LocalSession.connected(
        db,
        'owner',
        null,
        scope: ProviderContainer(
          overrides: [
            curriculumRepositoryProvider.overrideWithValue(
              _Curriculum(lesson, quiz),
            ),
            flushSessionProvider.overrideWithValue(() async {
              if (fail) throw FamilyError.storage;
              await session.flush();
            }),
          ],
        ),
      );
    }

    await reopen();
    final c = session.container;
    final current = c.read(curriculumControllerProvider).single;
    expect(current.revision, 2);
    final downloads = c.read(downloadsProvider);
    expect(downloads.levelsFor(sibling), isEmpty);
    final saved = downloads.find((child: child, path: current), 1)!;
    expect(saved.path.revision, 1);
    expect(saved.path.levels.single.lesson!.material, lesson.material);
    expect(saved.path.levels.single.lesson!.artwork, [png]);
    expect(saved.quiz!.questions.first.prompt, quiz.questions.first.prompt);
    expect(c.read(lessonProvider(g, 1)).step, 1);
    c.read(downloadsProvider.notifier).remove(saved);
    await reopen();
    expect(session.container.read(downloadsProvider).saved, isEmpty);
    expect(session.container.read(lessonProvider(g, 1)).step, 1);
    expect(
      session.container.read(lessonVisitsProvider).single.path.revision,
      1,
    );
    final controller = session.container.read(
      curriculumControllerProvider.notifier,
    );
    Future<void> download(ChildProfile profile, {bool active = true}) =>
        controller.download(
          (child: profile, path: current),
          1,
          active: () => active,
        );
    await download(child, active: false);
    expect(session.container.read(downloadsProvider).saved, isEmpty);
    fail = true;
    await expectLater(download(child), throwsA(FamilyError.storage));
    expect(session.container.read(downloadsProvider).saved, isEmpty);
    fail = false;
    await download(child);
    await download(sibling);
    await reopen();
    final restored = session.container.read(downloadsProvider);
    expect(restored.levelsFor(child).single.path.revision, 1);
    expect(restored.levelsFor(sibling).single.path.revision, 2);

    // After resolving a missing revision, a fresh download must use the new map.
    final reopened = session.container;
    final results = reopened.read(quizResultsControllerProvider.notifier);
    final key = levelKey(g, 1);
    final played = QuizAttempt.start(
      Quiz(questions: quiz.questions, count: 1, shuffle: false),
    ).submit(['8 jeruk'], usedHint: false, onTime: true);
    results.record(key, played, old, 1);
    results.keepLocal(reopened.read(quizResultsControllerProvider).single);
    reopened
        .read(downloadsProvider.notifier)
        .remove(restored.levelsFor(child).single);
    await reopened
        .read(curriculumControllerProvider.notifier)
        .download((child: child, path: current), 1, active: () => true);
    expect(
      reopened.read(downloadsProvider).levelsFor(child).single.path.revision,
      2,
    );
  });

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
    final answers =
        saveAttempt(history.single.result.attempt)['answers'] as List;
    expect(answers.first['elapsedMs'], isA<int>());
    expect(answers.last['elapsedMs'], greaterThanOrEqualTo(1000));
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

  test(
    'older saves enable vibration without changing sound or motion',
    () async {
      final settings = familySettingsControllerProvider;
      session.container.read(settings.notifier)
        ..toggleSound()
        ..toggleMotion();
      await session.flush();
      final legacy =
          jsonDecode(await file.readAsString()) as Map<String, dynamic>;
      legacy.remove('vibration');
      await file.writeAsString(jsonEncode(legacy));
      await restart();
      expect(session.container.read(settings), (
        sound: false,
        vibration: true,
        reduceMotion: true,
      ));
    },
  );

  test('a failed replacement leaves the last good save intact and retry saves the newest changes', () async {
    final c = session.container;
    final settings = c.read(familySettingsControllerProvider.notifier);
    settings.toggleSound();
    await session.flush();
    final original = await file.readAsString();
    final obstacle = await Directory('${file.path}.tmp').create();
    settings.toggleVibration();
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
      vibration: false,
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
    session.container
        .read(familySettingsControllerProvider.notifier)
        .toggleMotion();
    await session.flush();
    final damaged = jsonDecode(await file.readAsString());
    damaged['profiles'].first['rewards'] = 'broken';
    for (final content in ['{', '{"version":42}', jsonEncode(damaged)]) {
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
    session.container.read(settings.notifier).toggleVibration();
    await restart();
    expect(session.container.read(profiles).signedIn, isTrue);
    expect(session.container.read(profiles).find(draft.saved!.id)?.grade, 5);
    expect(session.container.read(settings).reduceMotion, isTrue);
    expect(session.container.read(settings).vibration, isFalse);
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
    expect(session.container.read(settings).vibration, isTrue);
  });

  test('connected restarts keep answers, local path and XP within the signed-in account, separate from preview', () async {
    final db = FamilyDatabase(File('${dir.path}/families.sqlite'));
    final path = game().path;
    final child = ChildProfile(
      'Ayu',
      Avatar.earth,
      3,
      Companion.bilu,
      null,
      'one',
    );
    final sibling = ChildProfile(
      'Ayu',
      Avatar.bird,
      3,
      Companion.luna,
      null,
      'two',
    );
    final key = levelKey((child: child, path: path), 1);
    final second = levelKey((child: sibling, path: path), 1);
    final Family remote = (
      pinSet: true,
      children: [child, sibling],
      scores: {key: (xp: 23, stars: 2), second: (xp: 0, stars: 1)},
    );
    Future<ProviderContainer> open(String owner, Family? fresh) async {
      await session.flush();
      session.container.dispose();
      session = await LocalSession.connected(db, owner, fresh);
      return session.container;
    }

    try {
      session.container
          .read(profilesControllerProvider.notifier)
          .setSignedIn(true);
      final first = await open('family-a', remote);
      expect(first.read(profilesControllerProvider).profiles.map((c) => c.id), [
        'one',
        'two',
      ]);
      first
          .read(profilesControllerProvider.notifier)
          .save(ProfileDraft(child), pathId: path.id);
      first.read(downloadsProvider.notifier).save(game(), 1);
      first.read(downloadsProvider.notifier).toggleConnection();
      first.read(downloadsProvider.notifier).markProgress(child.id);
      final bank = (await loadQuizCatalog(rootBundle))[key.level]!;
      final draw = QuizAttempt.start(
        Quiz(questions: bank.questions, count: 1, shuffle: false),
      );
      final attempt = draw.submit(
        draw.items.first.question.answers,
        usedHint: false,
        onTime: true,
      );
      first
          .read(quizResultsControllerProvider.notifier)
          .record(key, attempt, path, 1);
      final offline = await open('family-a', null);
      expect(offline.read(levelScoresProvider)[second], (xp: 0, stars: 1));
      expect(offline.read(downloadsProvider).pending, {'one'});
      expect(offline.read(downloadsProvider).saved, isEmpty);
      expect(
        offline.read(quizResultsControllerProvider).single.result.earned,
        12,
      );
      expect(
        offline.read(quizResultsControllerProvider).single.result.bestXp,
        35,
      );
      final other = await open('family-b', (
        pinSet: true,
        children: [child],
        scores: {},
      ));
      expect(other.read(quizResultsControllerProvider), isEmpty);
      expect(other.read(levelScoresProvider), isEmpty);
      expect(other.read(downloadsProvider).saved, isEmpty);
      final renamed = ChildProfile(
        'Rara',
        Avatar.bird,
        3,
        Companion.rubi,
        null,
        'one',
      );
      final reauthenticated = await open('family-a', (
        pinSet: true,
        children: [renamed],
        scores: {key: (xp: 23, stars: 2)},
      ));
      expect(game().child.name, 'Rara');
      expect(game().child.pathId, path.id);
      expect(reauthenticated.read(levelScoresProvider), {
        key: (xp: 35, stars: 3),
      });
      expect(reauthenticated.read(downloadsProvider).pending, {'one'});
      expect(
        reauthenticated
            .read(quizResultsControllerProvider)
            .single
            .result
            .attempt
            .answers,
        hasLength(1),
      );
      expect((await db.read('family-a'))!.scores, isNot(contains(second)));
      expect(await file.readAsString(), contains('Dara'));
      expect(await file.readAsString(), isNot(contains('Rara')));
      reauthenticated
          .read(familySettingsControllerProvider.notifier)
          .removeChild('one');
      await session.flush();
      expect((await db.read('family-a'))!.scores, isEmpty);
      await expectLater(
        LocalSession.connected(db, 'family-a', null),
        throwsA(FamilyError.expired),
      );
      await expectLater(
        LocalSession.connected(db, 'missing', null),
        throwsA(FamilyError.offline),
      );
    } finally {
      await db.close();
    }
  });
}
