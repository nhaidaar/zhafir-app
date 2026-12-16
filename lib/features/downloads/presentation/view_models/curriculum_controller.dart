import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:zhafir/features/family/domain/family_repository.dart';
import 'package:zhafir/features/family/presentation/view_models/family_access.dart';
import 'package:zhafir/features/lessons/presentation/view_models/lesson_controller.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_controller.dart';
import 'package:zhafir/features/quiz/presentation/view_models/quiz_sync_controller.dart';
import 'package:zhafir/shared/models/study_path.dart';

import '../../domain/curriculum_repository.dart';
import 'downloads_controller.dart';

final curriculumRepositoryProvider = Provider<CurriculumRepository?>(
  (ref) => null,
);
final curriculumControllerProvider =
    NotifierProvider<CurriculumController, List<StudyPath>>(
      CurriculumController.new,
    );

class CurriculumController extends Notifier<List<StudyPath>> {
  @override
  List<StudyPath> build() => const [];

  void replace(int grade, List<StudyPath> paths) {
    state = [...state.where((p) => !p.grades.contains(grade)), ...paths];
  }

  void restore(List<StudyPath> paths) => state = paths;

  Future<void> download(
    Adventure game,
    int number, {
    required bool Function() active,
  }) async {
    final key = levelKey(game, number);
    final visit = ref
        .read(lessonVisitsProvider)
        .where((v) => v.key == key)
        .firstOrNull;
    final attempt = ref.read(quizControllerProvider(key))?.attempt;
    // A local-only result ends this visit without unlocking the next level.
    // An unfinished replay still needs its original questions.
    final finished =
        attempt?.passed ??
        (ref.read(levelScoresProvider).containsKey(key) ||
            ref
                .read(quizResultsControllerProvider)
                .any(
                  (entry) =>
                      entry.key == key &&
                      entry.localOnly &&
                      entry.path.revision == visit?.path.revision,
                ));
    final resume = visit != null && visit.path.revision > 0 && !finished;
    final path = resume ? visit.path : game.path;
    final position = resume ? visit.number : number;
    if (position > 1) {
      final previous = levelKey((child: game.child, path: path), position - 1);
      if (ref
          .read(pendingQuizzesProvider)
          .any((item) => item.key == previous)) {
        await ref.read(quizSyncProvider.notifier).sync();
        if (!ref.mounted || !active() || ref.read(downloadsProvider).offline) {
          return;
        }
      }
    }
    final package = await ref
        .read(curriculumRepositoryProvider)!
        .download(game.child.id as String, path, position);
    if (!ref.mounted || !active() || ref.read(downloadsProvider).offline) {
      return;
    }
    final downloads = ref.read(downloadsProvider.notifier);
    downloads.save(
      (child: game.child, path: package.path),
      position,
      quiz: package.quiz,
    );
    try {
      await ref.read(flushSessionProvider)?.call();
    } on FamilyError {
      if (ref.mounted) {
        final item = ref.read(downloadsProvider).find(game, number);
        if (item != null) downloads.remove(item);
      }
      rethrow;
    }
  }
}

final gradePathsProvider = FutureProvider.family<List<StudyPath>, int>((
  ref,
  grade,
) async {
  final api = ref.watch(curriculumRepositoryProvider)!;
  final offline = ref.watch(downloadsProvider.select((state) => state.offline));
  try {
    if (offline) throw FamilyError.offline;
    final paths = await api.paths(grade);
    if (ref.mounted) {
      ref.read(curriculumControllerProvider.notifier).replace(grade, paths);
    }
    return paths;
  } on FamilyError {
    if (!ref.mounted) rethrow;
    final cached = ref
        .read(curriculumControllerProvider)
        .where((p) => p.grades.contains(grade))
        .toList();
    if (cached.isEmpty) rethrow;
    return cached;
  }
});
