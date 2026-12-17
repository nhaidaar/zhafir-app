import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/features/adventure/presentation/views/adventure_view.dart';
import 'package:zhafir/features/adventure/presentation/views/level_details_view.dart';
import 'package:zhafir/features/downloads/presentation/view_models/curriculum_controller.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_controller.dart';
import 'package:zhafir/features/downloads/presentation/view_models/downloads_state.dart';
import 'package:zhafir/features/downloads/presentation/views/download_view.dart';
import 'package:zhafir/features/downloads/presentation/views/saved_levels_view.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_controller.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_state.dart';
import 'package:zhafir/features/lessons/presentation/views/lesson_view.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_state.dart';
import 'package:zhafir/features/practice/presentation/views/practice_view.dart';
import 'package:zhafir/features/progress/domain/achievements.dart';
import 'package:zhafir/features/progress/presentation/views/badges_view.dart';
import 'package:zhafir/features/progress/presentation/views/progress_view.dart';
import 'package:zhafir/features/progress/presentation/views/quiz_history_view.dart';
import 'package:zhafir/features/progress/presentation/views/shop_view.dart';
import 'package:zhafir/features/quiz/data/quiz_catalog.dart';
import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/features/quiz/presentation/views/quiz_view.dart';
import 'package:zhafir/features/recovery/presentation/views/recovery_view.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/features/subjects/presentation/views/journey_view.dart';
import 'package:zhafir/features/subjects/presentation/views/subjects_view.dart';
import 'package:zhafir/features/subjects/presentation/views/topics_view.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

final subjectCatalogProvider = FutureProvider(
  (ref) => loadSubjectCatalog(rootBundle),
);
final quizCatalogProvider = FutureProvider(
  (ref) => loadQuizCatalog(rootBundle),
);

typedef LevelArgs = ({Adventure game, int number});

LevelArgs _savedArgs(DownloadsState downloads, LevelArgs args) {
  final saved = downloads.find(args.game, args.number);
  return saved == null
      ? args
      : (
          game: (child: args.game.child, path: saved.path),
          number: saved.number,
        );
}

AsyncValue<Quiz?> _quiz(WidgetRef ref, Adventure game, int number) {
  if (ref.watch(curriculumRepositoryProvider) != null) {
    return AsyncData(ref.watch(downloadsProvider).find(game, number)?.quiz);
  }
  final id = game.path.levels[number - 1].id;
  return ref.watch(quizCatalogProvider).whenData((bank) => bank[id]);
}

void _openLesson(
  BuildContext context,
  LevelArgs args, {
  bool fromSaved = false,
  bool fromJourney = false,
}) {
  final scope = ProviderScope.containerOf(context, listen: false);
  args = _savedArgs(scope.read(downloadsProvider), args);
  final key = levelKey(args.game, args.number);
  final lesson = args.game.path.levels[args.number - 1].lesson;
  if (lesson == null) return;
  final previous = scope
      .read(lessonVisitsProvider)
      .where((v) => v.key == key)
      .firstOrNull;
  if (previous != null && previous.path.revision != args.game.path.revision) {
    // Start the updated lesson without discarding the child's history or XP.
    if (previous.path.revision > 0 ||
        scope.read(lessonsProvider(key)).step >= lesson.practice.length) {
      scope.invalidate(lessonsProvider(key));
      scope.invalidate(quizControllerProvider(key));
    }
  }
  scope.read(lessonVisitsProvider.notifier).open(args.game, args.number);
  if (fromSaved) {
    context.push('/lesson?from=saved', extra: args);
  } else {
    context.pushReplacement(
      fromJourney ? '/lesson?from=journey' : '/lesson',
      extra: args,
    );
  }
}

String? _validateLevel(BuildContext context, GoRouterState state) {
  final args = state.extra;
  if (args is! LevelArgs) return '/';
  final (:game, :number) = args;
  if (number < 1 ||
      number > game.path.levels.length ||
      !game.path.grades.contains(game.child.grade)) {
    return '/';
  }
  final results = ProviderScope.containerOf(
    context,
    listen: false,
  ).read(levelScoresProvider);
  return number <= results.pathProgress(game).completed + 1 ? null : '/';
}

