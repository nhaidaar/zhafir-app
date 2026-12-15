import 'package:zhafir/shared/models/child_profile.dart';
import 'package:zhafir/shared/models/study_path.dart';

typedef SavedLevel = ({Object childId, int grade, StudyPath path, int number});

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
  bool containsLevel(Adventure game, int number) =>
      levelsFor(game.child)
          .any((item) => item.path.id == game.path.id && item.number == number);

  int freeMB(ChildProfile child) => 10 - levelsFor(child).length * 4;
}
