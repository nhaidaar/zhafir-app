import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/features/adventure/presentation/views/adventure_view.dart';
import 'package:zhafir/features/adventure/presentation/views/level_details_view.dart';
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
import 'package:zhafir/features/quiz/data/quiz_catalog.dart';
import 'package:zhafir/features/quiz/domain/quiz_history.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/features/quiz/presentation/views/quiz_view.dart';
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
typedef _Journey = ({ProfileDraft draft, StudyPath path});

typedef LevelArgs = ({Adventure game, int number});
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
  ).read(quizResultsControllerProvider);
  return number <= results.pathProgress(game).completed + 1 ? null : '/';
}

Widget _forGrade(
  WidgetRef ref,
  ChildProfile profile,
  Widget Function(List<StudyPath>) build,
) {
  final catalog = ref.watch(subjectCatalogProvider);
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
          const Text('Pelajaran belum tersedia.', textAlign: TextAlign.center),
          PrimaryAction(
            'Coba lagi',
            onTap: () => ref.invalidate(subjectCatalogProvider),
          ),
        ],
      ],
    );
  }

  return build(paths);
}

final subjectRoutes = [
  GoRoute(
    path: 'badges',
    redirect: (_, s) => s.extra is ChildProfile ? null : '/',
    builder: (_, s) => Consumer(
      builder: (context, ref, _) => BadgesView(
        achievements: Achievements(
          ref
              .watch(quizResultsControllerProvider)
              .forChild((s.extra as ChildProfile).id),
        ),
      ),
    ),
  ),
  GoRoute(
    path: 'history',
    redirect: (_, s) => s.extra is ChildProfile ? null : '/',
    builder: (_, s) => Consumer(
      builder: (context, ref, _) => QuizHistoryView(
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
        return _forGrade(
          ref,
          profile,
          (paths) => ProgressView(
            profile: profile,
            paths: paths,
            history: ref.watch(quizResultsControllerProvider),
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
      onOpen: (game, number) => context.push(
        '/lesson?from=saved',
        extra: (game: game, number: number),
      ),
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
        onReady: () => context.pushReplacement('/lesson', extra: args),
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
        final stage = ref.watch(provider.select((state) => state.stage));
        final save = ref.read(provider.notifier).save;
        final exitLabel = s.uri.queryParameters['from'] == 'saved'
            ? 'Kembali ke level tersimpan'
            : 'Kembali ke peta';
        void practice() => save(stage: LessonStage.practice);
        if (stage == LessonStage.quiz) {
          final catalog = ref.watch(quizCatalogProvider);
          final quiz = catalog.asData?.value[game.path.levels[number - 1].id];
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
      builder: (_, ref, _) {
        final (:game, :number) = s.extra as LevelArgs;
        final id = game.path.levels[number - 1].id;
        final quiz = ref.watch(quizCatalogProvider).asData?.value[id];
        return LevelDetailsView(
          game,
          number,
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
        final progress = ref.watch(
          quizResultsControllerProvider.select((r) => r.pathProgress(game)),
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
  GoRoute(
    path: 'subjects',
    redirect: (_, state) => switch (state.extra) {
      ProfileDraft(saved: != null) => null,
      _ => '/',
    },
    builder: (_, state) => Consumer(
      builder: (context, ref, _) {
        final draft = state.extra as ProfileDraft;
        final profile = draft.saved!;
        return _forGrade(ref, profile, (paths) {
          void journey(StudyPath path) =>
              context.push('/journey', extra: (draft: draft, path: path));
          return SubjectsView(
            profile: profile,
            paths: paths,
            onJourney: () => journey(
              paths.firstWhere(
                (p) => p.id == draft.saved?.pathId,
                orElse: () => paths.first,
              ),
            ),
            onChoose: (options) async {
              final path = options.first.topic == null
                  ? options.first
                  : await context.push<StudyPath>('/topics', extra: options);
              if (path == null || !context.mounted) return;
              ref
                  .read(profilesControllerProvider.notifier)
                  .save(draft, pathId: path.id);
              journey(path);
            },
          );
        });
      },
    ),
  ),
  GoRoute(
    path: 'topics',
    redirect: (_, state) =>
        state.extra is List<StudyPath> && (state.extra as List).isNotEmpty
        ? null
        : '/',
    builder: (_, state) => TopicsView(paths: state.extra as List<StudyPath>),
  ),
  GoRoute(
    path: 'journey',
    redirect: (_, state) => switch (state.extra) {
      (draft: ProfileDraft(saved: != null), :final StudyPath path)
          when path.levels.isNotEmpty =>
        null,
      _ => '/',
    },
    builder: (context, state) {
      final data = state.extra as _Journey;
      return JourneyView(
        profile: data.draft.saved!,
        path: data.path,
        onChangeFriend: () => context.go('/companion', extra: data.draft),
      );
    },
  ),
];
