import 'package:zhafir/features/quiz/domain/quiz.dart';
import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

typedef SavedLevel = ({
  Object childId,
  int grade,
  StudyPath path,
  int number,
  Quiz? quiz,
});

class DownloadsState {
  const DownloadsState(
    this.saved, {
    this.offline = false,
    this.syncing = false,
    this.pending = const {},
  });

  final List<SavedLevel> saved;
  final Set<Object> pending;
  final bool offline;
  final bool syncing;

  Iterable<SavedLevel> levelsFor(ChildProfile child) => saved.where(
    (item) => item.childId == child.id && item.grade == child.grade,
  );
  SavedLevel? find(Adventure game, int number) {
    if (number < 1 || number > game.path.levels.length) return null;
    final id = game.path.levels[number - 1].id;
    return levelsFor(game.child)
        .where(
          (item) =>
              item.path.id == game.path.id &&
              item.path.levels[item.number - 1].id == id,
        )
        .firstOrNull;
  }

  bool containsLevel(Adventure game, int number) => find(game, number) != null;

  int freeMB(ChildProfile child) => 10 - levelsFor(child).length * 4;
}
