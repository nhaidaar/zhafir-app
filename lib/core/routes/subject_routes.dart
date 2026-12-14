import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_controller.dart';
import 'package:zhafir/features/onboarding/presentation/view_models/profiles_state.dart';
import 'package:zhafir/features/subjects/data/subject_catalog.dart';
import 'package:zhafir/features/subjects/domain/study_path.dart';
import 'package:zhafir/features/subjects/presentation/views/journey_view.dart';
import 'package:zhafir/features/subjects/presentation/views/subjects_view.dart';
import 'package:zhafir/features/subjects/presentation/views/topics_view.dart';
import 'package:zhafir/shared/widgets/learning_scaffold.dart';
import 'package:zhafir/shared/widgets/primary_action.dart';

final subjectCatalogProvider = FutureProvider(
  (ref) => loadSubjectCatalog(rootBundle),
);
typedef _Journey = ({ProfileDraft draft, StudyPath path});

final subjectRoutes = [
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
                const Text(
                  'Pelajaran belum tersedia.',
                  textAlign: TextAlign.center,
                ),
                PrimaryAction(
                  'Coba lagi',
                  onTap: () => ref.invalidate(subjectCatalogProvider),
                ),
              ],
            ],
          );
        }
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
    redirect: (_, state) => state.extra is _Journey ? null : '/',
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
