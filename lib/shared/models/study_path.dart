import 'child_profile.dart';

typedef PracticeStep = ({
  String prompt,
  List<String> choices,
  int correctIndex,
  String explanation,
  String hint,
  int groups,
});

enum LessonScene { shareOranges, village, quarters, rotation }

class Lesson {
  const Lesson({
    required this.material,
    required this.example,
    required this.artwork,
    required this.practice,
    this.scene,
    this.pattern = const [],
    this.perGroup = 0,
  });

  final LessonScene? scene;
  final String material;
  final String example;
  final List<String> artwork;
  final List<PracticeStep> practice;
  final List<int> pattern;
  int get groups => practice.first.groups;
  final int perGroup;
}

typedef Level = ({
  String id,
  String title,
  String art,
  int xp,
  int coins,
  Lesson? lesson,
});
typedef Adventure = ({ChildProfile child, StudyPath path});

typedef StudyPath = ({
  String id,
  List<int> grades,
  int revision,
  String subject,
  String art,
  List<Level> levels,
  ({String name, String description, String left, String right})? topic,
});

typedef LevelKey = ({Object child, int grade, String path, String level});

typedef LevelScore = ({int xp, int stars});
typedef LevelScores = Map<LevelKey, LevelScore>;

LevelKey levelKey(Adventure game, int number) => (
  child: game.child.id,
  grade: game.child.grade,
  path: game.path.id,
  level: game.path.levels[number - 1].id,
);