Widget forGrade(
  WidgetRef ref,
  ChildProfile profile,
  Widget Function(List<StudyPath>) build,
) {
  final catalogSource = ref.watch(curriculumRepositoryProvider) == null
      ? subjectCatalogProvider
      : gradePathsProvider(profile.grade);
  final catalog = ref.watch(catalogSource);
  final paths = catalog.asData?.value
      .where((path) => path.grades.contains(profile.grade))
      .toList();
  if (paths == null || paths.isEmpty) {
    return LearningScaffold(
      label: 'Kelas ${profile.grade}',
      sections: [
        if (catalog.isLoading)
          const Center(child: CircularProgressIndicator())
        else ...[
          Text(
            catalog.hasError
                ? 'Peta belum bisa dibuka. Periksa internetmu, lalu coba lagi.'
                : 'Pelajaran belum tersedia.',
            textAlign: TextAlign.center,
          ),
          if (ref.watch(downloadsProvider).levelsFor(profile).isNotEmpty)
            PrimaryAction(
              'Lihat level tersimpan',
              onTap: () => ref.context.push('/saved', extra: profile),
            ),
          PrimaryAction(
            'Coba lagi',
            onTap: () => ref.invalidate(catalogSource),
          ),
        ],
      ],
    );
  }

  return build(paths);
}

void _subjects(BuildContext context) => Navigator.of(context)
    .popUntil((route) => route.isFirst || route.settings.name == 'subjects');

void _home(BuildContext context, ChildProfile child) {
  _subjects(context);
  context.push('/journey', extra: child);
}

Widget _contentProblem(
  BuildContext context,
  ChildProfile child, {
  RecoveryScenario issue = RecoveryScenario.unavailable,
}) => RecoveryView.content(
  issue: issue,
  onParent: () => context.push('/parent-gate', extra: child),
  onPrimary: () => _subjects(context),
  onSecondary: () => _home(context, child),
);

typedef _Scenario = ({LevelArgs args, RecoveryScenario issue});

final subjectRoutes = [
  if (kDebugMode)
    GoRoute(
      path: 'recovery',
      redirect: (_, s) => s.extra is _Scenario ? null : '/',
      builder: (context, s) {
        final (:args, :issue) = s.extra as _Scenario;
        final (:game, :number) = args;
        final child = game.child;
        if (issue == RecoveryScenario.newer) {
          return RecoveryView.newer(
            onPrimary: () {
              final scope = ProviderScope.containerOf(context, listen: false);
              if (scope.read(downloadsProvider).containsLevel(game, number)) {
                _openLesson(context, args, fromJourney: true);
              } else {
                context.pushReplacement('/download?from=journey', extra: args);
              }
            },
            onSecondary: context.pop,
          );
        }
        if (issue == RecoveryScenario.expired) {
          return RecoveryView.expired(
            onPrimary: () =>
                context.pushReplacement('/parent-gate', extra: child),
            onSecondary: context.pop,
          );
        }
        return _contentProblem(context, child, issue: issue);
      },
    ),
  for (final page in ['badges', 'stickers'])
    GoRoute(
      path: page,
      redirect: (_, s) => s.extra is ChildProfile ? null : '/',
      builder: (_, s) => Consumer(
        builder: (context, ref, _) => BadgesView(
          stickers: page == 'stickers',
          achievements: Achievements(
            ref.watch(quizResultsControllerProvider),
            child: (s.extra as ChildProfile).id,
            synced: ref.watch(syncedScoresProvider),
            paths: ref.watch(subjectCatalogProvider).value ?? const [],
          ),
        ),
      ),
    ),
  GoRoute(
    path: 'shop',
    redirect: (_, s) => s.extra is ChildProfile ? null : '/',
    builder: (_, s) => ShopView(profile: s.extra as ChildProfile),
  ),
  GoRoute(
    path: 'history',
    redirect: (_, s) => s.extra is ChildProfile ? null : '/',
    builder: (_, s) => Consumer(
      builder: (context, ref, _) => QuizHistoryView(
        childId: (s.extra as ChildProfile).id,
        hasRestoredLevels: ref
            .watch(syncedScoresProvider)
            .keys
            .any((key) => key.child == (s.extra as ChildProfile).id),
        history: ref
            .watch(quizResultsControllerProvider)
            .forChild((s.extra as ChildProfile).id),
      ),
    ),
  ),
  GoRoute(
    path: 'progress',
    redirect: (_, s) => s.extra is ChildProfile ? null : '/',
    builder: (_, s) => Consumer(
      builder: (context, ref, _) {
        final profile = s.extra as ChildProfile;
        return forGrade(
          ref,
          profile,
          (paths) => ProgressView(
            profile: profile,
            paths: paths,
            scores: ref.watch(levelScoresProvider),
          ),
        );
      },
    ),
  ),
  GoRoute(
    path: 'saved',
    redirect: (_, s) => s.extra is ChildProfile ? null : '/',
    builder: (context, s) => SavedLevelsView(
      profile: s.extra as ChildProfile,
      onOpen: (game, number) =>
          _openLesson(context, (game: game, number: number), fromSaved: true),
    ),
  ),
  GoRoute(
    path: 'manage',
    redirect: (_, s) => s.extra is ChildProfile ? null : '/',
    builder: (context, s) =>
        SavedLevelsView(profile: s.extra as ChildProfile, onOpen: null),
  ),
  GoRoute(
    path: 'download',
    redirect: _validateLevel,
    builder: (context, s) {
      final args = s.extra as LevelArgs;
      return DownloadView(
        game: args.game,
        number: args.number,
        onReady: () => _openLesson(
          context,
          args,
          fromJourney: s.uri.queryParameters['from'] == 'journey',
        ),
      );
    },
  ),
  GoRoute(
    path: 'lesson',
    redirect: _validateLevel,
    builder: (_, s) => Consumer(
      builder: (context, ref, _) {
        final (:game, :number) = s.extra as LevelArgs;
        final provider = lessonProvider(game, number);
        void changed() =>
            ref.read(downloadsProvider.notifier).markProgress(game.child.id);
        ref.listen(provider, (_, _) => changed());
        ref.listen(
          quizControllerProvider(levelKey(game, number))
              .select((state) => (state?.attempt, state?.draft)),
          (_, _) => changed(),
        );
        final stage = ref.watch(provider.select((state) => state.stage));
        final save = ref.read(provider.notifier).save;
        final exitLabel = s.uri.queryParameters['from'] == 'journey'
            ? 'Kembali ke beranda'
            : s.uri.queryParameters['from'] == 'saved'
            ? 'Kembali ke level tersimpan'
            : 'Kembali ke peta';
        void practice() => save(stage: LessonStage.practice);
        if (stage == LessonStage.quiz) {
          final catalog = _quiz(ref, game, number);
          final quiz = catalog.asData?.value;
          if (quiz == null && catalog.hasValue && !catalog.isLoading) {
            return _contentProblem(context, game.child);
          }
          if (quiz == null) {
            return LearningScaffold(
              label: 'Kuis',
              onBack: practice,
              sections: [
                if (catalog.isLoading)
                  const Center(child: CircularProgressIndicator())
                else ...[
                  const Text(
                    'Kuis belum bisa dibuka.',
                    textAlign: TextAlign.center,
                  ),
                  PrimaryAction(
                    'Coba lagi',
                    onTap: () => ref.invalidate(quizCatalogProvider),
                  ),
                ],
              ],
            );
          }
          return QuizView(
            paths: ref.watch(subjectCatalogProvider).value ?? [game.path],
            game: game,
            number: number,
            quiz: quiz,
            exitLabel: exitLabel,
            onExit: () => context.pop(),
            onBack: practice,
          );
        }
        if (stage == LessonStage.practice) {
          return PracticeView(
            game: game,
            number: number,
            exitLabel: exitLabel,
            onExit: () => context.pop(),
            onQuiz: () => save(stage: LessonStage.quiz),
            onReadMaterial: () =>
                save(stage: LessonStage.material, example: false),
          );
        }
        return LessonView(
          game: game,
          number: number,
          onExit: () => context.pop(),
          onPractice: practice,
        );
      },
    ),
  ),
  GoRoute(
    path: 'level',
    redirect: _validateLevel,
    builder: (_, s) => Consumer(
      builder: (context, ref, _) {
        final (:game, :number) = _savedArgs(
          ref.watch(downloadsProvider),
          s.extra as LevelArgs,
        );
        final quiz = _quiz(ref, game, number).asData?.value;
        return LevelDetailsView(
          game,
          number,
          onOpen: () => _openLesson(context, (game: game, number: number)),
          questionCount: quiz?.count,
          seconds: quiz?.seconds,
        );
      },
    ),
  ),
  GoRoute(
    path: 'map',
    redirect: (_, s) => s.extra is Adventure ? null : '/',
    builder: (_, s) => Consumer(
      builder: (context, ref, _) {
        final game = s.extra as Adventure;
        if (game.path.levels.isEmpty) {
          return _contentProblem(
            context,
            game.child,
            issue: RecoveryScenario.empty,
          );
        }
        final progress = ref.watch(
          levelScoresProvider.select((r) => r.pathProgress(game)),
        );
        return AdventureView(
          adventure: game,
          backLabel: s.uri.queryParameters['from'] == 'progress'
              ? 'Kemajuanku'
              : 'Perjalananku',
          completed: progress.completed,
          earned: progress.earned,
        );
      },
    ),
  ),
  _childRoute('subjects', (context, ref, profile, paths) {
    void journey() => context.push('/journey', extra: profile);
    return SubjectsView(
      profile: profile,
      paths: paths,
      onJourney: journey,
      onChoose: (options) async {
        final path = options.first.topic == null
            ? options.first
            : await context.push<StudyPath>('/topics', extra: options);
        if (path == null || !context.mounted) return;
        if (path.levels.isEmpty) {
          context.push('/map', extra: (child: profile, path: path));
          return;
        }
        ref
            .read(profilesControllerProvider.notifier)
            .save(ProfileDraft(profile), pathId: path.id);
        journey();
      },
    );
  }),
  GoRoute(
    path: 'topics',
    redirect: (_, state) =>
        state.extra is List<StudyPath> && (state.extra as List).isNotEmpty
        ? null
        : '/',
    builder: (_, state) => TopicsView(paths: state.extra as List<StudyPath>),
  ),
  _childRoute(
    'journey',
    (context, ref, profile, paths) => JourneyView(
      profile: profile,
      path: paths.firstWhere(
        (path) => path.id == profile.pathId && path.levels.isNotEmpty,
        orElse: () => paths.firstWhere(
          (p) => p.levels.isNotEmpty,
          orElse: () => paths.first,
        ),
      ),
      onSimulate: (game, number) async {
        final issue = await chooseRecovery(context);
        if (issue == null || !context.mounted) return;
        if (issue == RecoveryScenario.newer) {
          if (number == 0) {
            context.push('/map', extra: game);
            return;
          }
          // The second device reached the example. Never rewind practice or a quiz.
          final provider = lessonProvider(game, number);
          final saved = ref.read(provider);
          if (saved.stage == LessonStage.material && !saved.example) {
            ref.read(provider.notifier).save(example: true);
            ref.read(lessonVisitsProvider.notifier).open(game, number);
          }
        }
        context.push(
          '/recovery',
          extra: (args: (game: game, number: number), issue: issue),
        );
      },
      onChangeFriend: () =>
          context.go('/companion', extra: ProfileDraft(profile)),
    ),
  ),
];

GoRoute _childRoute(
  String path,
  Widget Function(BuildContext, WidgetRef, ChildProfile, List<StudyPath>) build,
) => GoRoute(
  path: path,
  redirect: (_, state) => state.extra is ChildProfile ? null : '/',
  builder: (_, state) => Consumer(
    builder: (context, ref, _) {
      final id = (state.extra as ChildProfile).id;
      final profile = ref.watch(profilesControllerProvider).find(id);
      if (profile == null) return const SizedBox.shrink();
      return forGrade(
        ref,
        profile,
        (paths) => build(context, ref, profile, paths),
      );
    },
  ),
);
